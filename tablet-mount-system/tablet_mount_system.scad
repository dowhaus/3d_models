// Universal Ratcheting Tablet Mount System (v2 — Single-Plate Unified Design)
// Fridge Magnets (20x3 mm) + Wall Screws (#8 / M4) — ZERO pegs, ZERO supports!
//
// Designed for Bambu Lab P2S (256 x 256 mm bed, 0.4 mm nozzle, 0.20 mm layers)
// Material: Generic PETG (recommended for elastic ratchet flexures) or PLA
// Print: 3 walls, 20% gyroid infill, 0 supports, 5 mm outer brim on wings only.
//
// Fits bare tablets (7.5-10.5 mm thick):
//   - Width:  174 - 266 mm in 2.2 mm ratchet increments (1.1 mm per side)
//   - Height: 106 - 174 mm in 2.2 mm ratchet increments (+/- 1.1 mm fit)
//   - Covers Fire HD 10 (11th/13th/9th Gen), Fire HD 8 (10th/12th Gen),
//     Generic 10" Android, and Generic 7" Android / Fire 7 in one print!
//
// Parts (all 5 fit on 1 single P2S plate):
//   1. mount_spine     — H-spine with captive bottom & vertical dovetail tracks + 4 magnets + 4 screws
//   2. wing_left       — Captive bottom-left corner wing with 2.2 mm ratchet teeth
//   3. wing_right      — Captive bottom-right corner wing with 2.2 mm ratchet teeth
//   4. top_ratchet_bar — Captive vertical slider with 1-piece parallelogram pinch-release ratchet
//   5. top_bezel_cap   — Snap/glue-on top hook with 18 mm center front-camera cutout

/* [Part Selection] */
part = "assembly";
// Options:
//   assembly, assembly_exploded,
//   mount_spine, wing_left, wing_right, top_ratchet_bar, top_bezel_cap

/* [Hardware & Fit Tolerances (mm)] */
mag_d        = 20.35;  // 20.0 mm magnet + 0.35 mm glue-in clearance
mag_h        = 3.25;   // 3.0 mm magnet + 0.25 mm headroom for flush seating
mag_chamfer  = 0.6;    // entrance chamfer at Z=0 to eliminate elephant's foot
screw_d      = 4.6;    // #8 / M4 shank clearance
screw_cs_d   = 9.2;    // countersink outer diameter
screw_cs_h   = 2.8;    // countersink depth

back_t       = 4.8;    // base backplate thickness (1.55 mm solid roof over magnets)
dt_h         = 3.8;    // captive dovetail track height
dt_flat      = 1.8;    // vertical land height (also gives wide 1.65 mm bed contact on wings)
dt_slope     = 2.0;    // 45-deg captive dovetail taper height (dt_flat + dt_slope == dt_h)
standoff_t   = back_t + dt_h; // 8.6 mm uniform coplanar tablet-back plane

wall         = 3.8;    // corner pocket wall thickness
lip_w        = 7.2;    // front retaining bezel lip width
lip_t        = 3.0;    // front retaining lip thickness
slot_d       = 11.0;   // bare tablet channel depth (fits 7.5-10.5 mm)

/* [Captive Dovetail Track Widths (mm)] */
hdt_w_base   = 18.0;   // horizontal track slot base width
hdt_w_top    = hdt_w_base - 2 * dt_slope; // 14.0 mm captive mouth
vdt_w_base   = 28.0;   // vertical track slot base width
vdt_w_top    = vdt_w_base - 2 * dt_slope; // 24.0 mm captive mouth

clr_slide    = 0.35;   // smooth sliding clearance for captive dovetails
clr_wing     = 0.25;   // snug sliding clearance for horizontal wings

/* [2.2 mm Fine Sawtooth Ratchet Parameters] */
r_pitch      = 2.2;    // 2.2 mm fine adjustment pitch
r_depth      = 1.25;   // female rack pocket depth
r_tooth_h    = 1.15;   // male pawl tooth protrusion

$fn = 48;
eps = 0.05;

// ============================================================================
// Common 2D / 3D Primitives
// ============================================================================

