// Parametric RV Kitchen Tech Rack (2005 Forest River Georgetown)
// Holds: Home Assistant Green, UniFi Travel Router LR (UTR-LR),
//        DROK 9-36V->12V 3A converter, and Mint/T-Mobile Minternet Gateway.
//
// Orientation: Mounted on interior kitchen wall above counter.
// ALL cables exit the RIGHT (+X) side toward the 12V USB/Anderson wall sockets.
// Recommended material: PETG or ASA/ABS (do NOT use PLA in a parked RV).
// Recommended print: 0.4 mm nozzle, 0.20 mm layers, 3-4 walls, 20% gyroid infill, NO supports.

/* [Render Selection] */
part = "assembly"; // [assembly, ha_green, utr_lr, drok, rvlock_bridge, rvlock_bridge_lid, minternet_g4ar, minternet_g4se]

/* [Common Tolerances & Hardware (mm)] */
wall = 3.5;
back_t = 4.0;
lip_w = 8.0;          // front retaining lip width
screw_d = 4.6;        // #8 / M4 wood screw shank clearance
screw_cs_d = 9.0;     // countersink outer diameter
screw_cs_h = 2.6;     // countersink depth
ear_h = 13.0;         // top/bottom mounting ear projection
fillet_r = 3.0;
zip_w = 5.2;          // zip-tie slot width (fits standard 4.8 mm ties)
zip_h = 2.4;          // zip-tie slot thickness
$fn = 36;

/* [Home Assistant Green (112 x 112 x 32 mm, ~33.6 mm w/ feet)] */
ha_w = 112.0;
ha_h = 112.0;
ha_d = 33.6;
ha_clr_xy = 1.0;
ha_clr_z = 1.4;

/* [UniFi Travel Router LR (96 x 65 x 19.5 mm)] */
utr_w = 96.0;
utr_h = 65.0;
utr_d = 19.5;
utr_clr_xy = 0.8;
utr_clr_z = 1.5;

/* [DROK 9-36V->12V 3A Converter (B0B6VL787X) Universal Saddle] */
drok_max_w = 68.0;
drok_max_h = 46.0;

/* [RVLock V4 Bridge Tray (Shelly Plus Uni + RVLock V4 Fob)] */
fob_bay_w = 68.0;    // generous pocket for RVLock V4 fob (~62 x 36 x 14 mm)
fob_bay_h = 42.0;
uni_bay_w = 42.0;    // Shelly Plus Uni (~37 x 21 x 16 mm) + wire bend room
uni_bay_h = 42.0;
rvlock_rail_h = 10.0;

/* [Minternet / T-Mobile 5G Gateway] */
g4ar_w = 180.0; g4ar_d = 76.0;  // TMO-G4AR (Arcadyan) 228 H x 180 W x 76 D
g4se_w = 115.0; g4se_d = 120.0; // TMO-G4SE (Sercomm)  191 H x 115 W x 120 D
gw_clr = 2.0;
gw_back_h = 72.0;
gw_front_h = 24.0;
gw_side_h = 42.0;

// --- Helpers ---
module rounded_rect_2d(w, h, r) {
    r2 = min(r, min(w, h) / 2 - 0.01);
    offset(r = r2) square([w - 2 * r2, h - 2 * r2], center = true);
}

module countersunk_hole(depth) {
    translate([0, 0, -0.05]) {
        cylinder(d = screw_d, h = depth + 0.1);
        translate([0, 0, depth - screw_cs_h + 0.05])
            cylinder(d1 = screw_d, d2 = screw_cs_d, h = screw_cs_h + 0.05);
    }
}

module slot_2d(len, wid) {
    hull() {
        translate([-len/2 + wid/2, 0]) circle(d = wid);
        translate([ len/2 - wid/2, 0]) circle(d = wid);
    }
}

// Generic right-exit slide-in wall bracket (prints FLAT on backplate Z=0)
// Device slides in from +X (right side). Left, top, and bottom are retained.
module device_bracket(dev_w, dev_h, dev_d, clr_xy, clr_z, vent_rows = 3, vent_cols = 3) {
    in_w = dev_w + 2 * clr_xy;
    in_h = dev_h + 2 * clr_xy;
    in_d = dev_d + clr_z;

    out_w = in_w + wall;              // closed on -X (left), OPEN on +X (right)
    out_h = in_h + 2 * wall;
    lip_t = 2.8;
    tot_h = back_t + in_d + lip_t;
    ear_total_h = out_h + 2 * ear_h;

