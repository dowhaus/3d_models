// Alto Saxophone Fidget Clicker (Cherry MX Switches)
// Parametric OpenSCAD design:
//   - 2-piece body (left_half + right_half) split along X = 0 for support-free FDM printing
//   - 6 front pearl keycaps (B, A, G, F, E, D) + 1 back thumb octave keycap
//   - Alignment pin holes (3mm) for effortless gluing

// Options: "preview_assembled", "left_half", "right_half",
//          "pearl_keycap", "pearl_keycaps_6", "octave_keycap", "alignment_pins"
part = "preview_assembled";

$fn = 48;

// ---------- Switch & Tolerance Parameters (mm) ----------
mx_cutout       = 14.05;  // 14.0mm nominal + 0.05mm FDM clearance
mx_plate_thick  = 1.55;   // Standard MX snap-in plate thickness
mx_cavity_w     = 14.8;   // Internal cavity width behind plate
mx_cavity_d     = 9.5;    // Depth behind plate for switch housing & pins

// MX stem socket (matched to MakerWorld 2513119 / 1x3 clicker: Ø5.66mm round stem
// with flared base gusset and tapered 1.40->1.24mm cross slot for easy entry + firm grip)
stem_outer_d    = 5.66;   // Round stem clears switch collars cleanly
stem_gusset_d   = 7.6;    // Flared base gusset where stem meets cap ceiling
stem_h          = 5.6;    // 4.6mm engagement + 1.0mm clearance
cross_len_entry = 4.28;   // Easy entry at stem tip
cross_len_deep  = 4.10;   // Firm grip deeper in
cross_w_entry   = 1.40;   // Easy entry at stem tip
cross_w_deep    = 1.24;   // Firm interference grip deeper in

// Keycap square base (fills 16.2x16.2mm recessed well cleanly with 0.6mm clearance per side)
cap_base_w      = 15.0;
cap_base_r      = 1.5;
cap_inner_w     = 12.3;
cap_inner_r     = 0.8;
cap_top_t       = 2.4;    // 2.4mm solid top (2.0mm min after 0.4mm dish -> rigid, never thin)
cap_total_h     = 7.7;    // 2.4mm top + 5.3mm hollow skirt (sits 0.6mm inside bezel rim)

// Alignment pins (3mm printed pins or filament/dowel)
pin_d           = 3.0;
pin_len         = 10.0;
pin_hole_d      = 3.25;   // Clearance for 3.0mm pin
pin_hole_depth  = 5.5;    // Per half

// ---------- Saxophone Body Dimensions (mm) ----------
// Assembled coordinates: X = left/right (split at X=0), Y = front(+)/back(-), Z = up(+)
body_h          = 124;
tube_r_bot      = 14.0;
tube_r_top      = 11.0;

// Front key plate plane & back octave key plate plane (recessed 5.5mm inside key-cup wells)
recess_depth    = 5.5;    // Hides entire 5.0mm upper switch housing inside bezel well
recess_well_w   = 16.2;   // Clears 15.6mm MX switch flange + 14.8mm keycap skirt
front_bezel_y   = 15.0;   // Outer rim of front key-cup bezels
back_bezel_y    = -14.0;  // Outer rim of back octave key bezel
front_plate_y   = front_bezel_y - recess_depth; // 9.5mm (snap-in ledge recessed 5.5mm)
back_plate_y    = back_bezel_y + recess_depth;  // -8.5mm (snap-in ledge recessed 5.5mm)

// 6 front keys (upper stack: B, A, G; lower stack: F, E, D) - 17.0mm spacing
key_z           = [101, 84, 67, 49, 32, 15];
// 1 back thumb octave key (above upper stack, clear of top front switch cavity)
octave_z        = 117;

// Bow & Bell geometry (wide U-bend + forward tilt for ample switch & finger clearance)
bow_r_curve     = 30.0;   // Radius of U-bend centerline (bell center at Y = 60mm)
bell_tilt_deg   = 16.0;   // Forward tilt of bell away from lower keys
bell_h          = 44.0;   // Height of bell above Z=0

// Keycap dimensions
pearl_d         = 14.8;   // 0.7mm radial clearance inside 16.2mm recessed well
pearl_h         = 5.2;

// ---------- Helper Modules ----------