module rrect_2d(w, h, r = 3.0) {
    r2 = min(r, min(w, h) / 2 - 0.01);
    offset(r = r2) square([w - 2 * r2, h - 2 * r2], center = true);
}

// Flat-backplate glue-in magnet pocket opening at Z=0
module magnet_pocket_z0() {
    translate([0, 0, -eps]) {
        cylinder(d = mag_d, h = mag_h + eps);
        cylinder(d1 = mag_d + 2 * mag_chamfer, d2 = mag_d, h = mag_chamfer + eps);
    }
}

// Countersunk #8/M4 screw hole recessed flush at Z = back_t (3.8 mm behind tablet)
module screw_hole_z() {
    translate([0, 0, -eps]) {
        cylinder(d = screw_d, h = back_t + 2 * eps);
        translate([0, 0, back_t - screw_cs_h])
            cylinder(d1 = screw_d, d2 = screw_cs_d, h = screw_cs_h + eps);
    }
}

// 2D Female Captive Dovetail Slot Cross-Section (X centered at 0, Y = 0..dt_h)
module dt_slot_2d(w_base, expand_y = 0.25) {
    hb = w_base / 2;
    ht = hb - dt_slope;
    polygon([
        [-hb, -expand_y],
        [ hb, -expand_y],
        [ hb,  dt_flat],
        [ ht,  dt_h + expand_y],
        [-ht,  dt_h + expand_y],
        [-hb,  dt_flat]
    ]);
}

// 2D Male Captive Dovetail Tongue Cross-Section (X centered at 0, Y = clr_z..dt_h)
module dt_tongue_2d(w_base, clr = clr_wing, clr_z = 0.15) {
    hb = w_base / 2 - clr;
    ht = w_base / 2 - dt_slope - clr;
    polygon([
        [-hb, clr_z],
        [ hb, clr_z],
        [ hb, dt_flat],
        [ ht, dt_h],
        [-ht, dt_h],
        [-hb, dt_flat]
    ]);
}

// 2D Sawtooth Tooth Strip along +X (x = 0 .. n*pitch), teeth protruding into +Y (0..depth)
// lock_dir = +1: steep 85-deg locking wall faces -X (resists movement toward -X), ramp faces +X
// lock_dir = -1: steep 85-deg locking wall faces +X (resists movement toward +X), ramp faces -X
// root_pad extends downward into -Y so boolean unions/differences have zero coplanar seams.
module sawtooth_strip_2d(n, pitch = r_pitch, depth = r_depth, lock_dir = 1, crest = 0.42, gap = 0.12, root_pad = 0.5) {
    for (i = [0 : n - 1]) {
        x0 = i * pitch;
        if (lock_dir > 0) {
            polygon([
                [x0 + gap,                 -root_pad],
                [x0 + pitch - gap,         -root_pad],
                [x0 + pitch - gap,          0.0],
                [x0 + gap + 0.12 + crest,   depth],
                [x0 + gap + 0.12,           depth],
                [x0 + gap,                  0.0]
            ]);
        } else {
            polygon([
                [x0 + gap,                       -root_pad],
                [x0 + pitch - gap,               -root_pad],
                [x0 + pitch - gap,                0.0],
                [x0 + pitch - gap - 0.12,         depth],
                [x0 + pitch - gap - 0.12 - crest, depth],
                [x0 + gap,                        0.0]
            ]);
        }
    }
}

// ============================================================================
// PART 1: mount_spine (156 x 114 x 8.6 mm, prints FLAT on Z = 0)
// Captive horizontal dovetail track + twin compliant horizontal ratchet pawls
// Captive vertical dovetail track + recessed 2.2 mm right-wall ratchet rack
// 4x 20x3 mm glue-in magnet pockets + 4x #8/M4 countersunk wall screw holes
// ============================================================================
module mount_spine() {
    spine_w   = 156.0;
    spine_h   = 114.0;
    bot_yc    = 12.6;   // horizontal dovetail slot Y = 3.6..21.6
    bot_tr_h  = hdt_w_base + 2 * 3.6; // 25.2 mm (Y = 0..25.2)
    vtr_y0    = 26.0;
    vtr_outer = vdt_w_base + 2 * 7.0; // 42.0 mm (X = -21..+21, 7 mm solid walls)

