// Drop-in replacement for Kitrinx's CODES module that keeps the codes in block RAM.
//
// CODES compares the bus address against every code in parallel, which costs about
// 60 LUTs per code. Here each code is stored in a direct-mapped table indexed by the
// low address bits, so the lookup is one RAM read whatever the number of codes.
//
// The table output is one clock behind addr_in. The CPU address is stable for many
// clocks before the data bus is sampled, and the full stored address is compared
// against the live addr_in, so a stale entry never matches.
//
// Two codes whose addresses share the same low INDEX_W bits cannot both be active;
// the later one wins. The PC tool avoids selecting such pairs.
//
// After reset the table is cleared one entry per clock (2^INDEX_W clocks). Codes
// clocked in during the clear are ignored, so the loader must wait.

module CODES_RAM (
    input clk,
    input reset,
    input enable,
    output reg available = 0,
    input [ADDR_WIDTH - 1:0] addr_in,
    input [DATA_WIDTH - 1:0] data_in,
    input [128:0] code,
    output genie_ovr,
    output [DATA_WIDTH - 1:0] genie_data
);
  parameter ADDR_WIDTH = 16;
  parameter DATA_WIDTH = 8;
  parameter INDEX_W = 11;
  parameter MAX_CODES = 0;  // Unused, kept for compatibility with CODES
  // 1: register genie_ovr/genie_data (one more clock of latency) to keep the
  // match logic out of the CPU read-data timing path
  parameter REG_OUT = 0;

  localparam ENTRY_W = 1 + 1 + ADDR_WIDTH + DATA_WIDTH + DATA_WIDTH;

  // Entry: {valid, compare enable, address, compare, replace}
  (* ramstyle = "no_rw_check" *) reg [ENTRY_W-1:0] table_ram[2**INDEX_W];  // a code write never races a lookup that matters
  reg [ENTRY_W-1:0] q;

  reg clearing = 1;
  reg [INDEX_W-1:0] clear_index = 0;
  reg code_change = 0;

  wire [ADDR_WIDTH-1:0] code_addr = code[64+:ADDR_WIDTH];
  wire [DATA_WIDTH-1:0] code_compare = code[32+:DATA_WIDTH];
  wire [DATA_WIDTH-1:0] code_data = code[0+:DATA_WIDTH];
  wire code_comp_f = code[96];
  wire new_code = code[128] && ~code_change;

  reg wr_en;
  reg [INDEX_W-1:0] wr_index;
  reg [ENTRY_W-1:0] wr_data;

  always_comb begin
    wr_en = 0;
    wr_index = clear_index;
    wr_data = '0;

    if (clearing) begin
      wr_en = 1;
    end else if (new_code) begin
      wr_en = 1;
      wr_index = code_addr[INDEX_W-1:0];
      wr_data = {1'b1, code_comp_f, code_addr, code_compare, code_data};
    end
  end

  always_ff @(posedge clk) begin
    if (wr_en) table_ram[wr_index] <= wr_data;
    q <= table_ram[addr_in[INDEX_W-1:0]];
  end

  always_ff @(posedge clk) begin
    code_change <= code[128];

    if (reset) begin
      clearing <= 1;
      clear_index <= 0;
      available <= 0;
    end else if (clearing) begin
      clear_index <= clear_index + 1'd1;
      if (&clear_index) clearing <= 0;
    end else if (new_code) begin
      available <= 1;
    end
  end

  wire q_valid = q[ENTRY_W-1];
  wire q_comp_f = q[ENTRY_W-2];
  wire [ADDR_WIDTH-1:0] q_addr = q[2*DATA_WIDTH+:ADDR_WIDTH];
  wire [DATA_WIDTH-1:0] q_compare = q[DATA_WIDTH+:DATA_WIDTH];
  wire [DATA_WIDTH-1:0] q_data = q[0+:DATA_WIDTH];

  wire match = enable && !clearing && q_valid && q_addr == addr_in &&
      (!q_comp_f || q_compare == data_in);

  generate
    if (REG_OUT) begin : g_reg
      reg ovr_r = 0;
      reg [DATA_WIDTH-1:0] data_r = 0;
      always_ff @(posedge clk) begin
        ovr_r  <= match;
        data_r <= q_data;
      end
      assign genie_ovr  = ovr_r;
      assign genie_data = data_r;
    end else begin : g_comb
      assign genie_ovr  = match;
      assign genie_data = q_data;
    end
  endgenerate
endmodule
