# Universal Ratcheting Tablet Mount System

Minimal, single-plate, dual-mount (fridge magnet + wall screw) 3D-printable tablet mount that adjusts to fit **Amazon Fire HD 10 (9th/11th/13th Gen)**, **Fire HD 8 (10th/12th Gen)**, and **generic 7"–10" Android tablets** (`7.5–10.5 mm` bare thickness) — with **zero loose pegs**, **tool-free snap-fit assembly** *(only the fridge magnets are glued)*, **captive dovetail channels on all axes**, **positive-locking `3.0 mm` ratchets**, and a **front-accessible two-finger pinch release** for removing tablets even when screwed flush to a wall.

![Universal Ratcheting Tablet Mount — Front](renders/assembly_front.png)

![Fits 7-inch, Fire HD 8, and Fire HD 10](renders/assembly_sizes.png)

![Rear Magnet & Screw Layout](renders/assembly_back.png)

## Ready-to-Print Bambu Studio Project

- **`Tablet_Mount_System_PETG.3mf`** — **1 plate (5 parts)** configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, zero supports, `5 mm` outer brim on the two wings only):
  - **Est. print time:** `3h 00m`
  - **Filament:** `79 g` PETG
  - **Clamping range:** `167–262 mm` wide × `107–174 mm` tall in **positive-locking `3.0 mm` ratchet increments** (`±1.5 mm` fit), `11.0 mm` channel depth for `7.5–10.5 mm` bare tablets.

*(Verified via Bambu Studio CLI `--debug 2 --slice 0 --outputdir` and `--slice 0 --export-3mf` with exit code `0` and zero floating-region, overhang, or brim-conflict warnings.)*

## Included Parts (`stl/`)

| File | Role | Orientation & Notes |
| :--- | :--- | :--- |
| `mount_spine.stl` | Compact truss spine (`138 × 114 × 9.2 mm`) | Prints flat on `Z = 0`. Captive `4.4 mm` 45° dovetail tracks on both axes, **`6× 20×3 mm` N52 magnet pockets**, `4× #8/M4` wall screw holes, **27-tooth `3.0 mm × 2.2 mm` vertical rack**, and **fully detached horizontal wing pawls** floating inside through-cut open-air bays (zero backplate welding) with `9 × 5 mm` ribbed front thumb-lift triggers (`~3.6 N` lift, `3× 3.0 mm` teeth). |
| `wing_left.stl` / `wing_right.stl` | Captive bottom L-corner wings (`86.5 × 18.25 × 28 mm`) | Print upright on `Z = 0` (`5 mm` outer brim). Compact `18 mm` corner pocket (clamps down to `167 mm`), `4.4 mm` thick dovetail bar, `28 mm` side height (clears USB-C ports, headphone jacks, speakers, and power/volume buttons), `22×` deep `3.0 mm × 2.2 mm` upward-facing sawtooth pockets. |
| `top_ratchet_bar.stl` | Captive vertical ratchet slider (`47.4 × 98.4 × 14.0 mm`) | Prints flat on `Z = 0`. `14.9 × 4.4 mm` solid dovetail core with FEA-tuned inclined vertical flexure blades (`~6.5 N` firm pinch, `2.2–2.7 mm` parallel tooth retraction, `< 2.5%` PETG strain), `8×` chunky `3.0 mm × 2.05 mm` pawl teeth (`≥ 1.2 mm` net interlock even after slop & nozzle rounding), `> 40 kgf` rigid compression stop, **rectangular tang snap-lock window**, and `14 mm` ribbed trigger paddle. |
| `top_bezel_cap.stl` | Snap-fit top bezel cap (`42.7 × 20.4 × 17.8 mm`) | Prints upright on flat top bridge (`0°` overhang). **Built-in tool-free rear snap-fit cantilever latch** (`~7.5 N` click-in, zero glue, fingernail-releasable from the rear), matching left vertical finger-grip ribs, and `18 mm` center front-camera cutout. |

![Top Ratchet Bar Mechanism](renders/detail_ratchet_bar.png)

![Spine Open-Air Horizontal Pawls](renders/detail_spine.png)

## Hardware & Assembly

1. **Snap on Top Cap (Zero Glue):** Push `top_bezel_cap` firmly straight down onto the upper tang of `top_ratchet_bar` until the rear cantilever latch clicks into the tang window. The right-side ribbed trigger paddle sits flush beside the cap with a `4.0 mm` squeeze gap (acting as a built-in over-flex stop).
2. **Slide into Captive Tracks:**
   - Slide `wing_left` and `wing_right` into the left & right ends of the Spine's bottom captive dovetail track (*click-click-click* inward every `3.0 mm`).
   - Pinch the ribbed trigger paddle toward the top cap and slide `top_ratchet_bar` straight down into the Spine's center vertical captive dovetail track.
3. **Fridge Mounting:** Glue **`6× 20 × 3 mm` N52 neodymium disc magnets** into the chamfered rear pockets (`Ø20.35 × 3.25 mm` — 2 in the bottom rail + 4 in the outer truss pods) with CA glue or epoxy. Optionally cover the back with thin painter's tape or matte vinyl/rubber tape to protect fridge paint and boost shear grip.
4. **Wall Mounting:** Fasten through the **`4× #8 / M4` countersunk holes** (`Ø4.6 mm` shank, `Ø9.2 mm` countersink). Screw heads sit recessed `4.4 mm` behind the tablet-back plane (`Z = 9.2 mm`) so they never scratch the tablet.

## Daily Use & Wall Disassembly

- **Locking a tablet in:** Set the tablet into the bottom wings and push down on the top bezel cap (*click-click-click* every `3.0 mm`) until snug.
- **Removing a tablet (even while screwed to a wall):** Pinch the ribbed **right-side trigger paddle** inward against the cap's **left ribbed edge** (`~3 mm` travel, `~6.5 N` / `1.5 lbf` pinch) and slide the top arm up `15 mm`, then lift the tablet straight out.
- **Resizing or removing the bottom wings (while mounted on a wall):** With the tablet lifted out, hook a finger or thumb under the ribbed horizontal pawl triggers in the open-air lower bays (`X = ±56 mm`, `~3.6 N` lift) and slide either wing out or click it inward to match a new tablet width.

## Print Settings (Bambu Lab P2S)

- **Material:** **Generic PETG** *(strongly recommended for elastic ratchet & snap flexure durability)*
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