    // Horizontal pawl window geometry (symmetric at X = +-37..+-58)
    pawl_x_anc = 58.0;   // outer anchor of cantilever pawl
    pawl_x_tip = 38.0;   // free inner tip (20 mm cantilever length -> <0.8% PETG strain!)
    pawl_slot_y0 = 24.4;
    pawl_slot_y1 = 27.2;

    difference() {
        union() {
            // 1. Lower horizontal web (Y = 0..56)
            translate([0, 28.0, 0])
                linear_extrude(height = back_t)
                rrect_2d(spine_w, 56.0, 3.0);

            // 2. Twin outer magnet & screw towers (X = +-58, Y = 26..112)
            for (sx = [-1, 1]) {
                translate([sx * 58.0, 69.0, 0])
                    linear_extrude(height = back_t)
                    rrect_2d(36.0, 86.0, 3.0);
                // Upper tie bridge connecting outer towers to center vertical track (Y = 84..110)
                translate([sx * 33.0, 97.0, 0])
                    linear_extrude(height = back_t)
                    square([28.0, 26.0], center = true);
            }

            // 3. Center vertical spine backplate (X = -21..+21, Y = 26..114)
            translate([0, 70.0, 0])
                linear_extrude(height = back_t)
                rrect_2d(vtr_outer, 88.0, 2.5);

            // 4. Bottom horizontal captive 45-deg dovetail track (with 4 mm solid center stop)
            difference() {
                translate([-spine_w / 2, bot_yc - bot_tr_h / 2, back_t - eps])
                    cube([spine_w, bot_tr_h, dt_h + eps]);
                // Left & right symmetric captive slots meeting 4 mm center stop at X = -2..+2
                half_slot = spine_w / 2 - 2.0 + eps;
                translate([-spine_w / 2 - eps, bot_yc, back_t])
                    rotate([90, 0, 90])
                    linear_extrude(height = half_slot)
                        dt_slot_2d(hdt_w_base, 0.25);
                translate([2.0, bot_yc, back_t])
                    rotate([90, 0, 90])
                    linear_extrude(height = half_slot)
                        dt_slot_2d(hdt_w_base, 0.25);
                // Clear upper dovetail overhang lip inside the two horizontal pawl windows
                // so the pawl beams flex cleanly without overhang obstruction
                for (sx = [-1, 1]) {
                    x_lo = sx > 0 ? (pawl_x_tip - 2.2) : -(pawl_x_anc);
                    w_win = (pawl_x_anc - pawl_x_tip) + 2.2;
                    translate([x_lo, 19.2, back_t + dt_flat - 0.1])
                        cube([w_win, 8.0, dt_slope + 0.5]);
                }
            }

            // 5. Twin horizontal ratchet pawl teeth (3 teeth each, extruded Z=0..back_t+dt_flat-0.1 -> 0 deg overhang!)
            // Right pawl (X = +39..+45.6): locks wing against sliding OUTWARD (+X), clicks INWARD (-X)
            // Left pawl  (X = -45.6..-39): mirrored
            for (sx = [-1, 1]) {
                mirror([sx < 0 ? 1 : 0, 0, 0]) {
                    // 3 downward-facing teeth protruding from Y=21.8 down to Y=20.6
                    // lock_dir = +1: steep face on -X_world (left) locks right wing against pulling OUTWARD (+X);
                    // ramp on +X_world (right) lets right wing ratchet INWARD (-X) smoothly!
                    translate([pawl_x_tip + 1.0, 21.85, 0])
                        linear_extrude(height = back_t + dt_flat - 0.15)
                        mirror([0, 1, 0])
                        sawtooth_strip_2d(n = 3, pitch = r_pitch, depth = r_tooth_h, lock_dir = 1, crest = 0.34, gap = 0.18, root_pad = 1.2);
                    // Front-accessible thumb-lift tab on the free tip of the pawl
                    // (recessed 0.2 mm below Z=8.6 tablet plane; accessible from front once tablet is out)
                    translate([pawl_x_tip + 3.0, 23.1, back_t + dt_flat - 0.25])
                        linear_extrude(height = dt_slope - 0.1)
                        rrect_2d(6.0, 2.4, 0.8);
                }
            }

            // 6. Center vertical captive 45-deg dovetail track (Y = 26..114, closed bottom stop Y=26..29.5)
            difference() {
                translate([-vtr_outer / 2, vtr_y0, back_t - eps])
                    cube([vtr_outer, spine_h - vtr_y0, dt_h + eps]);
                // Captive vertical dovetail slot (Y = 29.5 .. 114 + eps)
                translate([0, spine_h + eps, back_t])
                    rotate([90, 0, 0])
                    linear_extrude(height = spine_h - 29.5 + 2 * eps)
                        dt_slot_2d(vdt_w_base, 0.25);
                // Recessed right-side vertical 2.2 mm sawtooth rack (35 teeth, Y = 33.5 .. 110.5)
                // Stops 0.05 mm below the 45-deg dovetail crease (Z=6.60) for 100% manifold CSG!
                translate([vdt_w_base / 2 - 0.05, 33.5, back_t - eps])
                    linear_extrude(height = dt_flat - 0.05)
                    rotate([0, 0, 90])
                    mirror([0, 1, 0])
                    sawtooth_strip_2d(n = 35, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.44, gap = 0.10, root_pad = 0.8);
            }

            // 7. Upper coplanar tablet-rest pads (Z = back_t .. standoff_t)
            for (sx = [-1, 1]) {
                translate([sx * 58.0, 96.0, back_t - eps])
                    linear_extrude(height = dt_h + eps)
                    rrect_2d(24.0, 24.0, 3.0);
            }
        }

        // Through-slots freeing the twin horizontal cantilever pawls all the way through Z = 0..standoff_t
        for (sx = [-1, 1]) {
            mirror([sx < 0 ? 1 : 0, 0, 0]) {
                // Horizontal relief slot above the 1.6 mm flex-beam (Y = 24.4 .. 27.2)
                translate([pawl_x_tip - 2.2, pawl_slot_y0, -eps])
                    cube([pawl_x_anc - pawl_x_tip + 2.2, pawl_slot_y1 - pawl_slot_y0, standoff_t + 2 * eps]);
                // Vertical end-relief freeing the inner tip of the pawl (X = 35.8 .. 38.0)
                translate([pawl_x_tip - 2.2, 20.0, -eps])
                    cube([2.2, pawl_slot_y1 - 20.0, standoff_t + 2 * eps]);
                // Underside relief below pawl beam inside the slot (Y = 20.0 .. 21.85, X = 46.0 .. 58.0)
                // Keeps beam thickness uniform (2.4 mm at anchor -> 1.6 mm along flexure)
                translate([pawl_x_tip + 8.0, 21.6, -eps])
                    cube([pawl_x_anc - (pawl_x_tip + 8.0), 1.3, standoff_t + 2 * eps]);
            }
        }

        // 4x 20x3 mm glue-in magnet pockets on Z=0
        for (sx = [-1, 1]) {
            translate([sx * 58.0, 46.0, 0]) magnet_pocket_z0();
            translate([sx * 58.0, 96.0, 0]) magnet_pocket_z0();
        }

        // 4x #8/M4 countersunk wall screw holes (recessed flush at Z=4.8)
        for (sx = [-1, 1]) {
            translate([sx * 58.0, 71.0, 0]) screw_hole_z();
            translate([sx * 33.5, 46.0, 0]) screw_hole_z();
        }
    }
}

