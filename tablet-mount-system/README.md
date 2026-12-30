# Universal Ratcheting Tablet Mount System

Minimal, single-plate, dual-mount (fridge magnet + wall screw) 3D-printable tablet mount that adjusts to fit **Amazon Fire HD 10 (9th/11th/13th Gen)**, **Fire HD 8 (10th/12th Gen)**, and **generic 7"–10" Android tablets** (`7.5–10.5 mm` bare thickness) — with **zero loose pegs**, **captive dovetail channels on all axes**, **`2.2 mm` fine ratcheting increments**, and a **front-accessible pinch-to-release thumb paddle** for removing tablets even when screwed flush to a wall.

![Universal Ratcheting Tablet Mount — Front](renders/assembly_front.png)

![Fits 7-inch, Fire HD 8, and Fire HD 10](renders/assembly_sizes.png)

![Rear Magnet & Screw Layout](renders/assembly_back.png)

## Ready-to-Print Bambu Studio Project

- **`Tablet_Mount_System_PETG.3mf`** — **1 plate (5 parts)** configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, zero supports, `5 mm` outer brim on the two wings only):
  - **Est. print time:** `3h 11m`
  - **Filament:** `91 g` PETG
  - **Clamping range:** `174–266 mm` wide × `106–174 mm` tall in **`2.2 mm` ratchet increments** (`±1.1 mm` fit), `11.0 mm` channel depth for `7.5–10.5 mm` bare tablets.

*(Verified via Bambu Studio CLI `--debug 2 --slice 0 --outputdir` with exit code `0` and zero floating-region, overhang, or brim-conflict warnings.)*

## Included Parts (`stl/`)

| File | Role | Orientation & Notes |
| :--- | :--- | :--- |
| `mount_spine.stl` | Main H-spine (`156 × 114 × 8.6 mm`) | Prints flat on `Z = 0`. Captive 45° dovetail tracks on both bottom & center-vertical axes, `4× 20×3 mm` magnet pockets, `4× #8/M4` wall screw holes, twin horizontal ratchet pawls, recessed `2.2 mm` vertical rack. |
| `wing_left.stl` / `wing_right.stl` | Captive bottom L-corner wings (`92 × 17.7 × 28 mm`) | Print upright on `Z = 0` (`5 mm` outer brim). Wrap only `24 mm` up each side edge (clearing all USB-C ports, headphone jacks, speakers, and power/volume buttons). `2.2 mm` upward-facing sawtooth teeth. |
| `top_ratchet_bar.stl` | Captive vertical ratchet slider (`44.8 × 96 × 12 mm`) | Prints flat on `Z = 0`. Slides inside the Spine's captive vertical dovetail track (cannot fall out). Integrated 1-piece parallelogram flexure (`< 1.9%` PETG strain), rigid upward-load stop, `4×` pawl teeth, and prominent `12 mm` ribbed front-accessible thumb release paddle. |
| `top_bezel_cap.stl` | Snap/glue-on top bezel hook (`42 × 19.8 × 15.2 mm`) | Prints upright on flat top bridge (`0°` overhang). `18 mm` center front-camera cutout + mortise pocket that sleeves onto `top_ratchet_bar`. |

![Top Ratchet Bar Mechanism](renders/detail_ratchet_bar.png)

## Hardware & Assembly

1. **Attach Top Cap:** Press `top_bezel_cap` firmly onto the upper tang of `top_ratchet_bar` (add a drop of CA glue for a permanent bond). Ensure the right-side release paddle sits cleanly beside the right edge of the cap with a `~2 mm` squeeze gap (which also acts as a built-in over-flex stop).
2. **Slide into Captive Tracks:**
   - Slide `wing_left` and `wing_right` into the left & right ends of the Spine's bottom captive dovetail track (*click-click-click* inward).
   - Squeeze the thumb release paddle on `top_ratchet_bar` inward and slide the bar straight down into the Spine's center vertical captive dovetail track.
3. **Fridge Mounting:** Glue **`4× 20 × 3 mm` N52 neodymium disc magnets** into the chamfered rear pockets (`Ø20.35 × 3.25 mm`) with CA glue or epoxy. Optionally cover the back with thin painter's tape or matte vinyl to protect fridge paint and increase shear grip.
4. **Wall Mounting:** Fasten through the **`4× #8 / M4` countersunk holes** (`Ø4.6 mm` shank, `Ø9.2 mm` countersink). Screw heads sit recessed `3.8 mm` behind the tablet-back plane (`Z = 8.6 mm`) so they never scratch the tablet.

## Daily Use & Wall Disassembly

- **Locking a tablet in:** Set the tablet into the bottom wings and push down on the top bezel cap (*click-click-click* every `2.2 mm`) until snug.
- **Removing a tablet (even while screwed to a wall):** Pinch the ribbed **right-side thumb paddle** inward toward the top bezel cap (`~1.8 mm`) and slide the top arm up `15 mm`, then lift the tablet straight out.
- **Resizing or removing the bottom wings (while mounted on a wall):** With the tablet lifted out, push up on the two front-accessible **horizontal pawl lift tabs** on the Spine (`X = ±41 mm`) and slide either wing out or click it inward to match a new tablet width.

## Print Settings (Bambu Lab P2S)

- **Material:** **Generic PETG** *(strongly recommended for elastic ratchet flexure durability)*
- **Profile:** `0.20mm Standard @BBL P2S`, `0.4 mm` nozzle, Textured PEI plate
- **Strength:** 3 walls, 20% gyroid infill, 4 bottom / 5 top shell layers
- **Supports / Brim:** **Zero supports**; `5 mm` outer brim pre-configured on `wing_left` and `wing_right` only

## Re-Exporting from OpenSCAD

```bash
for p in mount_spine wing_left wing_right top_ratchet_bar top_bezel_cap; do
  openscad --export-format binstl -D "part=\"$p\"" -o "stl/$p.stl" tablet_mount_system.scad
done
python3 src/build_3mf.py
```
