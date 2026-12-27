// Parametric mechanical parts for the Curvy Ogee Straw Dispenser
// Calibrated for Bambu Lab P2S (0.4 mm nozzle, 0.20 mm layer height).
// Total assembled height: 225.5 mm (8.88"), fitting inside a 9.00" (228.6 mm) drawer
// with 3.1 mm (0.12") clearance.
//
// Sized for 7.75" (196.85 mm) straws.

$fn = 96;

// --- Select output part via -D 'part="..."' ---
// Options: "assembly", "lifted", "cutaway", "lift_tray", "lid", "knob", "post"
part = "assembly";

// --- Shared cup reference dimensions (must match src/generate_cup.py) ---
cup_od = 114.0;
cup_id = 104.0;
cup_height = 210.0;
cup_floor = 3.0;
straw_len = 196.85; // 7.75 in

// --- FDM clearances (0.4 mm nozzle) ---
fit_clear = 0.25;         // Per-side clearance for sliding shaft / lid hole
tray_radial_clear = 0.60; // Smooth vertical travel inside cup
skirt_radial_clear = 0.40;// Self-centering dust-seal skirt inside cup

// --- Central post cross-section (printed flat in XY for tensile strength) ---
shaft_w = 11.6;
shaft_t = 8.0;
shaft_chamf = 0.5;

// Bottom T-flange (captured under lift tray; pocket is 3.0 mm deep)
flange_w = 24.0;
flange_h = 2.8;

// Top split cantilever snap-barb (clicks into knob)
barb_step = 1.2;          // Outward catch step per side (14.0 mm total barb width)
barb_w = shaft_w + 2 * barb_step;
barb_slot_len = 20.0;     // Long slot keeps PLA flex strain ~1.1%
barb_arm_h = 2.5;
barb_slot_w = shaft_w - 2 * barb_arm_h;
barb_catch_above_lid = 4.0;
barb_nose_len = 4.4;
barb_shoulder_h = 1.5;

// --- Lift tray ---
tray_od = cup_id - 2 * tray_radial_clear; // 102.8 mm
tray_thick = 5.0;         // 3.0 mm pocket + 2.0 mm solid top above T-flange
pocket_depth = 3.0;
pocket_w = flange_w + 0.6;
pocket_t = shaft_t + 0.6;

// --- Lid ---
lid_od = cup_od + 0.8;    // 114.8 mm (0.4 mm overhang per side blocks dust)
lid_thick = 3.5;
skirt_od = cup_id - 2 * skirt_radial_clear; // 103.2 mm
skirt_wall = 3.2;
skirt_h = 2.5;
hole_w = shaft_w + 2 * fit_clear; // 12.1 mm
hole_t = shaft_t + 2 * fit_clear; // 8.5 mm

// --- Knob ---
knob_top_d = 30.0;
knob_neck_d = 20.0;
knob_h = 12.0;
knob_top_wall = 1.8;
knob_chamber_w = barb_w + 1.0; // 15.0 mm (clearance for barb arms to spring open)

// Derived vertical stack-up (assembled closed)
tray_top_z = cup_floor + tray_thick;                 // 8.0 mm
lid_top_z = cup_height + lid_thick;                  // 211.5 mm
knob_top_z = lid_top_z + knob_h;                     // 223.5 mm (8.80")
post_bottom_z = cup_floor + 0.2;                     // 3.2 mm (flush/0.2 recessed in tray)
barb_catch_z = lid_top_z + barb_catch_above_lid;     // 215.5 mm
post_top_z = barb_catch_z + barb_shoulder_h + barb_nose_len; // 221.4 mm
post_len = post_top_z - post_bottom_z;               // 218.2 mm

// --- 2D helpers ---
module chamfered_rect(w, h, c) {
    polygon([
        [-w/2 + c, -h/2], [ w/2 - c, -h/2],
        [ w/2, -h/2 + c], [ w/2,  h/2 - c],
        [ w/2 - c,  h/2], [-w/2 + c,  h/2],
        [-w/2,  h/2 - c], [-w/2, -h/2 + c]
    ]);
}