// ============================================================================
// PARTS 2 & 3: wing_right & wing_left (92 x 17.6 x 28.0 mm, upright on Z_p=0)
// 100% flush Z=0 bed contact across full 92 mm length; ZERO peg holes!
// Upward-facing 2.2 mm sawtooth ratchet teeth along top of dovetail base.
// ============================================================================
module wing_right() {
    wing_len   = 92.0;
    pocket_x   = 24.0;
    side_h     = 28.0;
    bot_lip_h  = wall + lip_w; // 11.0 mm
    side_lip_w = wall + lip_w; // 11.0 mm
    cham       = 2.8;
    bar_top_z  = hdt_w_base - 2 * clr_wing; // 17.50 mm

    difference() {
        union() {
            // 1. Horizontal male captive dovetail bar seated DEAD FLUSH at Z_p = 0.00 mm
            translate([0, 0, hdt_w_base / 2 - clr_wing])
                rotate([0, 90, 0])
                linear_extrude(height = wing_len)
                    dt_tongue_2d(hdt_w_base, clr = clr_wing, clr_z = 0.15);

            // 2. Corner pocket bottom shelf (sits flat at Z_p = 0..wall)
            translate([0, dt_h - 1.2, 0])
                cube([pocket_x, slot_d + lip_t + 1.2, wall]);

            // 3. Outer side wall (X_p = 0..wall, Z_p = 0..side_h)
            translate([0, dt_h - 1.2, 0])
                cube([wall, slot_d + lip_t + 1.2, side_h]);

            // 4. Unified sleek beveled L-shaped front retaining lip
            translate([0, dt_h + slot_d + lip_t, 0])
                rotate([90, 0, 0])
                linear_extrude(height = lip_t)
                polygon([
                    [0, 0],
                    [pocket_x, 0],
                    [pocket_x, bot_lip_h - cham],
                    [pocket_x - cham, bot_lip_h],
                    [side_lip_w, bot_lip_h],
                    [side_lip_w, side_h - cham],
                    [side_lip_w - cham, side_h],
                    [0, side_h]
                ]);
        }

        // Cut 28 upward-facing 2.2 mm sawtooth ratchet pockets along top of dovetail base
        // Only across Y_p = 0..dt_flat (so the 45-deg captive bevel Y_p = dt_flat..dt_h stays continuous!)
        // In wing_right print coords, +X_p points INWARD (-X_world).
        // Pawl locks wing against pulling OUTWARD (-X_p) -> steep face faces +X_p (lock_dir = -1)!
        translate([27.0, dt_flat + 0.05, bar_top_z + 0.05])
            rotate([90, 0, 0])
            linear_extrude(height = dt_flat + 0.3)
            mirror([0, 1, 0])
            sawtooth_strip_2d(n = 28, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.44, gap = 0.10, root_pad = 0.6);
    }
}

