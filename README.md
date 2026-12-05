# openfpga-wonderswan — Cheats mod / 金手指修改版

> **This is NOT the original core.** It is a modified version of
> [openfpga-wonderswan](https://github.com/agg23/openfpga-wonderswan) by **agg23**, with MiSTer-style cheat code support added.
> All credit for the core itself goes to the original author(s) and the MiSTer project.
> I (yaoese) only added the cheat feature. License: GPL-2.0 (same as the original).
>
> **这不是原版核心。** 这是 **agg23** 的 [openfpga-wonderswan](https://github.com/agg23/openfpga-wonderswan) 的修改版，只加了类似 MiSTer 的金手指功能。
> 核心本身的功劳全部属于原作者和 MiSTer 项目，我（yaoese）只是做了金手指的修改。协议：GPL-2.0（与原版相同）。

## What was added / 新增内容

- Cheat codes in MiSTer `.gg` format, matched to each game by CRC by an offline PC tool.
  使用 MiSTer `.gg` 格式金手指，由离线 PC 工具按 CRC 自动匹配游戏。
- Per-game menu on the Pocket with a master switch and up to 14 per-cheat on/off switches.
  Pocket 上每个游戏一个菜单：一个总开关 + 最多 14 个逐条开关。
- Codes live in a block-RAM table (`cheat_lookup.sv`, a replacement for Kitrinx's `CODES`
  module that uses far less logic) and are fed by `cheat_manager.sv`.
  金手指表放在块 RAM 里（`cheat_lookup.sv`，替代 Kitrinx 的 `CODES` 模块，省大量逻辑），由 `cheat_manager.sv` 管理。
- The cheat file is a nonvolatile, read-only data slot (id 12, bridge address `0x50000000`)
  loaded from `Saves/wonderswan/common/<game>.gg`. Master switch register `0x500`
  (bit0 on, bit1 use per-cheat switches), per-cheat switches `0x400`–`0x43C`.
  金手指文件是只读的 nonvolatile 数据槽（id 12，地址 `0x50000000`），从 `Saves/wonderswan/common/<游戏名>.gg` 自动加载。

The core is installed as a separate core (`agg23.WonderSwanCheats`) and can live next to the original.
新核心名为 `agg23.WonderSwanCheats`，可以和原版核心同时安装。

## Usage / 使用

Download the release zip, copy `Cores/` to the SD card, then run `sync_cheats.bat` from the
sync tool in [`tools/pocket-cheats`](tools/pocket-cheats) (the release zip includes it with the
cheat database, so it works fully offline)
with the SD card in your PC. Open the game on the Pocket and turn on **Cheats** in the menu.

下载 Release 里的 zip，把 `Cores/` 拷到 SD 卡；SD 卡插电脑运行同步工具 `sync_cheats.bat`（在 `tools/pocket-cheats` 里，Release 里的版本自带金手指库，完全离线）；
回到 Pocket 打开游戏，在菜单里打开 **Cheats** 总开关，再勾选想要的金手指。

## Credits / 致谢

- **agg23** — original openFPGA core / 原版 openFPGA 核心
- **MiSTer project and core authors** — the emulation core this is based on / 移植来源
- **Kitrinx** — original MiSTer `CODES` cheat engine design / MiSTer 金手指模块原设计
- **MiSTer-devel/Cheats_MiSTer** and **GameHacking.org** contributors — cheat database / 金手指库
- yaoese — cheat mod only / 仅金手指修改

---

*Original README follows / 以下是原版 README：*

# WonderSwan Color for Analogue Pocket

Ported from the original core developed by [Robert Piep](https://github.com/RobertPeip) ([Patreon](https://www.patreon.com/FPGAzumSpass)). Core icon provided by [spiritualized1997](https://github.com/spiritualized1997). Latest upstream available at https://github.com/MiSTer-devel/WonderSwan_MiSTer

Please report any issues encountered to this repo. Most likely any problems are a result of my port, not the original core. Issues will be upstreamed as necessary.

## Installation

### Easy mode

I highly recommend the updater tools by [@mattpannella](https://github.com/mattpannella) and [@RetroDriven](https://github.com/RetroDriven). If you're running Windows, use [the RetroDriven GUI](https://github.com/RetroDriven/Pocket_Updater), or if you prefer the CLI, use [the mattpannella tool](https://github.com/mattpannella/pocket_core_autoupdate_net). Either of these will allow you to automatically download and install openFPGA cores onto your Analogue Pocket. Go donate to them if you can

### Manual mode
Download the core by clicking Releases on the right side of this page, then download the `agg23.*.zip` file from the latest release.

To install the core, copy the `Assets`, `Cores`, and `Platform` folders over to the root of your SD card. Please note that Finder on macOS automatically _replaces_ folders, rather than merging them like Windows does, so you have to manually merge the folders.

## Usage

ROMs should be placed in `/Assets/wonderswan/common/`

You must provide the BIOS files for both the original and WonderSwan Color. The BIOSes should be named `bw.rom` and `color.rom`, and should be placed in `/Assets/wonderswan/common/`.

WonderSwan
* `bw.rom`
* MD5: 54B915694731CC22E07D3FB8A00EE2DB

WonderSwan Color
* `color.rom`
* MD5: 880893BD5A7D53FFF826BD76A83D566E

## Features

### Save States/Sleep + Wake

Known as "Memories" on the Pocket, this core supports the creation and loading of save states, and by extension, the core also supports Sleep + Wake functionality. Tapping the power button while playing will suspend the game, ready to be resumed when powering the Pocket back on.

### Fast Forward

Hold the `-` button (default) to run the WonderSwan at 2.5x speed. Tapping the button will lock fast forward on, and it will continue fast forwarding until the button is pressed again.

### Controls

The WonderSwan has a lot of buttons for a handheld in an unusual layout. The default button mappings for the Pocket are as close as I can get to the original control layout.

<table>
<tr>
  <th>Horizontal</th>
  <th>Vertical</th>
</tr>
<tr><td>

| Pocket  | WonderSwan |
|---------|------------|
| D-pad   | X buttons  |
| A       | A          |
| B       | B          |
| X       | Y3         |
| Y       | Y4         |
| L. Trig | Y1         |
| R. Trig | Y2         |
| +       | Start      |
| -       |Fast Forward|

</td><td>

| Pocket  | WonderSwan |
|---------|------------|
| D-pad   | Y buttons  |
| A       | X3         |
| B       | X4         |
| X       | X2         |
| Y       | X1         |
| L. Trig | A          |
| R. Trig | B          |
| +       | Start      |
| -       |Fast Forward|

</td></tr></table>

### System Settings

* `System Type` - Choose what type of WonderSwan to boot. Changing this option requires resetting the core
* `CPU Turbo` - Allows the CPU to perform additional processing per frame, which can be used to eliminate some slowdowns.

### Video Settings

The WonderSwan has a native refresh rate of 75.4Hz, but the Analogue Pocket doesn't support higher than ~62Hz (and 60Hz on the Dock). This core provides the option to either run the display directly at 60Hz, introducing tearing, or to triple buffer frames at 60Hz, introducing latency and skipping some frames entirely.

* `Triple Buffer` - Triple buffer image to prevent tearing. Please note that this does increase latency and will cause frames to be dropped.
* `Flickerblend` - Use a combination of 2 or 3 frames of data to perform blending on flickering UI elements. This will decrease the flickering and resolve the flicker into a lighter grey color. Please note that this enables the frame buffer implicitly.
* `Orientation` - Lock the screen rotation to a particular direction. When set to `Auto`, the core will automatically rotate the display.
* `Flip Horizontal` - Flips the display whenever the WonderSwan would display in horizontal mode.

### Sound Settings

* `Fast Forward` - If enabled, play sound when fast forward is active.