# Universal Ratcheting Tablet Mount System

Minimal, single-plate, dual-mount (fridge magnet + wall screw) 3D-printable tablet mount that adjusts to fit **Amazon Fire HD 10 (9th/11th/13th Gen)**, **Fire HD 8 (10th/12th Gen)**, and **generic 7"–10" Android tablets** (`7.5–10.5 mm` bare thickness) — with **zero loose pegs**, **captive dovetail channels on all axes**, **`2.2 mm` fine ratcheting increments**, and a **front-accessible pinch-to-release thumb paddle** for removing tablets even when screwed flush to a wall.

![Universal Ratcheting Tablet Mount — Front](renders/assembly_front.png)

![Fits 7-inch, Fire HD 8, and Fire HD 10](renders/assembly_sizes.png)

![Rear Magnet & Screw Layout](renders/assembly_back.png)

## Ready-to-Print Bambu Studio Project

- **`Tablet_Mount_System_PETG.3mf`** — **1 plate (5 parts)** configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, zero supports, `5 mm` outer brim on the two wings only):
  - **Est. print time:** `2h 54m`
  - **Filament:** `78 g` PETG
  - **Clamping range:** `167–262 mm` wide × `108–174 mm` tall in **`2.2 mm` ratchet increments** (`±1.1 mm` fit), `11.0 mm` channel depth for `7.5–10.5 mm` bare tablets.

*(Verified via Bambu Studio CLI `--debug 2 --slice 0 --outputdir` with exit code `0` and zero floating-region, overhang, or brim-conflict warnings.)*

## Included Parts (`stl/`)

| File | Role | Orientation & Notes |
| :--- | :--- | :--- |
| `mount_spine.stl` | Compact truss spine (`138 × 114 × 9.2 mm`) | Prints flat on `Z = 0`. Narrowed 18 mm for snug 7" fit, captive `4.4 mm` 45° dovetail tracks on both axes, **`6× 20×3 mm` N52 magnet pockets**, `4× #8/M4` wall screw holes, wide-clearance (`≥ 1.7 mm` gaps, `2.2 mm` tip gap) tension-loaded outer horizontal pawls (`~2.2 N` thumb lift) with `13.5 × 10.5 mm` thumb-scoop cutouts, and 36-tooth vertical rack. |
| `wing_left.stl` / `wing_right.stl` | Captive bottom L-corner wings (`86.5 × 18.2 × 28 mm`) | Print upright on `Z = 0` (`5 mm` outer brim). Compact `18 mm` corner pocket (clamps down to `167 mm`), `4.4 mm` thick dovetail bar, `24 mm` side height (clears all USB-C ports, headphone jacks, speakers, and power/volume buttons), 29 upward-facing `2.2 mm` sawtooth teeth. |
| `top_ratchet_bar.stl` | Captive vertical ratchet slider (`44.8 × 96 × 12.5 mm`) | Prints flat on `Z = 0`. `16.2 × 4.4 mm` solid dovetail core (`+4.6×` stiffer) with two inclined vertical flexure blades (`~4.7 N` pinch release, `1.45–1.85 mm` parallel tooth retraction, `< 1.9%` PETG strain), `10×` pawl teeth, self-energizing upward cam + `> 40 kgf` rigid compression stop, and `12.5 mm` ribbed front-accessible thumb release paddle. |
| `top_bezel_cap.stl` | Tapered top bezel hook (`42 × 20.4 × 16.0 mm`) | Prints upright on flat top bridge (`0°` overhang). `18 mm` center front-camera cutout + `7.4 mm` deep mortise pocket that sleeves onto `top_ratchet_bar`. |

![Top Ratchet Bar Mechanism](renders/detail_ratchet_bar.png)

## Hardware & Assembly

1. **Attach Top Cap:** Press `top_bezel_cap` firmly onto the upper tang of `top_ratchet_bar` (add a drop of CA glue for a permanent bond). Ensure the right-side release paddle sits cleanly beside the right edge of the cap with a `~2 mm` squeeze gap (which also acts as a built-in over-flex stop).
2. **Slide into Captive Tracks:**
   - Slide `wing_left` and `wing_right` into the left & right ends of the Spine's bottom captive dovetail track (*click-click-click* inward).
   - Squeeze the thumb release paddle on `top_ratchet_bar` inward and slide the bar straight down into the Spine's center vertical captive dovetail track.
3. **Fridge Mounting:** Glue **`6× 20 × 3 mm` N52 neodymium disc magnets** into the chamfered rear pockets (`Ø20.35 × 3.25 mm` — 2 in the bottom rail + 4 in the outer truss pods) with CA glue or epoxy. Optionally cover the back with thin painter's tape or matte vinyl/rubber tape to protect fridge paint and boost shear grip.
4. **Wall Mounting:** Fasten through the **`4× #8 / M4` countersunk holes** (`Ø4.6 mm` shank, `Ø9.2 mm` countersink). Screw heads sit recessed `4.4 mm` behind the tablet-back plane (`Z = 9.2 mm`) so they never scratch the tablet.

## Daily Use & Wall Disassembly

- **Locking a tablet in:** Set the tablet into the bottom wings and push down on the top bezel cap (*click-click-click* every `2.2 mm`) until snug.
- **Removing a tablet (even while screwed to a wall):** Pinch the ribbed **right-side thumb paddle** inward toward the top bezel cap (`~2.0 mm` travel, `~4.7 N` / `1 lb` pinch) and slide the top arm up `15 mm`, then lift the tablet straight out.
- **Resizing or removing the bottom wings (while mounted on a wall):** With the tablet lifted out, reach into the `13.5 × 10.5 mm` thumb-scoop cutouts at `X = ±56 mm` to lift the horizontal pawl tabs (`~2.2 N`) and slide either wing out or click it inward to match a new tablet width.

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