    difference() {
        union() {
            // Backplate with top/bottom mounting ears
            linear_extrude(height = back_t)
                rounded_rect_2d(out_w, ear_total_h, fillet_r);

            // Left retaining wall (-X)
            translate([-out_w/2, -out_h/2, back_t])
                cube([wall, out_h, in_d + lip_t]);

            // Bottom wall (-Y)
            translate([-out_w/2, -out_h/2, back_t])
                cube([out_w, wall, in_d + lip_t]);

            // Top wall (+Y)
            translate([-out_w/2, out_h/2 - wall, back_t])
                cube([out_w, wall, in_d + lip_t]);

            // Front retaining lip - left vertical strip
            translate([-out_w/2, -out_h/2, back_t + in_d])
                cube([wall + lip_w, out_h, lip_t]);

            // Front retaining lip - bottom horizontal strip
            translate([-out_w/2, -out_h/2, back_t + in_d])
                cube([out_w, wall + lip_w, lip_t]);

            // Front retaining lip - top horizontal strip
            translate([-out_w/2, out_h/2 - wall - lip_w, back_t + in_d])
                cube([out_w, wall + lip_w, lip_t]);

            // Right-side cable-comb / zip-tie anchor tabs (top & bottom right)
            for (sy = [-1, 1]) {
                translate([out_w/2 - 1, sy * (out_h/2 - 10) - 7, 0])
                    cube([10, 14, back_t + 3]);
            }
        }

        // Mounting screw holes (2 top ear, 2 bottom ear)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (out_w/2 - 18), sy * (out_h/2 + ear_h/2), 0])
                countersunk_hole(back_t);
        }

        // Backplate ventilation slots
        margin_x = 18;
        margin_y = 14;
        usable_w = in_w - 2 * margin_x;
        usable_h = in_h - 2 * margin_y;
        slot_len = min(usable_w / vent_cols - 6, 36);
        slot_wid = min(usable_h / vent_rows - 8, 12);
        if (slot_len > slot_wid && slot_wid >= 5) {
            for (r = [0 : vent_rows - 1], c = [0 : vent_cols - 1]) {
                vx = -usable_w/2 + (c + 0.5) * usable_w / vent_cols;
                vy = -usable_h/2 + (r + 0.5) * usable_h / vent_rows;
                translate([vx, vy, -0.1])
                    linear_extrude(height = back_t + 0.2)
                        slot_2d(slot_len, slot_wid);
            }
        }

        // Zip-tie slots on right anchor tabs (keeps right-exiting cables & device locked in)
        for (sy = [-1, 1]) {
            translate([out_w/2 + 4 - zip_h/2, sy * (out_h/2 - 10) - zip_w/2, -0.1])
                cube([zip_h, zip_w, back_t + 4]);
        }

        // Zip-tie retention holes on top & bottom right corner walls
        // (thread one tie vertically across open right face to prevent road-bounce slide-out)
        for (sy = [-1, 1]) {
            translate([out_w/2 - 12, sy * (out_h/2 - wall/2), back_t + in_d/2])
                rotate([90, 0, 0])
                    cube([zip_w, zip_h, wall + 4], center = true);
        }
    }
}

// Universal zip-tie saddle for DROK 9-36V->12V converter (wires exit +X right)
module drok_saddle() {
    base_w = drok_max_w + 4;
    base_h = drok_max_h + 2 * ear_h;
    t = 4.0;
    rail_h = 8.0;

    difference() {
        union() {
            linear_extrude(height = t)
                rounded_rect_2d(base_w, base_h, fillet_r);

            // Two low retention rails along top & bottom edges of converter footprint
            for (sy = [-1, 1]) {
                translate([-base_w/2 + 4, sy * (drok_max_h/2 - 2) - 2, t])
                    cube([base_w - 8, 4, rail_h]);
            }

            // Right-side cable-comb loops (+X)
            for (sy = [-1, 1]) {
                translate([base_w/2 - 1, sy * 12 - 6, 0])
                    cube([10, 12, t + 3]);
            }
        }

        // 4 countersunk wall-mount holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (base_w/2 - 14), sy * (drok_max_h/2 + ear_h/2), 0])
                countersunk_hole(t);
        }

        // 2 wide zip-tie channels under the backplate (cross-wrap converter snugly)
        for (sx = [-1, 1]) {
            translate([sx * (drok_max_w/2 - 18) - zip_w/2, -drok_max_h/2 - 1, -0.1])
                cube([zip_w, drok_max_h + 2, 2.2]);
        }

        // Vertical zip-tie slots beside converter body
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (drok_max_w/2 - 18) - zip_w/2, sy * (drok_max_h/2 - 5) - zip_h/2, -0.1])
                cube([zip_w, zip_h, t + rail_h + 1]);
        }

        // Right-side cable tie slots
        for (sy = [-1, 1]) {
            translate([base_w/2 + 3.5, sy * 12 - zip_w/2, -0.1])
                cube([zip_h, zip_w, t + 4]);
        }
    }
}