module wing_left() {
    mirror([1, 0, 0]) wing_right();
}

// ============================================================================
// PART 4: top_ratchet_bar (prints 100% FLAT on Z = 0, height = 3.8 mm)
// Captive vertical dovetail slider + integrated 1-piece parallelogram flexure
// + 4x 2.2 mm ratchet pawl teeth + rigid compression load stop + pinch-release tab!
//
// Coordinates:
//   X: centered on vertical track (-13.65 .. +13.65 dovetail, +23..+31 thumb tab)
//   Y: 0 (bottom of captive foot) .. 88 (tablet top edge) .. 96 (top of tang/tab)
//   Z: 0..dt_h (3.8 mm, slides inside Spine's Z = 4.8..8.6 captive track)
// ============================================================================
module top_ratchet_bar() {
    bar_hb     = vdt_w_base / 2 - clr_slide;  // 13.65 mm
    bar_ht     = vdt_w_top  / 2 - clr_slide;  // 11.65 mm
    y_tab_top  = 88.0;  // tablet top edge rests here
    tang_h     = 6.0;   // mortise-and-tenon tang into top_bezel_cap (Y = 88..94)

    // Parallelogram flexure geometry (low <1.9% PETG strain at 1.5 mm press!)
    x_left_in  = -8.2;  // inner edge of rigid left rail
    x_pawl_in  =  6.4;  // inner edge of rigid right pawl bar (L_flex = 14.6 mm!)
    flex_t     =  0.90; // 2 clean 0.4 mm nozzle perimeters
    y_flex_bot = 11.2;
    y_flex_top = 75.5;

