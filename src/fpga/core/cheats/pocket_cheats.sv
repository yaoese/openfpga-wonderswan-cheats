// Cheats mod: everything a Pocket core needs for MiSTer-style cheat files, in one block.
//
// - Menu registers (APF bridge, clk_74a):
//     MODE_ADDR          bit0 = cheats on, bit1 = use the per-cheat switches (per-game menu)
//     SWITCH_BASE + 4*n  per-cheat switch n (n = 0..15)
// - Cheat file: data slot at bridge address 0x5xxxxxxx (matched by address).
// - cheat_manager keeps the file's records and replays the enabled ones as MiSTer
//   gg_code strobes into the core's cheat engine (clk_sys).
//
// ZERO_WHEN_OFF = 1 for engines without an enable input: turning cheats off replays
// zero codes, which empties the engine.
module pocket_cheats #(
    parameter [31:0] MODE_ADDR     = 32'h00000300,
    parameter [31:0] SWITCH_BASE   = 32'h00000400,
    parameter        MAX_CODES     = 64,
    parameter        RESET_WAIT    = 2100,
    parameter        HOLD_RESET    = 0,
    parameter        ZERO_WHEN_OFF = 0
) (
    input  wire         clk_74a,
    input  wire         clk_sys,

    input  wire         bridge_wr,
    input  wire         bridge_endian_little,
    input  wire [31:0]  bridge_addr,
    input  wire [31:0]  bridge_wr_data,

    input  wire         clear,          // clk_sys: forget the codes (new ROM)
    input  wire         hold,           // clk_sys: no replay while high, replay after

    output wire         cheats_enabled, // clk_sys
    output wire         gg_reset,       // clk_sys
    output wire [128:0] gg_code         // clk_sys
);
  reg [1:0]  cheat_mode = 0;
  reg [15:0] cheat_switches = 0;

  always @(posedge clk_74a) begin
    if (bridge_wr) begin
      if (bridge_addr == MODE_ADDR) cheat_mode <= bridge_wr_data[1:0];
      if (bridge_addr[31:6] == SWITCH_BASE[31:6]) cheat_switches[bridge_addr[5:2]] <= bridge_wr_data[0];
    end
  end

  wire        cheat_wr;
  wire [27:0] cheat_addr;
  wire [7:0]  cheat_dout;

  cheat_data_loader #(
      .ADDRESS_MASK_UPPER_4(4'h5)
  ) loader (
      .clk_74a(clk_74a),
      .clk_memory(clk_sys),
      .bridge_wr(bridge_wr),
      .bridge_endian_little(bridge_endian_little),
      .bridge_addr(bridge_addr),
      .bridge_wr_data(bridge_wr_data),
      .write_en(cheat_wr),
      .write_addr(cheat_addr),
      .write_data(cheat_dout)
  );

  // Two-flop sync of the menu state into clk_sys (quasi-static settings)
  reg [16:0] sync1 = 0, sync2 = 0;
  always @(posedge clk_sys) begin
    sync1 <= {cheat_mode[1] ? cheat_switches : 16'hFFFF, cheat_mode[0]};
    sync2 <= sync1;
  end

  assign cheats_enabled = sync2[0];
  wire [15:0] group_en = (ZERO_WHEN_OFF && !sync2[0]) ? 16'h0000 : sync2[16:1];

  cheat_manager #(
      .MAX_CODES(MAX_CODES),
      .RESET_WAIT(RESET_WAIT),
      .HOLD_RESET(HOLD_RESET)
  ) manager (
      .clk(clk_sys),
      .wr(cheat_wr),
      .addr(cheat_addr),
      .din(cheat_dout),
      .clear(clear),
      .hold(hold),
      .group_en(group_en),
      .gg_reset(gg_reset),
      .gg_code(gg_code),
      .stored_count(),
      .active_count()
  );
endmodule