// Swept segmented curve between 3D points with varying radii
module swept_tube(pts, radii) {
    for (i = [0 : len(pts) - 2]) {
        hull() {
            translate(pts[i]) sphere(r = radii[i], $fn = 36);
            translate(pts[i + 1]) sphere(r = radii[i + 1], $fn = 36);
        }
    }
}

// Single MX switch cutout + recessed upper well + internal pin cavity
module mx_pocket(pos, rot_z = 0) {
    translate(pos)
    rotate([0, 0, rot_z]) {
        // Upper recessed well (16.2 x 16.2) from Y = 0 out past bezel rim so switch housing is hidden
        translate([0, (recess_depth + 2.0) / 2, 0])
            cube([recess_well_w, recess_depth + 2.0, recess_well_w], center = true);

        // Plate cutout (14.05 x 14.05) from Y = +0.5 down to Y = -mx_plate_thick
        translate([0, (0.5 - mx_plate_thick) / 2, 0])
            cube([mx_cutout, mx_plate_thick + 0.5, mx_cutout], center = true);

        // Internal cavity behind plate for housing & pins
        translate([0, -mx_plate_thick - mx_cavity_d / 2 + 0.01, 0])
            cube([mx_cavity_w, mx_cavity_d, mx_cavity_w], center = true);
    }
}

// Key-cup bezel around each front switch (wide enough for 16.2x16.2mm recessed well)
module front_key_bezel(z_pos) {
    translate([0, front_bezel_y - 7.5, z_pos])
    rotate([-90, 0, 0])
        cylinder(h = 7.5, r1 = 13.0, r2 = 12.4, $fn = 40);
}

// Back octave key boss (wide enough for 16.2x16.2mm recessed well)
module back_octave_boss(z_pos) {
    translate([0, back_bezel_y + 7.5, z_pos])
    rotate([90, 0, 0])
        cylinder(h = 7.5, r1 = 13.0, r2 = 12.4, $fn = 40);
}

// Full saxophone outer shell (solid before subtracting switch cavities)
module sax_outer_solid() {
    // 1. Main conical body tube (Z = 0 to body_h)
    cylinder(h = body_h, r1 = tube_r_bot, r2 = tube_r_top, $fn = 48);

    // 2. Front key-stack spine & bezels so switches sit on a clean recessed plane
    hull() {
        translate([0, front_bezel_y - 7.5, key_z[5]])
            rotate([-90, 0, 0]) cylinder(h = 7.5, r = 11.5, $fn = 36);
        translate([0, front_bezel_y - 7.5, key_z[0]])
            rotate([-90, 0, 0]) cylinder(h = 7.5, r = 11.5, $fn = 36);
        translate([0, 2.0, key_z[5]]) sphere(r = 10.5, $fn = 32);
        translate([0, 2.0, key_z[0]]) sphere(r = 10.2, $fn = 32);
    }
    for (kz = key_z) {
        front_key_bezel(kz);
    }

    // 3. Back thumb octave key boss
    back_octave_boss(octave_z);

    // 4. Right-hand thumb hook (classic sax detail on the back lower body)
    translate([0, -14.2, 34])
    hull() {
        sphere(r = 3.2, $fn = 24);
        translate([0, -5.5, -3.5]) sphere(r = 2.6, $fn = 24);
        translate([0, -7.5, -8.0]) sphere(r = 2.2, $fn = 24);
    }

    // 5. Neck tenon collar ring at Z = body_h
    translate([0, 0, body_h - 2])
        cylinder(h = 5.5, r1 = tube_r_top + 1.8, r2 = tube_r_top + 1.4, $fn = 40);

    // 6. Curved alto sax S-neck + mouthpiece (curves backward -Y toward player)
    neck_pts = [
        [0,   0.0, body_h + 2],
        [0,  -2.5, body_h + 11],
        [0,  -8.5, body_h + 19],
        [0, -17.5, body_h + 23],
        [0, -27.0, body_h + 23],
        [0, -34.0, body_h + 20]
    ];
    neck_r = [10.4, 9.4, 8.3, 7.5, 6.9, 6.6];
    swept_tube(neck_pts, neck_r);

    // Cork collar & tapered mouthpiece
    mouth_pts = [
        [0, -34.0, body_h + 20],
        [0, -41.0, body_h + 17.5],
        [0, -50.0, body_h + 14.0],
        [0, -56.0, body_h + 11.5]
    ];
    mouth_r = [7.4, 7.2, 5.0, 3.2];
    swept_tube(mouth_pts, mouth_r);

