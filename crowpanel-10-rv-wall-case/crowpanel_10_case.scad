// Split-Half 2-Piece RV Wall Case for Elecrow CrowPanel Advance 10.1" (ESP32-P4, B0HFRYQG26)
//
// Why split left/right?
//   Full case is ~270 x 169 mm, which exceeds the Bambu Lab P2S 256 x 256 mm bed even at 45 deg.
//   Splitting at X=0 gives four flat-printing halves (~135 x 169 mm) that interlock cleanly
//   with alignment tabs and lock rigid once glued & clamped with 4x M3 screws around the display.
//
// IMPORTANT: Verify your exact panel outline with calipers before printing!
//   Default: 248.0 x 147.0 mm (active area ~222.72 x 125.28 mm).
//   If your IDEAQUX/CrowPanel revision measures ~257 x 163 mm, update glass_w/glass_h/outer_w/outer_h below.
//
// Recommended material: PETG or ASA/ABS (do NOT use PLA in a parked RV).
// Recommended print: 0.4 mm nozzle, 0.20 mm layers, 3 walls, 20% gyroid, NO supports.
// Hardware: 4x M3 x 16-20 mm screws (clamp rear shell to bezel), CA glue/epoxy for center seam, #8/M4 wall screws.

/* [Render Selection] */
part = "assembly"; // [assembly, front_bezel_left, front_bezel_right, rear_shell_left, rear_shell_right]

/* [Display Dimensions (mm) - Measure Before Printing!] */
glass_w = 248.0;
glass_h = 147.0;
active_w = 222.72;
active_h = 125.28;
board_d = 16.0;         // allows room for P4 board + modular wireless slot

/* [Case Geometry & Tolerances (mm)] */
clr = 0.40;             // glass pocket clearance per side (0.4 mm nozzle)
win_clr = 1.5;          // margin around active display area
bezel_t = 2.8;          // front face thickness
outer_w = 270.0;        // 135 mm per half
outer_h = 169.0;
corner_r = 6.0;
lip_h = 6.5;            // front bezel skirt height rising toward rear
rear_d = 26.0;          // rear shell exterior depth
wall_t = 3.4;
boss_d = 9.0;
m3_tap_d = 2.85;
m3_clr_d = 3.4;
m3_head_d = 6.2;
mount_screw_d = 4.6;    // #8 / M4 wall screw clearance
mount_cs_d = 9.0;
mount_cs_h = 2.6;
tab_clr = 0.25;         // FDM slip clearance on centerline alignment tabs
$fn = 36;

boss_x = outer_w/2 - 5.5;   // 129.5 (> 124.4 glass edge)
boss_y = outer_h/2 - 5.5;   //  79.0 (>  73.9 glass edge)

module rrect(w, h, r) {
    r2 = min(r, min(w, h) / 2 - 0.01);
    offset(r = r2) square([w - 2 * r2, h - 2 * r2], center = true);
}

module slot_2d(len, wid) {
    hull() {
        translate([-len/2 + wid/2, 0]) circle(d = wid);
        translate([ len/2 - wid/2, 0]) circle(d = wid);
    }
}

// Dovetail tab profile in XY (base on X=0, projects into +X)
module dovetail_2d(depth = 6.0, neck = 6.0, head = 9.0, grow = 0.0) {
    polygon([
        [-0.05, -(neck/2 + grow)],
        [depth + grow, -(head/2 + grow)],
        [depth + grow,  (head/2 + grow)],
        [-0.05,  (neck/2 + grow)]
    ]);
}

// Full Front Bezel (unsplit)
module front_bezel_full() {
    poc_w = glass_w + 2 * clr;
    poc_h = glass_h + 2 * clr;
    win_w = active_w + 2 * win_clr;
    win_h = active_h + 2 * win_clr;

    difference() {
        union() {
            linear_extrude(height = bezel_t)
                rrect(outer_w, outer_h, corner_r);

            translate([0, 0, bezel_t])
                linear_extrude(height = lip_h)
                    difference() {
                        rrect(outer_w, outer_h, corner_r);
                        square([poc_w, poc_h], center = true);
                    }

            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * boss_x, sy * boss_y, bezel_t])
                    cylinder(d = boss_d, h = lip_h);
            }
        }

        // Display window cutout
        translate([0, 0, -0.1])
            linear_extrude(height = bezel_t + 0.2)
                rrect(win_w, win_h, 2.0);

        // Self-tap M3 holes (stop 1.2 mm shy of outer face)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * boss_x, sy * boss_y, 1.2])
                cylinder(d = m3_tap_d, h = lip_h + bezel_t);
        }

        // Cable relief notches on right interior rim (+X) & bottom (-Y)
        translate([poc_w/2 - 1, -24, bezel_t + 2.0])
            cube([6, 48, lip_h]);
        translate([-36, -poc_h/2 - 5, bezel_t + 2.0])
            cube([72, 6, lip_h]);
    }
}

// Full Rear Shell (unsplit)
module rear_shell_full() {
    poc_w = glass_w + 2 * clr;
    poc_h = glass_h + 2 * clr;
    in_w = outer_w - 2 * wall_t;
    in_h = outer_h - 2 * wall_t;