// --- Part 1: Lift Tray (printed upside-down: flat straw top on bed) ---
module lift_tray() {
    difference() {
        union() {
            // Flat base with top chamfer (on bed when printed upside-down)
            cylinder(d1 = tray_od - 1.6, d2 = tray_od, h = 0.8);
            translate([0, 0, 0.8])
                cylinder(d = tray_od, h = tray_thick - 0.8);
        }
        // Central shaft through-hole
        translate([0, 0, -0.1])
            linear_extrude(height = tray_thick + 0.2)
                chamfered_rect(hole_w, hole_t, 0.4);
        // Recessed T-flange pocket facing UP when printed upside-down
        translate([0, 0, tray_thick - pocket_depth])
            linear_extrude(height = pocket_depth + 0.1)
                chamfered_rect(pocket_w, pocket_t, 0.5);
    }
}

// --- Part 2: Lid (printed upside-down: flat top face on bed) ---
module lid() {
    difference() {
        union() {
            // Main plate with outer chamfer on bed face (top of lid when assembled)
            cylinder(d1 = lid_od - 1.2, d2 = lid_od, h = 0.6);
            translate([0, 0, 0.6])
                cylinder(d = lid_od, h = lid_thick - 0.6);
            // Dust-seal skirt facing UP when printed upside-down (outer + inner bevels)
            translate([0, 0, lid_thick]) {
                difference() {
                    union() {
                        cylinder(d = skirt_od, h = skirt_h - 1.0);
                        translate([0, 0, skirt_h - 1.0])
                            cylinder(d1 = skirt_od, d2 = skirt_od - 2.0, h = 1.0);
                    }
                    translate([0, 0, -0.1])
                        cylinder(d = skirt_od - 2 * skirt_wall, h = skirt_h - 0.9);
                    translate([0, 0, skirt_h - 1.0])
                        cylinder(d1 = skirt_od - 2 * skirt_wall, d2 = skirt_od - 2 * skirt_wall + 1.6, h = 1.1);
                }
            }
            // Central guide boss inside skirt
            translate([0, 0, lid_thick])
                linear_extrude(height = skirt_h)
                    hull() {
                        circle(d = shaft_t + 7.0);
                        translate([-(shaft_w/2 + 0.5), 0]) circle(d = shaft_t + 6.0);
                        translate([ (shaft_w/2 + 0.5), 0]) circle(d = shaft_t + 6.0);
                    }
        }
        // Central shaft through-hole
        translate([0, 0, -0.1])
            linear_extrude(height = lid_thick + skirt_h + 0.2)
                chamfered_rect(hole_w, hole_t, 0.4);
        // Lead-in chamfer at top opening of lid hole for easy assembly
        translate([0, 0, -0.05])
            linear_extrude(height = 0.85, scale = 0.92)
                chamfered_rect(hole_w + 1.0, hole_t + 1.0, 0.4);
    }
}

// --- Part 3: Knob (printed upside-down: wide flat top on bed) ---
module knob() {
    difference() {
        union() {
            // Subtle bottom edge chamfer on bed (top of knob when assembled)
            cylinder(d1 = knob_top_d - 1.4, d2 = knob_top_d, h = 0.7);
            // Smooth flared neck (22.6 deg overhang = 100% support-free)
            translate([0, 0, 0.7])
                cylinder(d1 = knob_top_d, d2 = knob_neck_d, h = knob_h - 0.7);
        }
        // Internal upper barb catch chamber (closes off at knob_top_wall from bed)
        chamber_h = knob_h - knob_top_wall - barb_catch_above_lid;
        translate([0, 0, knob_top_wall])
            linear_extrude(height = chamber_h + 0.1)
                chamfered_rect(knob_chamber_w, hole_t, 0.4);
        // Lower narrow throat (catch shelf sits at z = knob_h - barb_catch_above_lid)
        translate([0, 0, knob_top_wall + chamber_h - 0.05])
            linear_extrude(height = barb_catch_above_lid + 0.2)
                chamfered_rect(hole_w, hole_t, 0.4);
        // Entrance lead-in chamfer for barb nose
        translate([0, 0, knob_h - 0.8])
            linear_extrude(height = 0.9, scale = 1.08)
                chamfered_rect(hole_w, hole_t, 0.4);
    }
}