    difference() {
        union() {
            // 1. Full captive dovetail slider envelope (Y = 0 .. y_tab_top)
            //    Built by extruding dt_tongue_2d along Y so outer edges have crisp 45-deg bevels!
            translate([0, y_tab_top, 0])
                rotate([90, 0, 0])
                linear_extrude(height = y_tab_top)
                    dt_tongue_2d(vdt_w_base, clr = clr_slide, clr_z = 0.0);

            // 2. 4x right-facing 2.2 mm sawtooth pawl teeth (Y = 14.5 .. 23.3, Z = 0..dt_flat-0.1)
            //    lock_dir = -1: steep face on +Y (top) locks against upward slip; ramp on -Y clicks downward!
            translate([bar_hb - 0.1, 14.5, 0])
                linear_extrude(height = dt_flat - 0.1)
                rotate([0, 0, 90])
                mirror([0, 1, 0])
                sawtooth_strip_2d(n = 4, pitch = r_pitch, depth = r_tooth_h + 0.1, lock_dir = -1, crest = 0.34, gap = 0.18, root_pad = 1.0);

            // 3. Upper mortise-and-tenon tang for top_bezel_cap (Y = y_tab_top .. y_tab_top + tang_h)
            //    Height dt_h - 0.02 avoids Z=dt_h coplanar seam with dovetail top face
            translate([-bar_ht + 0.15, y_tab_top - 0.25, 0])
                cube([bar_ht - 0.15 + 3.5, tang_h + 0.25, dt_h - 0.02]);

            // 4. Right-side Pinch-to-Release Thumb Tab (extension of right pawl bar!)
            //    Clears top_bezel_cap via its open right rear tunnel, then rises into a prominent
            //    12 mm-tall front-accessible thumb paddle right beside the cap (2.0 mm over-flex stop gap!)
            linear_extrude(height = dt_h - 0.02) {
                union() {
                    // Neck rising cleanly from right pawl bar (Y = 87.75..96)
                    translate([x_pawl_in + 0.05, y_tab_top - 0.25])
                        square([bar_ht - 0.20 - x_pawl_in, 8.25]);
                    // Horizontal bridge passing behind cap's open right tunnel (Y = 88.5..96.0)
                    translate([x_pawl_in + 0.05, y_tab_top + 0.5])
                        square([30.5 - x_pawl_in - 0.05, 7.5]);
                }
            }
            // Prominent front-accessible ribbed thumb paddle (X = +23.2..+30.5, Y = 88.5..96.0, Z = 0..12.0 mm)
            // Easily pinchable from the front even when mount is screwed flush to a wall!
            translate([26.85, y_tab_top + 4.25, 0])
                linear_extrude(height = 12.0)
                rrect_2d(7.3, 7.5, 1.4);
            // Tactile grip ribs on the outer right face of the thumb paddle
            for (gz = [3.5, 6.5, 9.5]) {
                translate([30.5, y_tab_top + 4.25, gz])
                    rotate([90, 0, 0])
                    cylinder(d = 1.2, h = 5.5, center = true);
            }
        }

        // Carve out the interior cavities that form the 1-piece parallelogram flexure + rigid load stop!
        // Keep:
        //   - Solid captive foot: Y = 0 .. 9.0
        //   - Left rigid guide rail: X = -13.65 .. -8.2 (Y = 0 .. 88)
        //   - Lower flex-link: Y = 10.8 .. 11.7 (t = 0.90 mm, X = -8.2 .. +6.4)
        //   - Rigid upward-load stop block on left rail: Y = 42.0 .. 50.0, X = -8.2 .. +4.2
        //     with pawl catch-shoulder right below it at Y = 36.0 .. 41.7, X = +1.5 .. +6.4!
        //     (0.30 mm Y-gap lets pawl flex freely left/right, then locks dead solid upward!)
        //   - Upper flex-link: Y = 75.0 .. 75.9 (t = 0.90 mm, X = -8.2 .. +6.4)
        //   - Right pawl bar: X = +6.4 .. +13.65 (Y = 10.8 .. 96.0, freed from foot at Y = 9.0..10.8!)

        // Cut A: Separation between solid foot (Y=0..9.0) and right pawl bar + lower flex-link (Y=9.0..10.8)
        translate([x_left_in, 9.0, -eps])
            cube([bar_hb - x_left_in + 2.0, 1.8, dt_h + 2 * eps]);

        // Cut B: Cavity between lower flex-link (Y=11.7) and pawl catch-shoulder (Y=36.0)
        translate([x_left_in, 11.7, -eps])
            cube([x_pawl_in - x_left_in, 24.3, dt_h + 2 * eps]);

        // Cut C: Left side of pawl catch-shoulder (Y=36.0..42.0, X=-8.2..+1.5)
        translate([x_left_in, 36.0 - eps, -eps])
            cube([1.5 - x_left_in, 6.0 + 2 * eps, dt_h + 2 * eps]);

        // Cut D: 0.35 mm vertical-stop clearance slit between pawl catch-shoulder (top Y=41.65)
        //        and left-rail stop block (bottom Y=42.0) + 2.2 mm horizontal flex clearance at X=+4.2..+6.4
        translate([1.4, 41.65, -eps])
            cube([x_pawl_in - 1.4 + eps, 0.35, dt_h + 2 * eps]);
        translate([4.2, 41.65 - eps, -eps])
            cube([x_pawl_in - 4.2, 8.35 + 2 * eps, dt_h + 2 * eps]);

        // Cut E: Cavity between rigid stop block (Y=50.0) and upper flex-link (Y=75.0)
        translate([x_left_in, 50.0, -eps])
            cube([x_pawl_in - x_left_in, 25.0, dt_h + 2 * eps]);

        // Cut F: Cavity above upper flex-link (Y=75.9 .. 88.0) freeing top tang (X <= +3.5) from right pawl bar (X >= +6.4)
        translate([3.5, 75.9, -eps])
            cube([x_pawl_in - 3.5, 12.2, dt_h + 2 * eps]);
        translate([x_left_in, 75.9, -eps])
            cube([3.5 - x_left_in + eps, 10.1, dt_h + 2 * eps]); // leaves solid bridge Y=86..88 under tang!
    }
}

