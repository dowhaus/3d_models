# CrowPanel Advance 10.1" RV Wall Case

Split-half, low-profile 2-piece RV wall enclosure for the **Elecrow CrowPanel Advance 10.1" HMI** (`ESP32-P4 + ESP32-C6-MINI-1`, `B0HFRYQG26`).

> **Measure before printing!** Default dimensions are `248.0 × 147.0 mm` (active area `222.72 × 125.28 mm`). Some reseller revisions vary slightly (up to `~257 × 163 mm`) — verify your panel with calipers and adjust `glass_w` / `glass_h` / `outer_w` / `outer_h` in `crowpanel_10_case.scad` if needed.

![CrowPanel 10.1 RV Wall Case Preview](renders/assembly.png)

## Why Split Left / Right?

The assembled case is `270 × 169 mm`, which exceeds the **Bambu Lab P2S** `256 × 256 mm` plate even at 45°. Splitting cleanly at `X = 0` with interlocking dovetails lets every half print **flat with zero supports** and huge bed margins.

## Ready-to-Print Bambu Studio Project

- **`CrowPanel_10_RV_Wall_Case_PETG.3mf`** — 4 plates configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, no supports):
  - **Plate 1:** `front_bezel_left` (`140.5 × 169.0 × 9.3 mm`, face-down)
  - **Plate 2:** `front_bezel_right` (`135.0 × 169.0 × 9.3 mm`, face-down)
  - **Plate 3:** `rear_shell_left` (`141.5 × 169.0 × 26.0 mm`, back-down)
  - **Plate 4:** `rear_shell_right` (`135.0 × 169.0 × 26.0 mm`, back-down)

*(Verified with Bambu Studio CLI `--export-3mf` and `--slice 0` across all 4 plates — exit code `0`.)*

## Print Settings & Hardware

- **Material:** **PETG** or **ASA/ABS** *(do not use PLA — parked RV heat warps PLA)*
- **Hardware:** **4× M3 × 16–20 mm** screws (clamp rear shell to bezel), CA glue or epoxy for centerline dovetail seams, **#8 / M4** countersunk wall screws.

## Assembly

1. Dry-fit the left/right bezel halves and left/right rear shell halves along the dovetails (`0.25 mm` slip clearance).
2. Bond each pair with thin CA glue or plastic epoxy on a flat surface.
3. Screw the rear shell to the wall using the 4× interior `#8`/`M4` countersunk holes and route 5V USB-C power through the rear pass-through or right/bottom slots.
4. Seat the 10.1" display into the bezel and clamp with 4× M3 × 16–20 mm screws from the rear corners.
