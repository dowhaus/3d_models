// 2-Piece RV Dash / Wall Case for Waveshare ESP32-S3-Touch-LCD-7 (B0D2NMCY7K)
// Official Waveshare outline: 192.96 x 110.76 x ~13.5 mm (active area ~154.08 x 85.92 mm)
// Recommended material: PETG or ASA/ABS (do NOT use PLA in a parked RV).
// Recommended print: 0.4 mm nozzle, 0.20 mm layers, 3 walls, 20% gyroid, NO supports.
// Assembly hardware: 4x M3 x 16-20 mm socket/button head screws (clamp rear shell to bezel).

/* [Render Selection] */
part = "assembly"; // [assembly, front_bezel, rear_shell]

/* [Verified Display Dimensions (mm)] */
glass_w = 192.96;
glass_h = 110.76;
active_w = 154.08;
active_h = 85.92;
board_d = 13.5;

/* [Case Geometry & Tolerances (mm)] */
clr = 0.32;             // glass pocket clearance per side (0.4 mm nozzle)
win_clr = 1.5;          // margin around active display area
bezel_t = 2.6;          // front face thickness
outer_w = 216.0;
outer_h = 134.0;
corner_r = 6.0;
lip_h = 6.0;            // front bezel skirt height rising toward rear
rear_d = 24.0;          // rear shell exterior depth (plenty of room for right-angle USB-C)
wall_t = 3.2;
boss_d = 9.0;           // M3 screw boss OD
m3_tap_d = 2.85;        // self-tap hole in bezel boss for M3 screw
m3_clr_d = 3.4;         // clearance hole in rear shell
m3_head_d = 6.2;        // countersink/recess for M3 screw head
mount_screw_d = 4.6;    // #8 / M4 wall/dash screw clearance
mount_cs_d = 9.0;
mount_cs_h = 2.6;
$fn = 36;

// M3 corner boss coordinates (safely outside the 193.6 x 111.4 glass pocket!)
boss_x = outer_w/2 - 5.8;   // 102.2 (> 96.8 glass edge)
boss_y = outer_h/2 - 5.8;   //  61.2 (> 55.7 glass edge)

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

// Front Bezel — prints FACE-DOWN (Z=0 sits on Textured PEI for clean matte finish)
module front_bezel() {
    poc_w = glass_w + 2 * clr;
    poc_h = glass_h + 2 * clr;
    win_w = active_w + 2 * win_clr;
    win_h = active_h + 2 * win_clr;

    difference() {
        union() {
            // Outer face plate
            linear_extrude(height = bezel_t)
                rrect(outer_w, outer_h, corner_r);

            // Outer rim rising around the glass pocket
            translate([0, 0, bezel_t])
                linear_extrude(height = lip_h)
                    difference() {
                        rrect(outer_w, outer_h, corner_r);
                        square([poc_w, poc_h], center = true);
                    }

            // 4 corner M3 boss reinforcement columns (blended into outer rim)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * boss_x, sy * boss_y, bezel_t])
                    cylinder(d = boss_d, h = lip_h);
            }
        }

        // Active display cutout (chamfered slightly on interior edge)
        translate([0, 0, -0.1])
            linear_extrude(height = bezel_t + 0.2)
                rrect(win_w, win_h, 2.0);

        // Self-tapping M3 pilot holes (stop 1.2 mm before front face so zero marks outside!)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * boss_x, sy * boss_y, 1.2])
                cylinder(d = m3_tap_d, h = lip_h + bezel_t);
        }

        // Shallow cable relief notch on right interior rim (+X) & bottom (-Y)
        translate([poc_w/2 - 1, -22, bezel_t + 2.0])
            cube([6, 44, lip_h]);
        translate([-30, -poc_h/2 - 5, bezel_t + 2.0])
            cube([60, 6, lip_h]);
    }
}

// Rear Shell — prints BACK-DOWN (Z=0 sits on build plate, NO supports)
module rear_shell() {
    poc_w = glass_w + 2 * clr;
    poc_h = glass_h + 2 * clr;
    in_w = outer_w - 2 * wall_t;
    in_h = outer_h - 2 * wall_t;

    difference() {
        union() {
            // Solid outer tub
            linear_extrude(height = rear_d)
                rrect(outer_w, outer_h, corner_r);
        }

        // Hollow interior cavity (leaves flat outer back wall of wall_t thickness)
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

        // 4x back-wall dash/wall mounting holes (#8 / M4 countersunk inside)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 72, sy * 38, -0.1]) {
                cylinder(d = mount_screw_d, h = wall_t + 0.2);
                translate([0, 0, wall_t - mount_cs_h + 0.1])
                    cylinder(d1 = mount_screw_d, d2 = mount_cs_d, h = mount_cs_h + 0.1);
            }
        }

        // Ventilation slots across the back wall (heat escape for ESP32-S3 + backlight)
        for (r = [-1, 0, 1], c = [-2, -1, 0, 1, 2]) {
            translate([c * 24, r * 20, -0.1])
                linear_extrude(height = wall_t + 0.2)
                    rotate(90) slot_2d(14, 5.2);
        }

        // Generous rear cable pass-through slot (for concealed dash/wall power exit)
        translate([-24, -44, -0.1])
            linear_extrude(height = wall_t + 0.2)
                slot_2d(48, 12);

        // Wide right-side (+X) & bottom (-Y) USB-C cable access slots
        // (sized generously so both native USB-C and UART ports clear cleanly)
        translate([outer_w/2 - wall_t - 0.5, -26, wall_t + 4])
            cube([wall_t + 2, 52, 13]);
        translate([-40, -outer_h/2 - 0.5, wall_t + 4])
            cube([80, wall_t + 2, 13]);
    }

    // Internal M3 clamping pillars inside corners so screws tighten solidly to bezel
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * boss_x, sy * boss_y, wall_t])
            difference() {
                cylinder(d = boss_d, h = rear_d - wall_t);
                translate([0, 0, -0.1]) cylinder(d = m3_clr_d, h = rear_d);
            }
    }

    // 4x internal corner standoffs/ribs keeping the display pressed gently forward
    rib_h = max(4.0, rear_d - wall_t - board_d + lip_h - 1.0);
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * (poc_w/2 - 14) - 5, sy * (poc_h/2 - 10) - 5, wall_t])
            cube([10, 10, min(rib_h, rear_d - wall_t - 2)]);
    }
}

// --- Dispatch ---
if (part == "front_bezel") {
    front_bezel();
} else if (part == "rear_shell") {
    rear_shell();
} else {
    // Side-by-side preview
    translate([0, 82, 0]) front_bezel();
    translate([0, -82, 0]) rear_shell();
}