    // 7. Bottom U-bow (180-degree curve from Y=0 to Y=2*bow_r_curve)
    bow_steps = 16;
    bow_pts = [
        for (i = [0 : bow_steps])
            let(a = 180 * i / bow_steps)
            [0, bow_r_curve - bow_r_curve * cos(a), -bow_r_curve * sin(a)]
    ];
    bow_r = [
        for (i = [0 : bow_steps])
            tube_r_bot + (15.5 - tube_r_bot) * (i / bow_steps)
    ];
    swept_tube(bow_pts, bow_r);

    // 8. Upturned flared bell (trimmed flat at the bell rim plane so no dome protrudes)
    bell_steps = 12;
    bell_pts = [
        for (i = [0 : bell_steps])
            let(t = i / bell_steps)
            [0, 2 * bow_r_curve + t * bell_h * sin(bell_tilt_deg), t * bell_h * cos(bell_tilt_deg)]
    ];
    bell_r = [
        for (i = [0 : bell_steps])
            let(t = i / bell_steps)
            15.5 + 8.0 * pow(t, 2.2)
    ];
    bell_top = bell_pts[bell_steps];
    difference() {
        swept_tube(bell_pts, bell_r);
        // Slice off the spherical end cap above the bell rim plane
        translate(bell_top)
        rotate([-bell_tilt_deg, 0, 0])
        translate([0, 0, 20])
            cube([80, 80, 40], center = true);
    }

    // Bell rim bead
    translate(bell_top)
    rotate([-bell_tilt_deg, 0, 0]) {
        rotate_extrude($fn = 48)
            translate([22.4, 0, 0])
                circle(r = 2.2, $fn = 24);
    }

    // Bow guard / brace between main body and bell base
    hull() {
        translate([0, 10, 4]) sphere(r = 3.5, $fn = 20);
        translate([0, 2 * bow_r_curve - 10, 4]) sphere(r = 3.5, $fn = 20);
    }
}

// Alignment pin holes on the X=0 split plane (4 pins in solid wall sections, clear of switch cavities)
pin_positions = [
    [0, -27.0, body_h + 23], // Upper S-neck
    [0,  -7.5, 76],          // Mid-body back spine (behind front switch cavities)
    [0,  30.0, -25],         // Bottom U-bow
    [0,  62.0, 14]           // Bell base
];

module sax_body_complete() {
    difference() {
        sax_outer_solid();

        // Subtract 6 front MX switch pockets
        for (kz = key_z) {
            mx_pocket([0, front_plate_y, kz], rot_z = 0);
        }

        // Subtract 1 back thumb octave MX switch pocket
        mx_pocket([0, back_plate_y, octave_z], rot_z = 180);

        // Shallow hollow cone inside bell top for authentic look (no overhang issues when split)
        translate([0, 2 * bow_r_curve + bell_h * sin(bell_tilt_deg), bell_h * cos(bell_tilt_deg)])
        rotate([-bell_tilt_deg, 0, 0])
        translate([0, 0, -24])
            cylinder(h = 26, r1 = 8, r2 = 23.0, $fn = 48);

        // Alignment pin holes across X=0
        for (p = pin_positions) {
            translate(p)
            rotate([0, 90, 0])
                cylinder(h = pin_hole_depth * 2, d = pin_hole_d, center = true, $fn = 24);
        }
    }
}

// Left half (X <= 0) rotated flat onto Z=0 print bed
module left_half_printable() {
    rotate([0, 90, 0])
    intersection() {
        sax_body_complete();
        translate([-100, -100, -100])
            cube([100, 250, 350]);
    }
}

// Right half (X >= 0) rotated flat onto Z=0 print bed
module right_half_printable() {
    rotate([0, -90, 0])
    intersection() {
        sax_body_complete();
        translate([0, -100, -100])
            cube([100, 250, 350]);
    }
}

// ---------- Keycaps ----------

// MX cross stem socket (oriented pointing down in -Z, base at Z=0)
module mx_stem_post() {
    difference() {
        cylinder(h = stem_h, d = stem_outer_d, $fn = 32);
        translate([0, 0, -0.1]) {
            cube([cross_len, cross_w, stem_h + 0.2], center = false);
        }
    }
}

module rounded_square_2d(w, r) {
    offset(r = r)
        square([w - 2 * r, w - 2 * r], center = true);
}