// --- Part 4: Central Post (printed flat on bed: X = length, Y = width, Z = thickness) ---
module post() {
    // Profile in XY plane, extruded to shaft_t along Z (flat on bed!)
    difference() {
        union() {
            // Bottom T-flange
            translate([0, -flange_w/2, 0])
                cube([flange_h, flange_w, shaft_t]);
            // Main shaft (starts cleanly at flange_h so flange sits flat inside 3.0 mm tray pocket)
            translate([flange_h, -shaft_w/2, 0])
                cube([post_len - flange_h - barb_shoulder_h - barb_nose_len, shaft_w, shaft_t]);
            // Split barb catch heads & tapered lead-in nose
            barb_x0 = post_len - barb_shoulder_h - barb_nose_len;
            linear_extrude(height = shaft_t)
                polygon([
                    [barb_x0, -barb_w/2],
                    [barb_x0 + barb_shoulder_h, -barb_w/2],
                    [post_len, -(shaft_w/2 - 1.2)],
                    [post_len,  (shaft_w/2 - 1.2)],
                    [barb_x0 + barb_shoulder_h,  barb_w/2],
                    [barb_x0,  barb_w/2]
                ]);
        }
        // Central flex slot creating two springy cantilever barb arms
        slot_x0 = post_len - barb_slot_len;
        translate([slot_x0, -barb_slot_w/2, -0.1])
            cube([barb_slot_len + 0.2, barb_slot_w, shaft_t + 0.2]);
        // Rounded stress-relief bottom of slot
        translate([slot_x0, 0, -0.1])
            cylinder(d = barb_slot_w, h = shaft_t + 0.2, $fn = 48);
        // Longitudinal chamfer along top outer edges? Keep bottom flat on PEI for adhesion.
    }
}

// --- Visualization helpers (assembly/cutaway only) ---
module post_assembled() {
    translate([0, shaft_t/2, post_bottom_z])
        rotate([0, 0, 90])
            rotate([0, -90, 0])
                post();
}

module lift_tray_assembled() {
    translate([0, 0, cup_floor + tray_thick])
        rotate([180, 0, 0])
            lift_tray();
}

module lid_assembled() {
    translate([0, 0, cup_height + lid_thick])
        rotate([180, 0, 0])
            lid();
}

module knob_assembled() {
    translate([0, 0, knob_top_z])
        rotate([180, 0, 0])
            knob();
}

module straw_bundle() {
    // Representative ring of 7.75" straws inside cup
    color([0.96, 0.96, 0.98, 0.65])
        for (ring = [14, 23, 32, 41, 48]) {
            count = floor(2 * PI * ring / 7.5);
            for (i = [0 : count - 1]) {
                a = 360 * i / count;
                translate([ring * cos(a), ring * sin(a), tray_top_z])
                    cylinder(d = 5.8, h = straw_len, $fn = 16);
            }
        }
}

module assembly(lift_z = 0, show_straws = false) {
    color([0.30, 0.49, 0.54])
        import("stl/cup.stl", convexity = 10);
    translate([0, 0, lift_z]) {
        color([0.92, 0.88, 0.82]) lift_tray_assembled();
        color([0.85, 0.80, 0.74]) post_assembled();
        color([0.92, 0.88, 0.82]) lid_assembled();
        color([0.30, 0.49, 0.54]) knob_assembled();
        if (show_straws) straw_bundle();
    }
}

// --- Dispatch ---
if (part == "lift_tray") {
    lift_tray();
} else if (part == "lid") {
    lid();
} else if (part == "knob") {
    knob();
} else if (part == "post") {
    post();
} else if (part == "lifted") {
    assembly(lift_z = 75, show_straws = true);
} else if (part == "cutaway") {
    difference() {
        assembly(lift_z = 0, show_straws = false);
        translate([-100, -100, -5]) cube([200, 100, 240]);
    }
} else {
    assembly(lift_z = 0, show_straws = false);
}