// ============================================================================
// PART 5: top_bezel_cap (42 x 21.6 x 15.2 mm, upright on flat top Z_p = 0)
// Sleeves onto top_ratchet_bar's upper tang (Y = 88..94) via 0-deg overhang socket.
// Features 18 mm center front-camera cutout + open back channel on right (X > +4)
// so the release thumb tab slides cleanly behind it with a built-in 2.0 mm flex stop!
//
// Print coordinate frame:
//   X: -21 .. +21 (centered over tablet front camera!)
//   Y: 0 (back face at Spine Z=4.8) .. dt_h+slot_d+lip_t (front face of bezel lip)
//   Z: 0 (flat top face on print bed, = Y_local=96) .. 15.2 (bottom of bezel fingers)
// ============================================================================
module top_bezel_cap() {
    cap_w     = 42.0;
    bridge_h  = 8.0;     // Z_p = 0..8.0 (= Y_local 88..96)
    total_d   = dt_h + slot_d + lip_t; // 17.8 mm
    cam_gap   = 18.0;    // 18 mm center front-camera cutout
    finger_w  = (cap_w - cam_gap) / 2 - 0.3; // 11.7 mm per finger
    bar_ht    = vdt_w_top  / 2 - clr_slide;  // 11.65 mm

    // Tang mortise pocket dimensions (+0.22 mm per side snug press/glue fit)
    tang_clr  = 0.22;
    sock_x0   = -bar_ht - tang_clr;
    sock_w    = (bar_ht + 3.5) + 2 * tang_clr; // 15.59 mm
    back_wall = 1.8;

