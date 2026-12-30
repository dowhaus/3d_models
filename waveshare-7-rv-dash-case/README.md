# Waveshare 7" RV Dash / Wall Case

Low-profile 2-piece enclosure for the **Waveshare ESP32-S3-Touch-LCD-7** (`B0D2NMCY7K`, `192.96 × 110.76 × ~13.5 mm`, active area `154.08 × 85.92 mm`). Built for RV dash/wall mounting with right/bottom/rear USB-C cable access and open ventilation.

![Waveshare 7-inch RV Dash Case Preview](renders/assembly.png)

## Ready-to-Print Bambu Studio Project

- **`Waveshare_7_RV_Dash_Case_PETG.3mf`** — 2 plates configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, no supports):
  - **Plate 1:** `front_bezel` (`216.0 × 134.0 × 8.6 mm`, prints **face-down** for a matte PEI finish)
  - **Plate 2:** `rear_shell` (`216.0 × 134.0 × 24.0 mm`, prints **back-down**)

*(Verified with Bambu Studio CLI `--export-3mf` and `--slice 0` across both plates — exit code `0`.)*

## Included Parts (`stl/`)

| File | Description | Dimensions (mm) |
| --- | --- | --- |
| `front_bezel.stl` | Recessed glass pocket (`0.32 mm` clearance/side), `157×89 mm` display cutout, 4× M3 self-tap bosses | `216.0 × 134.0 × 8.6` |
| `rear_shell.stl` | Ventilated back tub, 4× internal M3 clamp pillars, 4× corner pressure pads, `#8`/`M4` mounting holes, rear + right + bottom cable slots | `216.0 × 134.0 × 24.0` |

## Print Settings

- **Material:** **PETG** or **ASA/ABS** *(do not use PLA — RV dash/sun heat warps PLA)*
- **Hardware needed:** **4× M3 × 16–20 mm** socket/button head screws to clamp rear shell to bezel; **#8 / M4** countersunk screws to mount rear shell to dash/wall.

## Assembly

1. Screw `rear_shell` to your dash or wall through the 4× interior `#8`/`M4` countersunk holes (route 5V USB-C power through the rear pass-through or right/bottom slot).
2. Plug in USB-C power (right-angle connector recommended for clean fit).
3. Seat the Waveshare 7" display glass face-down into `front_bezel`.
4. Clamp `front_bezel` onto `rear_shell` with 4× M3 × 16–20 mm screws from the back corners (or reverse steps 1/4 if mounting to a dash panel with rear access).
