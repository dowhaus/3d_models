# Zion Check Tracker (v5 — PETG & PLA)

![Zion Check Tracker](./renders/preview.png)

Seven-round Zion Check tabletop tracker designed for Bambu Lab P2S (`0.4 mm` nozzle, Textured PEI plate) using stock Bambu Studio profiles.

## Deliverables

- **`Zion_Check_Tracker_PETG.3mf`** — 8-plate PETG project (`SHA-256: 2246a34ff3d436a2a72637d89ffe40c3a109f2259777140465340f4895a3599d`)
- **`Zion_Check_Tracker_PLA.3mf`** — 8-plate PLA project (`SHA-256: 6cdb0044401eaefbe12090dcca57e84a5f371cbf41dfcce5edf0e4a4036545fd`)
  - **Plate 1 — Barrel Core, Axles & Bearing Caps (Full Size):** Standing hollow heptagonal core (`124 mm` tall, `R_OUT = 34 mm`), `2 × axle_plug` (`27 mm` tall standing prisms, `0.6 mm` end chamfers), and `2 × bearing_cap` (`12.94 mm` half-moon U-channel bore, `12.27 mm` ceiling calibrated for the flat `54.0 mm` saddle).
  - **Plate 2 — Base Full (cards + notebook + pen):** Compact storage base (`2.0 mm` walls, flush pocket floors, flat back wall `Y = 37..56 mm`, `15 mm` pen bore, `38.5 × 68.0 × 65.2 mm` card pocket, `156 × 15 × 65.2 mm` notebook tray, `±63 mm` straight upright stands with flat `54.0 mm` axle saddles, slot-machine arrows `▷ ... ◁`).
  - **Plate 3 — Thin Faceplates (two color):** `7` flat `118.6 × 25.4 × 1.20 mm` (`6` layers) plates with inlaid red text (`AMS slot 1`) in blue plates (`AMS slot 3`), `6` AMS swaps total.
  - **Plate 4 — Base Cards Only (no notebook/pen):** Keeps `deck_rim`, `big_card_pocket` (`38.5 × 68.0 × 65.2 mm`), flat-saddle stands, and timing arrows on a `200 × 96 mm` footprint (`~112 g`, `~3.3 hr`).
  - **Plate 5 — Base Minimal (stands only, no storage):** Low-profile `159 × 84 mm` base plate, straight upright stands lowered by `14.0 mm` (`BARREL_Z = 45.8 mm`, `5.8 mm` lowest-corner clearance above the `6 mm` base plate, `79.83 mm` overall height while preserving the identical `16.0 mm` Plate 1 cap pocket), flat saddles, and timing arrows (`~58 g`, `~2.0–2.3 hr`).
  - **Plate 6 — Travel Barrel Core, Axles & Bearing Caps (`70%` scale):** `86.8 mm` tall barrel (`R_OUT = 23.8 mm`), `2 × travel_axle_plug` (`22 mm` tall, `AXLE_FLAT_R = 4.20 mm`, `+0.20 mm` socket clearance), and `2 × travel_bearing_cap` (`+0.03 mm` snug bore clearance preserved for friction & flat-saddle settling).
  - **Plate 7 — Travel Thin Faceplates (two color, `70%` scale):** `7` flat `81.4 × 17.05 × 1.20 mm` (`6` layers) inlaid plates (`3.78 mm` / `5.25 mm` bold text for clean `0.4 mm` nozzle printing) with `0.30 mm` pocket clearance per side preserved.
  - **Plate 8 — Travel Base Minimal (`70%` scale):** Compact `113.8 × 60.5 mm` travel base with upright stands, timing arrows, and `12.0 mm` cap pocket (`1.0 mm` barrel end clearance per side).
- **`Zion_Check_Tracker_Test_PETG.3mf`** (`SHA-256: ea8f0d12e3f125a5320a9c2b78d21e241a74d92be65e06d076f31f8b54c19004`) and **`Zion_Check_Tracker_Test_PLA.3mf`** (`SHA-256: 2838dd1269677123cff6bc9451c9d2c2065383c7aaccacd08d1e523bfb3ed6b9`) — 1-plate `100%`-tolerance fit & legibility tests (`test_core`, `1` `test_faceplate`, `1 × axle_plug`, `1 × bearing_cap`).

## Switching Between PETG and PLA

Both `Zion_Check_Tracker_PETG.3mf` and `Zion_Check_Tracker_PLA.3mf` contain identical geometry:
- Open **`Zion_Check_Tracker_PETG.3mf`** to print directly with stock **`Generic PETG @BBL P2S`** (`255 °C` nozzle, `70 °C` bed, `0.95` flow).
- Open **`Zion_Check_Tracker_PLA.3mf`** to print directly with stock **`Generic PLA @BBL P2S`** (`220 °C` nozzle, `55 °C` bed, `0.98` flow).
- Alternatively, in Bambu Studio you can also change all 5 AMS filament dropdowns in a single `.3mf` from `Generic PETG @BBL P2S` to `Generic PLA @BBL P2S` (and select PLA spools when sending to the printer), because the only project-level overrides are `0.20mm Standard @BBL P2S` with `brim_width = 0` and `enable_support = 0`. Having both `.3mf` files avoids ever having to switch all 5 slots manually.

## Assembly

1. Glue the `2 × axle_plug` pieces into the top and bottom `7`-flat sockets of `barrel_core` (bottom out at `12 mm` depth, leaving `15 mm` protruding).
2. Glue the `7` thin faceplates into the `7` recessed pockets on `barrel_core` (`faceplate_0` = `10 Cards / Start | 2 Books` through `faceplate_6` = `12 Cards / No Discard | 3 Runs`).
3. Pick whichever base you want (Plate 2 Full, Plate 4 Cards Only, or Plate 5 Minimal — or Plate 8 for the travel set), drop the barrel into the cradles, and slide the `2 × bearing_cap` pieces straight down into the upright slots (do not glue the axles).

## Rebuilding from Source

```bash
python3 src/build_zion_check_tracker.py
```

- Source: [`src/zion_check_tracker_v5.scad`](src/zion_check_tracker_v5.scad)
- Builder: [`src/build_zion_check_tracker.py`](src/build_zion_check_tracker.py)
- Exported STLs: `stl/`
- Superseded history & backups: `archive/`
