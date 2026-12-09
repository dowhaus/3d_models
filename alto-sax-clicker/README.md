# Alto Saxophone Fidget Clicker

![Alto Saxophone Fidget Clicker](./renders/preview_iso.png)

AI-generated alto saxophone fidget clicker for **7 Cherry MX-style switches** (6 front pearl keys + 1 back thumb octave key).

## Files

- `alto_sax_clicker.3mf` — Bambu Studio project (Bambu Lab P2S, 0.4 mm nozzle) pre-tuned for **SUNLU Gold Silk PLA+**
- `alto_sax_clicker.scad` — Parametric OpenSCAD source
- `stl/` — Individual STL parts (`left_half.stl`, `right_half.stl`, `alignment_pins.stl`, `pearl_keycaps_6.stl`, `octave_keycap.stl`)
- `renders/` — Multi-angle OpenSCAD preview renders

## SUNLU Gold Silk PLA+ Print Settings (Baked into `.3mf`)

Silk PLA+ has elastomer/gloss additives that cause delamination and spaghetti failures if printed at standard Bambu PLA speeds:

- **Layer height:** `0.16 mm` (`3` wall loops, `15%` gyroid infill)
- **Nozzle temp:** `230 °C` first layer / `228 °C` other layers
- **Bed temp (Textured PEI):** `65 °C` first layer / `60 °C` other layers
- **Outer wall speed:** `50 mm/s` (uniform gloss + strong layer bonding)
- **Max volumetric speed:** `8.5 mm³/s` (prevents extruder skipping/under-extrusion)
- **Adhesion & collision prevention:** `5 mm` outer brim + `reduce_crossing_wall` enabled + gyroid infill
- **Tip:** Dry Silk PLA+ before printing (`~50 °C` for 4–6 h) if you see stringing or popping, and wash the PEI plate with dish soap + warm water before printing.

## Assembly

1. Insert the 5 alignment pins into one half of the body.
2. Apply CA (superglue) to the mating face and press `left_half` and `right_half` together.
3. Snap 7 Cherry MX-style switches into the sockets (retention clips on top/bottom edges).
4. Press the 6 round pearl keycaps onto the front switches and the teardrop keycap onto the back thumb octave switch.
