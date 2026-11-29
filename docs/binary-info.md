# Binary & Disc Information

## Disc Image

- **Release:** `Dragon Ball - Raging Blast 2 (USA) (Rev 1)`
- **Format:** Xbox 360 Redump XGD2 ISO (`7,838,695,424` bytes)
- **XDVDFS Partition Offset:** `0x0FD90000`
- **Root Directory Sector:** `298660` (2048 bytes)

### Key Files on Disc

| Path | Size | Notes |
| :--- | ---: | :--- |
| `default.xex` | 7,151,616 B | Main Xbox 360 executable (Retail encrypted, compressed) |
| `data/X360/st_pack_x360.dir` | 188 B | Archive directory index |
| `data/X360/st_pack_boot_pt_x360.afs` | 14,630,912 B | Boot / UI data pack |
| `data/X360/st_pack_battle_others_pt_x360.afs` | 32,915,456 B | Battle misc assets |
| `data/X360/st_pack_battle_map_pt_x360.afs` | 565,481,472 B | Stage / map assets |
| `data/X360/st_pack_progress_pt_x360.afs` | 952,963,072 B | Galaxy Mode / progression assets |
| `data/X360/st_pack_sound_pt_x360.afs` | 1,168,394,240 B | Audio / voice / BGM assets |
| `data/X360/st_pack_battle_character_pt_x360.afs` | 1,231,267,840 B | Character models & animations |
| `data/X360/movie/*.wmv` | 12 files | Cutscenes, opening, staff rolls, animation OVA |
| `nxeart` | 1,019,904 B | Xbox 360 NXE dashboard art |

---

## Executable (`default.xex`)

- **SHA-256:** `d0291e647c33a5837a5d3521198ecb67a4e8d9bee80bbf691254a234e3ee989c`
- **Title ID:** `4E4D0826`
- **Module Flags:** Title Module (Retail)
- **Ghidra Processor / Language:** `PowerPC:BE:64:A2ALT-32addr:default`
- **Image Base:** `0x82000000`
- **Entry Point:** `0x823F0F68`

### PE Section Map

| Section | Virtual Address | Size (Hex) | Size (Bytes) | Purpose |
| :--- | :--- | :--- | ---: | :--- |
| `.rdata` | `0x82000400` | `0x000DF574` | 914,804 | Read-only data, strings, vtables, jump tables |
| `.pdata` | `0x820DFA00` | `0x00013510` | 79,120 | PowerPC runtime function / exception unwind table |
| `.text` | `0x82100000` | `0x004F6B04` | 5,204,740 | Executable PowerPC (Xenon) machine code |
| `.data` | `0x82600000` | `0x0007D694` | 513,684 | Read/write initialized & uninitialized data |
| `.XBMOVIE` | `0x8267D800` | `0x0000000C` | 12 | Xbox WMV / movie metadata |
| `.idata` | `0x82680000` | `0x0000044C` | 1,100 | Kernel / library import table |
| `.XBLD` | `0x82690000` | `0x00000120` | 288 | Xbox build metadata |
| `.reloc` | `0x82690200` | `0x000428E4` | 272,612 | Base relocation table |
