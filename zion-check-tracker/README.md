# Zion Check Tracker (v5 — PETG & PLA)

![Zion Check Tracker](./renders/preview.png)

Seven-round Zion Check tabletop tracker designed for Bambu Lab P2S (`0.4 mm` nozzle, Textured PEI plate) using stock Bambu Studio profiles.

## Deliverables

- **`Zion_Check_Tracker_PETG.3mf`** — 6-plate PETG project (`SHA-256: 39fa4dc97055fb4830e38150b165a43546a28f5009917f093d1821e1e02a58ad`)
- **`Zion_Check_Tracker_PLA.3mf`** — 6-plate PLA project (`SHA-256: cef7160afdcc6c755fda8a450676b97438460c160f0b6375c13a8054056caf2a`)
  - **Plate 1 — Barrel Core (standing):** Single-piece hollow heptagonal core (`124 mm` tall, `R_OUT = 34 mm`), printed vertically with zero supports, `45°` internal top cone, two enlarged `7`-flat axle sockets (`12 mm` deep, `AXLE_FLAT_R = 5.80 mm`, `+0.20 mm` radial clearance), and `7` recessed faceplate pockets (`119.2 × 26.0 × 1.20 mm` with `45°` upper overhang bevels).
  - **Plate 2 — Base Full (cards + notebook + pen):** Compact storage base (`2.0 mm` walls, flush pocket floors, flat back wall `Y = 37..56 mm`, `15 mm` pen bore, `38.5 × 68.0 × 65.2 mm` card pocket, `156 × 15 × 65.2 mm` notebook tray, `±63 mm` straight upright stands with flat `54.0 mm` axle saddles, slot-machine arrows `▷ ... ◁`).
  - **Plate 3 — Thin Faceplates (two color):** `7` flat `118.6 × 25.4 × 1.20 mm` (`6` layers) plates with inlaid red text (`AMS slot 1`) in blue plates (`AMS slot 3`), `6` AMS swaps total.
  - **Plate 4 — Axles and Bearing Caps:** `2 × axle_plug` (`27 mm` tall standing prisms, `0.6 mm` end chamfers) + `2 × bearing_cap` (`12.94 mm` half-moon U-channel bore, `12.27 mm` ceiling calibrated for the flat `54.0 mm` saddle).
  - **Plate 5 — Base Cards Only (no notebook/pen):** Keeps `deck_rim`, `big_card_pocket` (`38.5 × 68.0 × 65.2 mm`), flat-saddle stands, and timing arrows on a `200 × 96 mm` footprint (`~112 g`, `~3.3 hr`).
  - **Plate 6 — Base Minimal (stands only, no storage):** Low-profile `159 × 84 mm` base plate, straight upright stands lowered by `14.0 mm` (`BARREL_Z = 45.8 mm`, `5.8 mm` lowest-corner clearance above the `6 mm` base plate, `79.83 mm` overall height while preserving the identical `16.0 mm` Plate 4 cap pocket), flat saddles, and timing arrows (`~58 g`, `~2.0–2.3 hr`).
- **`Zion_Check_Tracker_Test_PETG.3mf`** (`SHA-256: 6ff48c2a8ef0956898d44c6546df99de5acdf66e47162545de998d7d60f0fe5b`) and **`Zion_Check_Tracker_Test_PLA.3mf`** (`SHA-256: 4f44555239246a07575227abfbea1c2a45021425659b0a1db656b1d4748e78cc`) — 1-plate `100%`-tolerance fit & legibility tests (`test_core`, `1` `test_faceplate`, `1 × axle_plug`, `1 × bearing_cap`).

## Switching Between PETG and PLA

Both `Zion_Check_Tracker_PETG.3mf` and `Zion_Check_Tracker_PLA.3mf` contain identical geometry:
- Open **`Zion_Check_Tracker_PETG.3mf`** to print directly with stock **`Generic PETG @BBL P2S`** (`255 °C` nozzle, `70 °C` bed, `0.95` flow).
- Open **`Zion_Check_Tracker_PLA.3mf`** to print directly with stock **`Generic PLA @BBL P2S`** (`220 °C` nozzle, `55 °C` bed, `0.98` flow).
- Alternatively, in Bambu Studio you can also change all 5 AMS filament dropdowns in a single `.3mf` from `Generic PETG @BBL P2S` to `Generic PLA @BBL P2S` (and select PLA spools when sending to the printer), because the only project-level overrides are `0.20mm Standard @BBL P2S` with `brim_width = 0` and `enable_support = 0`. Having both `.3mf` files avoids ever having to switch all 5 slots manually.

## Assembly

1. Glue the `2 × axle_plug` pieces into the top and bottom `7`-flat sockets of `barrel_core` (bottom out at `12 mm` depth, leaving `15 mm` protruding).
2. Glue the `7` thin faceplates into the `7` recessed pockets on `barrel_core` (`faceplate_0` = `10 Cards / Start | 2 Books` through `faceplate_6` = `12 Cards / No Discard | 3 Runs`).
3. Pick whichever base you want (Plate 2 Full, Plate 5 Cards Only, or Plate 6 Minimal), drop the barrel into the cradles, and slide the `2 × bearing_cap` pieces straight down into the upright slots (do not glue the axles).

## Rebuilding from Source

```bash
python3 src/build_zion_check_tracker.py
```

- Source: [`src/zion_check_tracker_v5.scad`](src/zion_check_tracker_v5.scad)
- Builder: [`src/build_zion_check_tracker.py`](src/build_zion_check_tracker.py)
- Exported STLs: `stl/`
- Superseded history & backups: `archive/`
