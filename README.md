<p align="center">
  <img src="assets/icon_file1_mac.png" width="160" height="160" alt="Resident Evil Outbreak" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="assets/icon_file2_mac.png" width="160" height="160" alt="Resident Evil Outbreak File #2" />
</p>

<h1 align="center">REO-macOS</h1>

<p align="center">
  Turn <em>Resident Evil Outbreak</em> PS2 ISOs into standalone Apple Silicon macOS apps via static arm64-to-Metal recompilation, with no emulators or Wine.
</p>

<p align="center">
  <a href="https://github.com/passs0/reo-macos/releases/latest"><img src="https://img.shields.io/github/v/release/passs0/reo-macos?label=Latest%20Release&color=007AFF" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-black?logo=apple" alt="macOS 14.0+ | Apple Silicon" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-green" alt="GPL-3.0 License" /></a>
</p>

<p align="center">
  <img src="assets/preview.png" width="600" alt="Outbreak Compiler" />
</p>

---

## What it does

- **Native Swift compiler app:** Open `MakeOutbreakApp.command` to launch **Outbreak Compiler**, build File #1, File #2, or both (or drop an existing `.app` to update without the ISO), pick custom cover art, and install directly to `/Applications`.
- **4K supersampling & SMAA:** Renders at `4×` internal resolution by default (`1×`, `2×`, or `4×` selectable) with SMAA or FXAA anti-aliasing, a bilinear smoothing toggle, and automatic cursor hiding when idle.
- **macOS Game Mode:** Launches in native fullscreen by default so macOS 14+ automatically enables Game Mode and low-latency controller scheduling.
- **ISO-independent bundle (~4.1 GB):** Packages the extracted game data inside the `.app` without duplicating the `.iso`, strips debug symbols from the compiled binary (`strip -rSTx`), and cleans temporary build artifacts so the `.iso` can be deleted after building. Saves live in `~/Library/Application Support/OutbreakRecomp/`.

## Supported ISOs

Provide your own legally dumped NTSC-U disc image (no game data or ISOs are included):

- **Resident Evil Outbreak (File #1):** NTSC-U v2.00 (`SLUS-20765`)
- **Resident Evil Outbreak File #2:** NTSC-U v1.05 (`SLUS-20984`)

## Install

Requires an Apple Silicon Mac (macOS 14+ for **Outbreak Compiler**; macOS 12+ for the generated game app), Xcode Command Line Tools (`xcode-select --install`), and [Homebrew](https://brew.sh):

```zsh
git clone https://github.com/passs0/reo-macos.git && cd reo-macos
./MakeOutbreakApp.command
```

Missing Homebrew build tools (`cmake`, `ninja`, `glslang`, `spirv-tools`, `molten-vk`, `vulkan-headers`) are installed automatically by the compiler on first run, or you can install them upfront with `brew install`.

You can also build or update an existing `.app` from the command line:

```zsh
./MakeOutbreakApp.command "/path/to/Resident Evil Outbreak.iso"
./MakeOutbreakApp.command "/Applications/Resident Evil Outbreak.app"
# Optional flags: --modern-controls | --resolution {1,2,4} | --post-aa {smaa,fxaa,none} | --no-linear-filter | --windowed | --cover "/path/to/art.jpg" | -o ~/Desktop | --keep-build-cache
```

## Controls & Shortcuts

- **`F1`:** Open/close native macOS Overlay (`Esc` also closes) for Controls, Anti-Aliasing, Fullscreen, and Live Cheats *(live cheat toggles require launching with `REO_CHEATS_FILE`, and Infinite Escape Time also requires `builtin escape` in that file)*
- **`F2`:** Toggle bilinear smoothing
- **`F3`:** Switch between original PS2 controls and Modern Controls (`L2` aim, `L2+R2` shoot, `L3`/`Square` run)
- **`F4`:** Toggle post-processing anti-aliasing (`SMAA`/`FXAA`)
- **`F11`:** Toggle native fullscreen / Apple Game Mode

Connected PS4, PS5, Xbox, and Switch Pro controllers work out of the box. Keyboard defaults: `WASD` move, `Q` run, `Space` action/confirm, `2` aim, `E` back, `R` inventory, `4` tackle, `1`/`3` switch target, `Z`/`X` `L3`/`R3`, Arrow keys callouts, `Return` pause, `Delete` map.

## Cheats

Create a plain text file (for example `~/Library/Application Support/OutbreakRecomp/cheats.txt`) starting with `REO-CHEATS-2` and one `builtin <name>` entry per line:

```text
REO-CHEATS-2
builtin health
builtin infection
builtin ammo
builtin unlock
builtin points
builtin escape
builtin file3
```

Available built-ins: `builtin health`, `builtin infection`, `builtin ammo`, `builtin unlock`, `builtin points`, `builtin escape`, and `builtin file3` (File #2 only: unlocks hidden File #3 characters). Launch with `REO_CHEATS_FILE` (which also enables the live cheat toggles in the `F1` overlay):

```zsh
REO_CHEATS_FILE="$HOME/Library/Application Support/OutbreakRecomp/cheats.txt" open "/Applications/Resident Evil Outbreak.app"
```

## Credits

- Upstream [Ninjacornix/reo](https://github.com/Ninjacornix/reo), [PS2Recomp](https://github.com/sp00nznet/PS2Recomp), [paraLLEl-GS](https://github.com/Arntzen-Software/parallel-gs), [Granite](https://github.com/Themaister/Granite), and [MoltenVK](https://github.com/KhronosGroup/MoltenVK).
- Built with [Google Antigravity](https://antigravity.google) — native Swift macOS compiler, Metal integration, Game Mode/cursor polish, and ISO-independent packaging on top of upstream `reo`, steered and playtested by hand.

## License

[GPL-3.0](LICENSE)
