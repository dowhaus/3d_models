# RV Kitchen Tech Rack

Modular, vibration-safe wall-mount brackets for the **2005 Forest River Georgetown** kitchen counter wall. All cables exit the **right (`+X`) side** toward the 12V USB-C PD and Anderson Powerpole sockets.

![RV Kitchen Tech Rack Assembly](renders/assembly.png)

## Ready-to-Print Bambu Studio Project

- **`RV_Kitchen_Tech_Rack_PETG.3mf`** — 4 plates configured for **Bambu Lab P2S** (`0.20mm Standard @BBL P2S`, `Generic PETG @BBL P2S`, `0.4 mm` nozzle, Textured PEI, 3 walls, 20% gyroid infill, no supports):
  - **Plate 1:** `ha_green` + `drok` + `rvlock_bridge_lid` (rotated 90°)
  - **Plate 2:** `utr_lr` + `rvlock_bridge`
  - **Plate 3:** `minternet_g4ar` *(print only if your gateway sticker says `TMO-G4AR`)*
  - **Plate 4:** `minternet_g4se` *(print only if your gateway sticker says `TMO-G4SE`)*

*(Verified with Bambu Studio CLI `--export-3mf` and `--slice 0` across all 4 plates — exit code 0.)*

## Included Parts (`stl/`)

| File | Device | Dimensions (mm) | Notes |
| --- | --- | --- | --- |
| `ha_green.stl` | Home Assistant Green (`112 × 112 × 33.6 mm`) | `126.5 × 147.0 × 41.8` | Slide in from right, vented back, zip-tie retention slots |
| `utr_lr.stl` | UniFi Travel Router LR (`96 × 65 × 19.5 mm`) | `110.1 × 99.6 × 27.8` | Slide in from right, vented back, zip-tie retention slots |
| `drok.stl` | DROK 9–36V→12V 3A (`B0B6VL787X`) | `81.0 × 72.0 × 12.0` | Universal zip-tie saddle, right-side cable-comb tabs |
| `rvlock_bridge.stl` | RVLock V4 fob + Shelly Plus Uni (`9–28V DC`) | `129.0 × 75.0 × 14.0` | Dual-bay tray, wire notch in divider, zip-tie channels, right cable-comb tabs |
| `rvlock_bridge_lid.stl` | Press-fit dust cover for `rvlock_bridge` | `120.0 × 49.0 × 8.9` | Friction-fit skirt (`0.30 mm` clearance), vents over Shelly Plus Uni, right wire notch |
| `minternet_g4ar.stl` | Mint/T-Mobile **TMO-G4AR** (`180 × 76 × 228 mm`) | `191.0 × 87.0 × 77.0` | Standing cradle, vented base, strap slots, right cable notch |
| `minternet_g4se.stl` | Mint/T-Mobile **TMO-G4SE** (`115 × 120 × 191 mm`) | `126.0 × 131.0 × 77.0` | Alternative cradle if your gateway sticker says `TMO-G4SE` |

## Print Settings (Bambu Lab P2S)

- **Material:** **Generic PETG** or **ASA/ABS** *(do not use PLA — parked RV summer heat will warp it)*
- **Profile:** `0.20mm Standard @BBL P2S`, `0.4 mm` nozzle, Textured PEI plate
- **Strength:** 3–4 walls, 20% gyroid infill
- **Supports:** None required (all parts print flat on their base/backplate)
- **Suggested Plate Layout (`256 × 256 mm`):**
  - Plate 1: `ha_green.stl` + `utr_lr.stl` (rotated 90°) + `drok.stl`
  - Plate 2: `minternet_g4ar.stl` *or* `minternet_g4se.stl` (whichever matches your gateway sticker)

## Mounting & Assembly

1. Mount with **#8 / M4 countersunk wood screws** into cabinet framing or reinforced RV wall backing.
2. Slide HA Green and UTR-LR in from the right (`+X`). Run a zip tie vertically through the top/bottom right corner slots to keep devices from sliding out during travel.
3. Secure the Minternet gateway with a velcro strap or long zip tie looped through the upper back-wall strap slots.
4. Use the right-side anchor tabs for cable strain relief.

## Re-exporting from OpenSCAD

```bash
openscad -D 'part="ha_green"' -o stl/ha_green.stl rv_kitchen_tech_rack.scad
openscad -D 'part="utr_lr"' -o stl/utr_lr.stl rv_kitchen_tech_rack.scad
openscad -D 'part="drok"' -o stl/drok.stl rv_kitchen_tech_rack.scad
openscad -D 'part="rvlock_bridge"' -o stl/rvlock_bridge.stl rv_kitchen_tech_rack.scad
openscad -D 'part="rvlock_bridge_lid"' -o stl/rvlock_bridge_lid.stl rv_kitchen_tech_rack.scad
openscad -D 'part="minternet_g4ar"' -o stl/minternet_g4ar.stl rv_kitchen_tech_rack.scad
openscad -D 'part="minternet_g4se"' -o stl/minternet_g4se.stl rv_kitchen_tech_rack.scad
```
