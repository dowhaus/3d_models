# Curvy Ogee Straw Dispenser

Vertical pull-up straw dispenser designed to fit inside a **9.0" (228.6 mm)** tall drawer with **7.75" (196.85 mm)** plastic straws. Styled with an interlocking sinusoidal ogee wave-lattice inspired by the MakerWorld *Decorative Cleaning Wipes Cover - Curvy*, combined with a classic soda-fountain lift tray, central post, dust-blocking lid, and flared knob.

![Curvy Ogee Straw Dispenser — Closed](renders/preview_iso.png)

| Lifted with Straws | Internal Cutaway |
| :---: | :---: |
| ![Lifted view](renders/preview_lifted.png) | ![Cutaway view](renders/preview_cutaway.png) |

## Dimensions & Capacity

- **Total assembled height:** `225.5 mm` (`8.88"`) — **`3.1 mm` (`0.12"`) clearance** under a `9.0"` drawer ceiling
- **Cup outer diameter:** `114.0 mm` (`4.49"`) at raised ribs & smooth collars (`110.0 mm` inside recessed ogee cells)
- **Cup inner diameter:** `104.0 mm` (`4.09"`) smooth cylinder
- **Cup height:** `210.0 mm` (`3.0 mm` solid floor, `207.0 mm` interior depth)
- **Lid outer diameter:** `114.8 mm` (`0.4 mm` dust-blocking overhang per side + `2.5 mm` double-beveled self-centering inner skirt)
- **Straw headroom inside closed cup:** `5.15 mm` to lid underside (`2.65 mm` clear below the dust-seal skirt) above `196.85 mm` (`7.75"`) straws
- **Approximate capacity:** ~190–230 standard `5.5–6.0 mm` drinking straws (loose packing around the central post)

## Files

- `straw_dispenser.3mf` — Pre-arranged 2-plate Bambu Studio project for **Bambu Lab P2S** (`0.4 mm` nozzle, Textured PEI)
- `straw_dispenser.scad` — Parametric OpenSCAD source for `lift_tray`, `lid`, `knob`, `post`, and assembled/cutaway previews
- `src/generate_cup.py` — Pure-Python watertight manifold generator for `stl/cup.stl`
- `src/build_3mf.py` — Pure-Python builder for `straw_dispenser.3mf`
- `stl/` — Exported manifold STLs (`cup.stl`, `lid.stl`, `lift_tray.stl`, `knob.stl`, `post.stl`)

## Print Settings (Bambu Lab P2S)

Configured with stock **`Generic PLA @BBL P2S`** and **`0.20mm Standard @BBL P2S`** profiles (`0.20 mm` layer height, `3` walls, `15%` gyroid infill, **no supports**, **no brim**).

| Plate | Parts | Est. Time | Est. Filament |
| :--- | :--- | :---: | :---: |
| Plate 1 | `cup.stl` (upright) | ~9 h 12 min | ~295.0 g |
| Plate 2 | `post.stl` (flat), `lid.stl` (upside-down), `lift_tray.stl` (upside-down), `knob.stl` (upside-down) | ~2 h 12 min | ~74.3 g |

> **Why every part prints support-free:** `lid`, `lift_tray`, and `knob` print upside-down with flat Textured PEI top faces, and `post` prints flat on its side so pulling up on the knob loads the filament strands along their length rather than across Z-layers.

## Assembly (Tool-Free, No Glue Required)

1. Flip `lift_tray` so the recessed T-flange pocket faces down, and push `post` up through the center hole until the bottom T-flange seats flush inside the pocket.
2. Slide `lid` down over the top of `post` (dust-seal skirt facing down toward the tray).
3. Press `knob` firmly onto the split cantilever snap-barb protruding through the top of `lid` until it clicks. *(Optional: a small drop of CA glue on the knob joint eliminates any slight rattle.)*
4. Lower the assembled lift mechanism into `cup`, load your `7.75"` straws, and set the lid down.

## Regenerating

```sh
python3 src/generate_cup.py
for p in lift_tray lid knob post; do
  openscad -D "part=\"${p}\"" -o "stl/${p}.stl" straw_dispenser.scad
done
python3 src/build_3mf.py
```
