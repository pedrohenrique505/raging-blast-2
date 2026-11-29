# Raging Blast 2 Recomp

**[WIP]** A **static recompilation** port of **Dragon Ball: Raging Blast 2** (Xbox 360) to **native Linux**.

> [!IMPORTANT]
> **Anti-Piracy Notice:** This project does **not** support, condone, or encourage piracy in any form, and is **not** intended for running pirated copies of the game. **No copyrighted game assets, binaries, or ISOs are included or distributed here.** You must provide your own legally owned and dumped copy of *Dragon Ball: Raging Blast 2* (Xbox 360) to extract the executable and game data.

---

## Overview

Instead of emulating the Xbox 360 CPU at runtime, this project statically recompiles the game's PowerPC (Xenon) executable (`default.xex`) into native C++ code and translates its Xbox 360 (Xenos) shaders into Vulkan-compatible shaders, paired with a native Linux runtime layer.

### Planned Toolchain & Pipeline

1. **ISO Extraction (`tools/extract_iso.py`)** — Extracts `default.xex` and game archives (`.afs`, `.wmv`) from a legally dumped Xbox 360 XGD2/XISO image.
2. **Reverse Engineering (Ghidra + `XEXLoaderWV`)** — Disassembly, symbol recovery, jump-table identification, and kernel/engine analysis.
3. **CPU Static Recompilation (`XenonRecomp` / `XenonAnalyse`)** — Translates the Xenon PowerPC binary into native C++ source code.
4. **GPU Shader Recompilation (`XenosRecomp`)** — Translates Xbox 360 Xenos shader microcode into HLSL/SPIR-V for **Vulkan**.
5. **Native Linux Runtime** — Implements Xbox 360 kernel HLE, memory mapping, threading, audio, input, and graphics presentation natively on Linux.

---

## Target Binary

| Property | Value |
| :--- | :--- |
| **Title** | Dragon Ball: Raging Blast 2 (USA) (Rev 1) |
| **Platform** | Xbox 360 (XGD2) |
| **Title ID** | `4E4D0826` |
| **Executable** | `default.xex` (7,151,616 bytes) |
| **SHA-256** | `d0291e647c33a5837a5d3521198ecb67a4e8d9bee80bbf691254a234e3ee989c` |
| **Architecture** | PowerPC 64-bit Big-Endian (Xbox 360 Xenon, 32-bit addressing) |
| **Image Base** | `0x82000000` |
| **Entry Point** | `0x823F0F68` |

See [docs/binary-info.md](docs/binary-info.md) for the full PE section layout and ISO file inventory.

---

## Repository Layout

```text
.
├── config/          # XenonAnalyse / XenonRecomp TOML configs (WIP)
├── docs/            # Reverse engineering notes & binary documentation
├── tools/           # Helper scripts (ISO extraction, analysis utilities)
├── game/            # (gitignored) Local extracted game files & default.xex
└── ghidra/          # (gitignored) Local Ghidra project (RagingBlast2)
```

---

## Setup (Reverse Engineering)

### Prerequisites

- **Python 3.10+**
- **Ghidra 12.1.2+** with the [XEXLoaderWV](https://github.com/zeroKilo/XEXLoaderWV) extension installed
- A legally obtained Xbox 360 ISO of *Dragon Ball: Raging Blast 2 (USA) (Rev 1)*

### 1. Extract `default.xex`

```bash
# Extract only default.xex (fast, sufficient for Ghidra analysis)
python3 tools/extract_iso.py --only-xex "/path/to/Dragon Ball - Raging Blast 2 (USA) (Rev 1).iso" -o game

# Or extract all game assets
python3 tools/extract_iso.py "/path/to/Dragon Ball - Raging Blast 2 (USA) (Rev 1).iso" -o game
```

### 2. Import into Ghidra

```bash
mkdir -p ghidra
/opt/ghidra/support/analyzeHeadless ./ghidra RagingBlast2 \
  -import ./game/default.xex -overwrite
```

Then open `ghidra/RagingBlast2.gpr` in Ghidra.

---

## Build & Run (ReXGlue SDK v0.10.0)

### 1. Download ReXGlue SDK v0.10.0

```bash
mkdir -p tools/rexglue-dl tools/rexglue
curl -fSL -o tools/rexglue-dl/rexglue-sdk-0.10.0-linux-amd64.zip \
  https://github.com/rexglue/rexglue-sdk/releases/download/v0.10.0/rexglue-sdk-0.10.0-linux-amd64.zip
unzip -q -o tools/rexglue-dl/rexglue-sdk-0.10.0-linux-amd64.zip -d tools/rexglue
```

### 2. Extract Game Files

```bash
python3 tools/extract_iso.py "/path/to/Dragon Ball - Raging Blast 2 (USA) (Rev 1).iso" -o game
```

### 3. Recompile & Build

```bash
./scripts/build.sh --codegen   # runs rexglue codegen + builds build/rb2/rb2 with -j2
```

### 4. Run

```bash
./scripts/run.sh
```

Keyboard controls are enabled by default (`Enter`/`J`/`Z` = A, `Esc`/`Backspace`/`K`/`X` = B, `P`/`Enter` = Start, `Arrows`/`WASD` = D-pad/Left Stick; pass `--no-mnk_mode` to disable).

---

## Roadmap

- [x] Project setup, ISO extractor, and Ghidra (`XEXLoaderWV`) environment
- [x] Initial binary analysis (entry point, CRT static initializers, vtable/thunk orphan discovery)
- [x] Clean ReXGlue v0.10.0 C++ recompilation (`0` unresolved branches) and native Linux GCC build
- [x] Native Linux boot, logos, title screen, save prompt, and **Main Menu** via Vulkan (`xenos`) + SDL3
- [ ] In-game battle / Galaxy Mode validation, performance tuning, and input/audio polish

---

## Legal & Anti-Piracy

This is an independent, clean-room reverse engineering and static recompilation project built for game preservation and native Linux compatibility. The author does **not** support piracy and this project has no intention of facilitating piracy — it requires a legally owned copy of *Dragon Ball: Raging Blast 2* (Xbox 360).

This project is not affiliated with, endorsed by, or associated with Bandai Namco Entertainment, Spike, Toei Animation, or Microsoft.