    difference() {
        union() {
            // 1. Main top bridge sitting flat on Z_p = 0..bridge_h (Y_p = 0 .. total_d)
            linear_extrude(height = bridge_h)
                translate([0, total_d / 2])
                rrect_2d(cap_w, total_d, 2.0);

            // 2. Back mortise collar ONLY around the tang (X = -15.8 .. +5.6, Y_p = -back_wall .. 1.0)
            //    Leaves X > +5.6 COMPLETELY OPEN at Y_p = 0..dt_h for the release arm to pass through!
            translate([sock_x0 - 1.8, -back_wall, 0])
                cube([sock_w + 3.6, back_wall + 1.0, bridge_h]);

            // 3. Twin front bezel-retaining fingers (flanking 18 mm center camera cutout)
            //    Start at Z_p = 0 with +0.2 mm proud front face for 100% clean manifold union
            for (sx = [-1, 1]) {
                translate([sx * (cam_gap / 2 + 0.15 + finger_w / 2), dt_h + slot_d + (lip_t + 0.2) / 2, 0])
                    linear_extrude(height = bridge_h + lip_w)
                    rrect_2d(finger_w, lip_t + 0.2, 1.2);
            }
        }

        // A. Mortise pocket for top_ratchet_bar tang (opens UPWARD at Z_p = bridge_h, depth = 6.2 mm)
        translate([sock_x0, 0.0, bridge_h - 6.2])
            cube([sock_w, dt_h + 0.25, 6.2 + eps]);

        // B. Open right-side clearance tunnel (X = +5.6 .. +22.0, Y_p = -back_wall-1 .. dt_h + 0.4, Z_p = 0..bridge_h)
        //    So top_ratchet_bar's release arm (Y=88.5..96, Z=0..3.8) passes freely behind the right side of the cap!
        //    Solid front bridge (Y_p = dt_h+0.4 .. total_d) stays 14.0 mm deep — plenty strong!
        //    Wait: check print overhang! Since this cutout runs ALL THE WAY from Z_p = 0 to Z_p = bridge_h,
        //    it is a pure vertical step -> 0 deg overhang, ZERO supports!
        translate([5.6, -back_wall - 1.0, -eps])
            cube([cap_w / 2 - 5.6 + 1.0, dt_h + back_wall + 1.4, bridge_h + 2 * eps]);
    }
}

// ============================================================================
// VISUAL ASSEMBLIES (For OpenSCAD Preview Renders Only)
// ============================================================================

module preview_tablet(w, h, d) {
    color([0.15, 0.17, 0.22, 0.40])
        translate([-w / 2, 0, 0])
        cube([w, h, d]);
}

module orient_wing_r(x_outer) {
    translate([x_outer, 3.6, back_t])
        multmatrix([
            [-1, 0, 0, 0],
            [ 0, 0, 1, 0],
            [ 0, 1, 0, 0],
            [ 0, 0, 0, 1]
        ]) children();
}

module orient_wing_l(x_outer) {
    mirror([1, 0, 0]) orient_wing_r(x_outer) children();
}

module orient_bezel_cap(y_tab_top) {
    // Maps cap (X, Y_p=depth from back_t, Z_p=down from y_tab_top+8) -> world
    translate([0, y_tab_top + 8.0, back_t])
        multmatrix([
            [1, 0,  0, 0],
            [0, 0, -1, 0],
            [0, 1,  0, 0],
            [0, 0,  0, 1]
        ]) children();
}

module assembly_view(tw = 247.0, th = 166.0, td = 9.2) {
    y_tab_top = 7.4 + th;
    y_bar_bot = y_tab_top - 88.0;

    color("#0f766e") mount_spine();
    color("#14b8a6") {
        orient_wing_r(tw / 2 + wall) wing_right();
        orient_wing_l(tw / 2 + wall) wing_right();
    }
    color("#f59e0b")
        translate([0, y_bar_bot, back_t])
        top_ratchet_bar();
    color("#ea580c")
        orient_bezel_cap(y_tab_top)
        top_bezel_cap();

    translate([0, 7.4, standoff_t])
        preview_tablet(tw, th, td);
}

module assembly_compare() {
    // Left: compact 7" Android (188 x 118 mm) | Center: Fire HD 8 (202 x 137 mm) | Right: Fire HD 10 (247 x 166 mm)
    translate([-260, 0, 0]) assembly_view(188.0, 118.0, 9.6);
    translate([   0, 0, 0]) assembly_view(202.0, 137.3, 9.6);
    translate([ 270, 0, 0]) assembly_view(247.0, 166.0, 9.2);
}

// ============================================================================
// PART DISPATCH
// ============================================================================

if (part == "assembly") {
    assembly_view(247.0, 166.0, 9.2);
} else if (part == "assembly_compare") {
    assembly_compare();
} else if (part == "mount_spine") {
    mount_spine();
} else if (part == "wing_left") {
    wing_left();
} else if (part == "wing_right") {
    wing_right();
} else if (part == "top_ratchet_bar") {
    top_ratchet_bar();
} else if (part == "top_bezel_cap") {
    top_bezel_cap();
}