// Standing cradle for Mint/T-Mobile 5G Minternet Gateway (prints FLAT on base Z=0)
// Back wall sits at +Y, front lip at -Y, cable exit notch on +X (right side).
module minternet_cradle(gw_w, gw_d) {
    in_w = gw_w + gw_clr;
    in_d = gw_d + gw_clr;
    base_t = 5.0;
    wt = 4.5;
    out_w = in_w + 2 * wt;
    out_d = in_d + 2 * wt;

    difference() {
        union() {
            // Base shelf
            linear_extrude(height = base_t)
                rounded_rect_2d(out_w, out_d, fillet_r);

            // Tall back wall (+Y, mounts to RV wall)
            translate([-out_w/2, out_d/2 - wt, base_t])
                cube([out_w, wt, gw_back_h]);

            // Low front lip (-Y, keeps gateway from sliding forward)
            translate([-out_w/2, -out_d/2, base_t])
                cube([out_w, wt, gw_front_h]);

            // Left side wall (-X)
            translate([-out_w/2, -out_d/2, base_t])
                cube([wt, out_d, gw_side_h]);

            // Right side wall (+X) - open notch at back for right-side power/ETH exit
            translate([out_w/2 - wt, -out_d/2, base_t])
                cube([wt, out_d - 28, gw_side_h]);

            // Corner gussets on left/right back for rigidity
            for (sx = [-1, 1]) {
                translate([sx * (out_w/2 - wt/2), out_d/2 - wt, base_t])
                    rotate([0, 0, sx < 0 ? 0 : 0])
                        hull() {
                            translate([-wt/2, 0, 0]) cube([wt, wt, gw_back_h]);
                            translate([-wt/2, -18, 0]) cube([wt, wt, 8]);
                        }
            }
        }

        // Base ventilation slots (critical for 5G gateway heat)
        n_slots = max(3, floor(in_w / 28));
        for (i = [0 : n_slots - 1]) {
            vx = -(in_w - 30)/2 + i * (in_w - 30) / max(1, n_slots - 1);
            translate([vx, 0, -0.1])
                linear_extrude(height = base_t + 0.2)
                    rotate(90) slot_2d(in_d - 24, 12);
        }

        // Back-wall countersunk mounting holes (3 across top, 2 across lower half)
        for (sx = [-1, 0, 1]) {
            translate([sx * (out_w/2 - 22), out_d/2 - wt, base_t + gw_back_h - 14])
                rotate([-90, 0, 0])
                    countersunk_hole(wt);
        }
        for (sx = [-1, 1]) {
            translate([sx * (out_w/2 - 36), out_d/2 - wt, base_t + 22])
                rotate([-90, 0, 0])
                    countersunk_hole(wt);
        }

        // Strap slots along upper back wall (run velcro/zip-tie around gateway body)
        for (sx = [-1, 1]) {
            translate([sx * (out_w/2 - 10) - 3.5, out_d/2 - wt - 0.1, base_t + gw_back_h - 38])
                cube([7.0, wt + 0.2, 22.0]);
        }

        // Front-lip notch for clean airflow / easy grip
        translate([-min(40, in_w * 0.25), -out_d/2 - 0.1, base_t + 12])
            cube([min(80, in_w * 0.5), wt + 0.2, gw_front_h]);
    }
}

// Dual-bay wall tray for RVLock V4 Spare-Fob Bridge
// Left bay: RVLock V4 key fob | Right bay: Shelly Plus Uni (9-28V DC)
// Wires exit RIGHT (+X) toward Anderson Powerpole 12V feed & optional reed switch.
module rvlock_bridge() {
    divider = 3.0;
    in_w = fob_bay_w + divider + uni_bay_w;
    in_h = max(fob_bay_h, uni_bay_h);
    base_w = in_w + 2 * wall;
    base_h = in_h + 2 * wall + 2 * ear_h;
    t = 4.0;

    difference() {
        union() {
            // Backplate with top/bottom mounting ears
            linear_extrude(height = t)
                rounded_rect_2d(base_w, base_h, fillet_r);

            // Outer top, bottom, and left walls (-X closed)
            translate([-base_w/2, -in_h/2 - wall, t])
                cube([wall, in_h + 2 * wall, rvlock_rail_h]);
            translate([-base_w/2, -in_h/2 - wall, t])
                cube([base_w, wall, rvlock_rail_h]);
            translate([-base_w/2, in_h/2, t])
                cube([base_w, wall, rvlock_rail_h]);

            // Center divider rib with notch for Lock/Unlock solder leads
            translate([-base_w/2 + wall + fob_bay_w, -in_h/2, t])
                cube([divider, in_h, rvlock_rail_h]);

            // Right-side cable-comb / zip-tie anchor tabs (+X)
            for (sy = [-1, 1]) {
                translate([base_w/2 - 1, sy * 12 - 6, 0])
                    cube([10, 12, t + 3]);
            }
        }

        // 4 countersunk wall-mount holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (base_w/2 - 16), sy * (in_h/2 + wall + ear_h/2), 0])
                countersunk_hole(t);
        }