// Round Ø5.66mm MX stem with flared ceiling gusset and tapered cross slot (Z=0 at ceiling, Z=stem_h at entry)
module mx_stem_centered() {
    difference() {
        union() {
            cylinder(h = stem_h, d = stem_outer_d, $fn = 36);
            // Flared base gusset at cap ceiling (Z = 0..1.8mm) for high strength
            cylinder(h = 1.8, d1 = stem_gusset_d, d2 = stem_outer_d, $fn = 36);
        }
        // Tapered cross slot: (cross_w_deep x cross_len_deep) at Z=0.6 -> (cross_w_entry x cross_len_entry) at Z=stem_h
        hull() {
            translate([0, 0, 0.6])
                cube([cross_len_deep, cross_w_deep, 0.1], center = true);
            translate([0, 0, stem_h + 0.1])
                cube([cross_len_entry, cross_w_entry, 0.1], center = true);
        }
        hull() {
            translate([0, 0, 0.6])
                cube([cross_w_deep, cross_len_deep, 0.1], center = true);
            translate([0, 0, stem_h + 0.1])
                cube([cross_w_entry, cross_len_entry, 0.1], center = true);
        }
    }
}

module pearl_keycap_cavity() {
    hull() {
        translate([0, 0, cap_top_t])
            cylinder(h = 0.2, d = pearl_d - 2.8, $fn = 48);
        translate([0, 0, cap_total_h - 0.19])
            linear_extrude(height = 0.2)
                rounded_square_2d(cap_inner_w, cap_inner_r);
    }
}

module pearl_keycap_assembled() {
    translate([0, 0, cap_total_h - cap_top_t - stem_h])
    rotate([180, 0, 0])
    translate([0, 0, -stem_h])
        mx_stem_centered();

    difference() {
        union() {
            hull() {
                linear_extrude(height = 0.2)
                    rounded_square_2d(cap_base_w, cap_base_r);
                translate([0, 0, cap_total_h - cap_top_t - 0.2])
                    cylinder(h = 0.2, d = pearl_d, $fn = 48);
            }
            translate([0, 0, cap_total_h - cap_top_t])
                cylinder(h = cap_top_t, d = pearl_d, $fn = 48);
        }
        translate([0, 0, cap_total_h])
        mirror([0, 0, 1])
            pearl_keycap_cavity();
        // Subtle 0.4mm pearl dish on top (leaves 2.0mm solid center)
        translate([0, 0, cap_total_h + 10.8])
            sphere(r = 11.2, $fn = 48);
    }
}

module pearl_keycap_printable() {
    // Print upside-down: round pearl face at Z=0, morphing smoothly to 15.0x15.0mm square base at Z=7.7
    difference() {
        union() {
            cylinder(h = cap_top_t, d = pearl_d, $fn = 48);
            hull() {
                translate([0, 0, cap_top_t])
                    cylinder(h = 0.2, d = pearl_d, $fn = 48);
                translate([0, 0, cap_total_h - 0.2])
                    linear_extrude(height = 0.2)
                        rounded_square_2d(cap_base_w, cap_base_r);
            }
        }
        pearl_keycap_cavity();
        // Subtle 0.4mm pearl dish on Z=0 face (leaves 2.0mm solid center)
        translate([0, 0, -0.01])
            cylinder(h = 0.4, d1 = pearl_d - 4.0, d2 = pearl_d - 6.0, $fn = 48);
    }
    translate([0, 0, cap_top_t])
        mx_stem_centered();
}

module octave_keycap_cavity() {
    hull() {
        translate([0, 0, cap_top_t])
        hull() {
            translate([0, -3.5, 0]) cylinder(h = 0.2, d = 11.2, $fn = 36);
            translate([0,  5.5, 0]) cylinder(h = 0.2, d = 7.4,  $fn = 36);
        }
        translate([0, 0, cap_total_h - 0.19])
            linear_extrude(height = 0.2)
                rounded_square_2d(cap_inner_w, cap_inner_r);
    }
}

// Thumb octave paddle keycap (square base morphing to teardrop sax octave key)
module octave_keycap_assembled() {
    translate([0, 0, cap_total_h - cap_top_t - stem_h])
    rotate([180, 0, 0])
    translate([0, 0, -stem_h])
        mx_stem_centered();

