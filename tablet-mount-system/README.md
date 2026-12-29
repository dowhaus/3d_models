# Universal Minimal Tablet Mount System

Minimal, dual-mount (fridge magnet + wall screw) 3D-printable tablet mounting system designed for **Amazon Fire HD 10 (11th/13th Gen)**, **Fire HD 8 (10th/12th Gen)**, and **generic 7"–10" Android tablets** (`7.5–10.5 mm` bare thickness).

All three mount architectures are included on separate plates in a single Bambu Studio `.3mf` project, sharing the same `20 × 3 mm` glue-in neodymium magnet pockets, flush `#8 / M4` countersunk wall screw holes, camera-notched quick-release top slide-lock latch, and `100%` support-free `45°` dovetail geometry.

![All Three Mount Styles — Front](renders/assembly_all.png)

![All Three Mount Styles — Rear Magnet & Screw Layout](renders/assembly_all_back.png)

## Ready-to-Print Bambu Studio Project

- **`Tablet_Mount_System_PETG.3mf`** — 6 plates configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, zero supports, per-object `4–5 mm` outer brims on narrow wings and locking pins):

| Plate | Mount Style | Fits | Magnets (`20×3 mm`) | Screws (`#8 / M4`) | Est. Time | Filament |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: |
| **1** | **Universal 4-Piece Edge Clips** | Any 7"–10" (`7.5–10.5 mm` thick), portrait or landscape | 6–8 | 4–5 | 2h 55m | 75 g |
| **2** | **Adjustable Linked Crossbar** | Any 7"–10" (`172–264 W × 104–172 H mm`), prevents fridge drift | 4 | 2–4 | 3h 15m | 81 g |
| **3** | **Fire HD 10 Cradle** | Fire HD 10 (11th/13th Gen, `246–247 × 165–166 × 8.6–9.2 mm`) | 4 | 3 | 3h 34m | 106 g |
| **4** | **Fire HD 8 Cradle** | Fire HD 8 (10th/12th Gen, `202 × 137.3 × 9.6–9.7 mm`) | 4 | 3 | 3h 10m | 91 g |
| **5** | **Generic 10" Android Cradle** | Generic 10" Android (`~242–245 × 160–163 × 7.5–9.8 mm`) | 4 | 3 | 3h 34m | 106 g |
| **6** | **Generic 7" Android Cradle** | Generic 7" Android / Fire 7 (`~181–189 × 116–119 × 8.5–10.2 mm`) | 4 | 3 | 2h 55m | 82 g |

*(All 6 plates verified via Bambu Studio CLI `--export-3mf` and `--debug 2 --slice 0` with zero floating-region/overhang warnings and zero off-plate shifts.)*

## Mount Styles

### Plate 1 — Universal 4-Piece Edge Clips
![Universal Edge Clips](renders/style1_clips.png)
- **Most minimal footprint**; works in portrait or landscape on any 7"–10" tablet.
- Includes `2×` bottom support J-cleats (2 magnets + 1 screw each), `2×` compact side-stop cleats (1 magnet + 1 screw each), `1×` top slide-lock base (2 magnets + 1 screw hidden behind the latch), and `1×` quick-release top latch.
- Position the clips anywhere along clean edge sections to avoid USB-C ports, volume buttons, power buttons, and speakers.

### Plate 2 — Adjustable Linked Crossbar
![Adjustable Linked Crossbar](renders/style2_crossbar.png)
- **Best for fridge doors** where individual magnetic clips could drift if bumped.
- Single rigid H-spine (`152 × 114 mm`, stays hidden behind even a 7" tablet) with a coplanar height-adjustable vertical carrier (`6 mm` pin steps + `2.5 mm` latch micro-detents) and two sliding bottom-corner L-wings (`8 mm` pin steps, `172–264 mm` width).
- Bottom corner wings wrap only `24 mm` up the sides, leaving all upper/middle USB ports, headphone jacks, speakers, and power/volume buttons completely exposed.

### Plates 3–6 — Per-Tablet Dedicated Cradles
![Fire HD 10 Dedicated Cradle](renders/style3_fire_hd_10.png)
- Exact-fit skeletonized H-frame backplate with slide-in bottom L-corner wings locked by flush rear-entry pins (or a drop of CA glue).
- Top quick-release slide-lock latch features an **`18 mm` center front-camera cutout** and dual spring-flex detents (`LOCKED` / `OPEN`) so you can slide the latch up `13 mm` with one thumb and lift the tablet straight out.

## Hardware & Assembly

- **Fridge Mounting:** Glue **`20 × 3 mm` N52 neodymium disc magnets** into the chamfered rear pockets (`Ø20.35 × 3.25 mm`) using CA glue or 2-part epoxy. Magnets sit flush with the back face for full holding force; optionally apply a strip of thin painter's tape or matte vinyl over the back face to protect stainless/painted fridge doors and boost shear friction.
- **Wall Mounting:** Fasten through the `#8 / M4` countersunk holes (`Ø4.6 mm` shank, `Ø9.2 mm` countersink). Screw heads sit recessed `3.8 mm` behind the tablet-back plane (`Z = 8.6 mm`) so they never scratch the tablet. On `clip_top_base` and dedicated cradles, drive the upper-center screw *before* sliding in the top latch.
- **Pin Assembly (Plates 2–6):** Insert printed locking pins from the **rear (`Z = 0`)** so the pin heads seat flush in their rear counterbores; once mounted against the fridge or wall, pins are trapped from both sides and cannot back out.

## Print Settings (Bambu Lab P2S)

- **Material:** **Generic PETG** (recommended for spring-detent durability and fridge/kitchen heat) or **Generic PLA**
- **Profile:** `0.20mm Standard @BBL P2S`, `0.4 mm` nozzle, Textured PEI plate
- **Strength:** 3 walls, 20% gyroid infill, 4 bottom / 5 top shell layers
- **Supports / Brim:** **Zero supports** — all parts sit flush at `Z = 0` with `≤ 45°` overhangs. Per-object `4–5 mm` outer brims are pre-configured on the long dovetail wings and locking pins to prevent PETG edge lift.

## Customizing & Re-Exporting

All dimensions (`mag_d`, `mag_h`, `slot_d_univ`, and per-tablet `t_*_w / h / d` presets) are exposed at the top of [`tablet_mount_system.scad`](./tablet_mount_system.scad).

```bash
# Example: re-export a custom Fire HD 10 backplate
openscad --export-format binstl -D 'part="fire_hd_10_backplate"' -o stl/fire_hd_10_backplate.stl tablet_mount_system.scad

# Rebuild the 6-plate Bambu Studio .3mf
python3 src/build_3mf.py
```