    difference() {
        linear_extrude(height = rear_d)
            rrect(outer_w, outer_h, corner_r);

        translate([0, 0, wall_t])
            linear_extrude(height = rear_d)
                rrect(in_w, in_h, max(2, corner_r - wall_t));

        // 4x corner M3 through-holes + outer recessed screw-head pockets
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * boss_x, sy * boss_y, -0.1]) {
                cylinder(d = m3_clr_d, h = wall_t + 0.2);
                cylinder(d = m3_head_d, h = 2.0);
            }
        }

        // 4x wall mounting holes (#8 / M4 countersunk inside)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 92, sy * 50, -0.1]) {
                cylinder(d = mount_screw_d, h = wall_t + 0.2);
                translate([0, 0, wall_t - mount_cs_h + 0.1])
                    cylinder(d1 = mount_screw_d, d2 = mount_cs_d, h = mount_cs_h + 0.1);
            }
        }

        // Ventilation slots (avoid X=0 seam so dovetail stays solid)
        for (r = [-1, 0, 1], c = [-3, -2, -1, 1, 2, 3]) {
            translate([c * 24, r * 24, -0.1])
                linear_extrude(height = wall_t + 0.2)
                    rotate(90) slot_2d(16, 5.2);
        }

        // Concealed rear wall cable pass-through (offset left of seam)
        translate([-46, -54, -0.1])
            linear_extrude(height = wall_t + 0.2)
                slot_2d(48, 12);

        // Right-side (+X) & bottom (-Y) USB-C / port access slots
        translate([outer_w/2 - wall_t - 0.5, -28, wall_t + 4])
            cube([wall_t + 2, 56, 14]);
        translate([-46, -outer_h/2 - 0.5, wall_t + 4])
            cube([92, wall_t + 2, 14]);
    }

    // Internal M3 clamping pillars
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * boss_x, sy * boss_y, wall_t])
            difference() {
                cylinder(d = boss_d, h = rear_d - wall_t);
                translate([0, 0, -0.1]) cylinder(d = m3_clr_d, h = rear_d);
            }
    }

    // 4x corner support pads holding display gently against bezel
    rib_h = max(4.0, rear_d - wall_t - board_d + lip_h - 1.5);
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * (poc_w/2 - 16) - 5, sy * (poc_h/2 - 12) - 5, wall_t])
            cube([10, 10, min(rib_h, rear_d - wall_t - 2)]);
    }
}

// --- Split Halves with Centerline Dovetails ---
bezel_tab_ys = [outer_h/2 - 11.0, -(outer_h/2 - 11.0)];
rear_tab_ys  = [50.0, 0.0, -50.0];

module front_bezel_left() {
    union() {
        intersection() {
            front_bezel_full();
            translate([-outer_w, -outer_h, -1]) cube([outer_w, 2 * outer_h, 40]);
        }
        for (ty = bezel_tab_ys) {
            translate([0, ty, 0])
                linear_extrude(height = bezel_t)
                    dovetail_2d(depth = 5.5, neck = 6.0, head = 9.0, grow = 0);
        }
    }
}

module front_bezel_right() {
    difference() {
        intersection() {
            front_bezel_full();
            translate([0, -outer_h, -1]) cube([outer_w, 2 * outer_h, 40]);
        }
        for (ty = bezel_tab_ys) {
            translate([0, ty, -0.1])
                linear_extrude(height = bezel_t + 0.2)
                    dovetail_2d(depth = 5.5, neck = 6.0, head = 9.0, grow = tab_clr);
        }
    }
}

module rear_shell_left() {
    union() {
        intersection() {
            rear_shell_full();
            translate([-outer_w, -outer_h, -1]) cube([outer_w, 2 * outer_h, 40]);
        }
        for (ty = rear_tab_ys) {
            translate([0, ty, 0])
                linear_extrude(height = wall_t)
                    dovetail_2d(depth = 6.5, neck = 7.0, head = 10.5, grow = 0);
        }
    }
}

module rear_shell_right() {
    difference() {
        intersection() {
            rear_shell_full();
            translate([0, -outer_h, -1]) cube([outer_w, 2 * outer_h, 40]);
        }
        for (ty = rear_tab_ys) {
            translate([0, ty, -0.1])
                linear_extrude(height = wall_t + 0.2)
                    dovetail_2d(depth = 6.5, neck = 7.0, head = 10.5, grow = tab_clr);
        }
    }
}

// --- Dispatch ---
if (part == "front_bezel_left") {
    front_bezel_left();
} else if (part == "front_bezel_right") {
    front_bezel_right();
} else if (part == "rear_shell_left") {
    rear_shell_left();
} else if (part == "rear_shell_right") {
    rear_shell_right();
} else {
    // Exploded assembly preview showing dovetail joints clearly
    translate([-8, 98, 0]) front_bezel_left();
    translate([ 8, 98, 0]) front_bezel_right();
    translate([-8, -98, 0]) rear_shell_left();
    translate([ 8, -98, 0]) rear_shell_right();
}