        // Wire pass-through notch in center divider (fob -> Shelly Plus Uni OUT1/OUT2)
        translate([-base_w/2 + wall + fob_bay_w - 0.1, -9, t + 1])
            cube([divider + 0.2, 18, rvlock_rail_h + 1]);

        // Zip-tie strap channels across both bays (locks fob & Shelly Plus Uni flat)
        for (bx = [-base_w/2 + wall + fob_bay_w/2, -base_w/2 + wall + fob_bay_w + divider + uni_bay_w/2]) {
            translate([bx - zip_w/2, -in_h/2 - 1, -0.1])
                cube([zip_w, in_h + 2, 2.0]);
            for (sy = [-1, 1]) {
                translate([bx - zip_w/2, sy * (in_h/2 + wall/2) - zip_h/2, -0.1])
                    cube([zip_w, zip_h, t + rvlock_rail_h + 1]);
            }
        }

        // Right-side cable tie slots (Anderson Powerpole 12V + optional reed switch)
        for (sy = [-1, 1]) {
            translate([base_w/2 + 3.5, sy * 12 - zip_w/2, -0.1])
                cube([zip_h, zip_w, t + 4]);
        }
    }
}

// Press-fit dust cover for RVLock V4 Bridge Tray (protects bare Shelly Plus Uni PCB)
// Prints FLAT on top face Z=0; open RIGHT (+X) notch clears Anderson/reed wires.
module rvlock_bridge_lid() {
    divider = 3.0;
    in_w = fob_bay_w + divider + uni_bay_w;
    in_h = max(fob_bay_h, uni_bay_h);
    outer_w = in_w + 2 * wall;
    outer_h = in_h + 2 * wall;
    clr = 0.30;               // FDM slip/press-fit clearance (0.4 mm nozzle)
    lid_t = 2.4;
    skirt_w = 2.2;
    skirt_h = 6.5;

    difference() {
        union() {
            // Flat top plate
            translate([-outer_w/2, -outer_h/2, 0])
                cube([outer_w, outer_h, lid_t]);

            // Inner friction-fit skirt along top, bottom, and left walls (-X)
            translate([-in_w/2 + clr, -in_h/2 + clr, lid_t])
                cube([skirt_w, in_h - 2 * clr, skirt_h]);
            translate([-in_w/2 + clr, -in_h/2 + clr, lid_t])
                cube([in_w - clr - 4, skirt_w, skirt_h]);
            translate([-in_w/2 + clr, in_h/2 - clr - skirt_w, lid_t])
                cube([in_w - clr - 4, skirt_w, skirt_h]);
        }

        // Light ventilation / heat-escape slots over the Shelly Plus Uni bay
        for (i = [-1, 0, 1]) {
            translate([outer_w/2 - wall - uni_bay_w/2, i * 10, -0.1])
                linear_extrude(height = lid_t + 0.2)
                    slot_2d(26, 4.2);
        }

        // Right-side (+X) shallow notch for wire exit clearance
        translate([outer_w/2 - 6, -18, lid_t - 0.1])
            cube([7, 36, skirt_h + 1]);
    }
}

// --- Dispatch ---
if (part == "ha_green") {
    device_bracket(ha_w, ha_h, ha_d, ha_clr_xy, ha_clr_z, vent_rows = 3, vent_cols = 3);
} else if (part == "utr_lr") {
    device_bracket(utr_w, utr_h, utr_d, utr_clr_xy, utr_clr_z, vent_rows = 2, vent_cols = 3);
} else if (part == "drok") {
    drok_saddle();
} else if (part == "rvlock_bridge") {
    rvlock_bridge();
} else if (part == "rvlock_bridge_lid") {
    rvlock_bridge_lid();
} else if (part == "minternet_g4ar") {
    minternet_cradle(g4ar_w, g4ar_d);
} else if (part == "minternet_g4se") {
    minternet_cradle(g4se_w, g4se_d);
} else {
    // Wall layout preview (all wires exit RIGHT +X toward 12V sockets)
    translate([-130, 95, 0]) device_bracket(ha_w, ha_h, ha_d, ha_clr_xy, ha_clr_z, 3, 3);
    translate([-130, -45, 0]) device_bracket(utr_w, utr_h, utr_d, utr_clr_xy, utr_clr_z, 2, 3);
    translate([-130, -155, 0]) drok_saddle();
    translate([80, 60, 0]) minternet_cradle(g4ar_w, g4ar_d);
    translate([80, -70, 0]) rvlock_bridge();
    translate([80, -155, 0]) rvlock_bridge_lid();
}