    difference() {
        union() {
            hull() {
                linear_extrude(height = 0.2)
                    rounded_square_2d(cap_base_w, cap_base_r);
                translate([0, 0, cap_total_h - cap_top_t - 0.2])
                hull() {
                    translate([0, -3.5, 0]) cylinder(h = 0.2, d = 14.0, $fn = 36);
                    translate([0,  5.5, 0]) cylinder(h = 0.2, d = 10.0, $fn = 36);
                }
            }
            translate([0, 0, cap_total_h - cap_top_t])
            hull() {
                translate([0, -3.5, 0]) cylinder(h = cap_top_t, d = 14.0, $fn = 36);
                translate([0,  5.5, 0]) cylinder(h = cap_top_t, d = 10.0, $fn = 36);
            }
        }
        translate([0, 0, cap_total_h])
        mirror([0, 0, 1])
            octave_keycap_cavity();
    }
}

module octave_keycap_printable() {
    difference() {
        union() {
            hull() {
                translate([0, -3.5, 0]) cylinder(h = cap_top_t, d = 14.0, $fn = 36);
                translate([0,  5.5, 0]) cylinder(h = cap_top_t, d = 10.0, $fn = 36);
            }
            hull() {
                translate([0, 0, cap_top_t])
                hull() {
                    translate([0, -3.5, 0]) cylinder(h = 0.2, d = 14.0, $fn = 36);
                    translate([0,  5.5, 0]) cylinder(h = 0.2, d = 10.0, $fn = 36);
                }
                translate([0, 0, cap_total_h - 0.2])
                    linear_extrude(height = 0.2)
                        rounded_square_2d(cap_base_w, cap_base_r);
            }
        }
        octave_keycap_cavity();
    }
    translate([0, 0, cap_top_t])
        mx_stem_centered();
}

module alignment_pin_printable() {
    // Chamfered 3mm alignment pin (prints vertically or flat; flat with slight flat bottom is strongest)
    rotate([0, 90, 0])
    intersection() {
        union() {
            cylinder(h = pin_len - 1.6, d = pin_d, center = true, $fn = 24);
            translate([0, 0, (pin_len - 1.6)/2])
                cylinder(h = 0.8, d1 = pin_d, d2 = pin_d - 0.8, $fn = 24);
            translate([0, 0, -(pin_len - 1.6)/2 - 0.8])
                cylinder(h = 0.8, d1 = pin_d - 0.8, d2 = pin_d, $fn = 24);
        }
        cube([pin_d - 0.3, pin_d + 1, pin_len + 2], center = true);
    }
}

// ---------- Visual Mock Switch for Preview ----------
module mock_mx_switch() {
    color("#333333") translate([0, -2.5, 0]) cube([14, 5, 14], center = true);
    color("#555555") translate([0, 0.5, 0]) cube([15.6, 1.0, 15.6], center = true);
    color("#2b6cb0") translate([0, 2.5, 0]) cube([10, 3.6, 10], center = true);
    color("#3182ce") translate([0, 5.5, 0]) cube([4, 3.6, 1.2], center = true);
    color("#3182ce") translate([0, 5.5, 0]) cube([1.2, 3.6, 4], center = true);
}

// ---------- Part Dispatch ----------
if (part == "preview_assembled") {
    // Gold/brass saxophone body
    color("#d4af37") sax_body_complete();

    // Front 6 switches + pearl keycaps
    for (kz = key_z) {
        translate([0, front_plate_y, kz]) {
            mock_mx_switch();
            color("#f7f4eb")
            translate([0, 4.9, 0])
            rotate([-90, 0, 0])
                pearl_keycap_assembled();
        }
    }

    // Back thumb octave switch + keycap
    translate([0, back_plate_y, octave_z])
    rotate([0, 0, 180]) {
        mock_mx_switch();
        color("#f7f4eb")
        translate([0, 4.9, 0])
        rotate([-90, 0, 0])
            octave_keycap_assembled();
    }

} else if (part == "left_half") {
    left_half_printable();

} else if (part == "right_half") {
    right_half_printable();

} else if (part == "pearl_keycap") {
    pearl_keycap_printable();

} else if (part == "pearl_keycaps_6") {
    for (ix = [0 : 2], iy = [0 : 1]) {
        translate([ix * 20, iy * 20, 0])
            pearl_keycap_printable();
    }

} else if (part == "octave_keycap") {
    octave_keycap_printable();

} else if (part == "alignment_pins") {
    for (i = [0 : len(pin_positions) - 1]) {
        translate([0, i * 7, pin_d/2 - 0.15])
            alignment_pin_printable();
    }
}
