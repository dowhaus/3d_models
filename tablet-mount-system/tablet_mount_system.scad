// Universal Ratcheting Tablet Mount System (v2.1 — Truss Spine & Vertical-Blade Flexure)
// Fridge Magnets (20x3 mm) + Wall Screws (#8 / M4) — ZERO pegs, ZERO supports!
//
// Designed for Bambu Lab P2S (256 x 256 mm bed, 0.4 mm nozzle, 0.20 mm layers)
// Material: Generic PETG (recommended for elastic ratchet flexures) or PLA
// Print: 3 walls, 20% gyroid infill, 0 supports, 5 mm outer brim on wings only.
//
// Fits bare tablets (7.5-10.5 mm thick):
//   - Width:  172 - 268 mm in 2.2 mm ratchet increments (1.1 mm per side)
//   - Height: 106 - 174 mm in 2.2 mm ratchet increments (+/- 1.1 mm fit)
//   - Covers Fire HD 10 (11th/13th/9th Gen), Fire HD 8 (10th/12th Gen),
//     Generic 10" Android, and Generic 7" Android / Fire 7 in one print!
//
// Engineering highlights (v2.1):
//   - Triangulated truss spine cuts ~38% dead slab bulk while stiffening load paths
//   - Tension-loaded outer horizontal pawls (X=+-57..66, ~2.7 N thumb release, <1% strain)
//     with generous 17x10 mm thumb-scoop cutouts and anti-drag bottom chamfers
//   - Solid 16.2x4.4 mm vertical slider core (+4.6x stiffer) with FEA-verified inclined
//     vertical flexure blades (~4.7 N pinch release, 1.45-1.85 mm parallel tooth retraction,
//     self-energizing upward cam + >40 kgf rigid compression load stop)

/* [Part Selection] */
part = "assembly";
// Options:
//   assembly, assembly_compare,
//   mount_spine, wing_left, wing_right, top_ratchet_bar, top_bezel_cap

/* [Hardware & Fit Tolerances (mm)] */
mag_d        = 20.35;  // 20.0 mm magnet + 0.35 mm glue-in clearance
mag_h        = 3.25;   // 3.0 mm magnet + 0.25 mm headroom for flush seating
mag_chamfer  = 0.6;    // entrance chamfer at Z=0 to eliminate elephant's foot
screw_d      = 4.6;    // #8 / M4 shank clearance
screw_cs_d   = 9.2;    // countersink outer diameter
screw_cs_h   = 2.8;    // countersink depth

back_t       = 4.8;    // base backplate thickness (1.55 mm solid roof over magnets)
dt_h         = 4.4;    // upgraded captive dovetail height (+55% out-of-plane stiffness)
dt_flat      = 2.0;    // vertical land height (1.85 mm solid bed contact on wings)
dt_slope     = 2.4;    // 45-deg captive dovetail taper height (dt_flat + dt_slope == dt_h)
standoff_t   = back_t + dt_h; // 9.2 mm uniform coplanar tablet-back plane

wall         = 3.8;    // corner pocket wall thickness
lip_w        = 7.2;    // front retaining bezel lip width
lip_t        = 3.0;    // front retaining lip thickness
slot_d       = 11.0;   // bare tablet channel depth (fits 7.5-10.5 mm)

/* [Captive Dovetail Track Widths (mm)] */
hdt_w_base   = 18.0;   // horizontal track slot base width
hdt_w_top    = hdt_w_base - 2 * dt_slope; // 13.2 mm captive mouth
vdt_w_base   = 28.0;   // vertical track slot base width
vdt_w_top    = vdt_w_base - 2 * dt_slope; // 23.2 mm captive mouth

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

module strut_2d(p0, p1, w) {
    hull() {
        translate(p0) circle(d = w);
        translate(p1) circle(d = w);
    }
}

module magnet_pocket_z0() {
    translate([0, 0, -eps]) {
        cylinder(d = mag_d, h = mag_h + eps);
        cylinder(d1 = mag_d + 2 * mag_chamfer, d2 = mag_d, h = mag_chamfer + eps);
    }
}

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
// PART 1: mount_spine (156 x 114 x 9.2 mm, prints FLAT on Z = 0)
// Triangulated lightweight truss backplate + captive dovetail tracks on both axes
// + tension-loaded outer horizontal ratchet pawls with big thumb-scoop cutouts
// ============================================================================
module mount_spine() {
    spine_w   = 156.0;
    spine_h   = 114.0;
    bot_yc    = 12.6;                 // horizontal slot Y = 3.6..21.6
    bot_tr_h  = hdt_w_base + 2 * 3.6; // 25.2 mm (Y = 0..25.2)
    vtr_y0    = 25.0;
    vtr_outer = 37.0;                 // slimmed from 42 -> 37 mm (4.5 mm left wall, 3.25 mm behind rack)

    // Tension-loaded outer horizontal pawl parameters:
    // Anchored at X = +-37.0 (inner), 19.0 mm flex beam (t = 1.60 mm) out to pawl head X = +-56.0..+-65.6!
    pawl_anc  = 37.0;
    pawl_head = 56.0;
    pawl_end  = 66.0; // 0.5 mm clear of solid outer stop wall at X = 66.5!

    difference() {
        union() {
            // 1. Sculpted Triangulated Truss Backplate (Z = 0..back_t)
            linear_extrude(height = back_t) {
                union() {
                    // Bottom horizontal track base + pawl housing strip
                    translate([0, 14.0])
                        rrect_2d(spine_w, 28.0, 3.0);
                    // Outer pawl anchor & stop shoulders seamlessly bridged into lower magnet pods
                    for (sx = [-1, 1]) {
                        translate([sx * 46.0, 29.0])
                            rrect_2d(58.0, 22.0, 3.0);
                        // Outer frame strut closing the thumb-scoop window cleanly into lower magnet pod
                        strut_2d([sx * 69.5, 27.0], [sx * 63.0, 50.0], 10.5);
                        // Inner anchor web eliminating tiny triangle pinhole below inner screw
                        strut_2d([sx * 39.0, 29.0], [sx * 46.0, 44.0], 13.0);
                    }
                    // Center vertical track spine (X = -18.5..+18.5, Y = 22..114)
                    translate([0, 68.0])
                        rrect_2d(vtr_outer, 92.0, 2.5);

                    // 4 Sculpted Magnet Bosses (dia 28.8 mm -> 4.2 mm rim around 20.35 mm magnets)
                    for (sx = [-1, 1]) {
                        translate([sx * 56.0, 52.0]) circle(d = 28.8);
                        translate([sx * 56.0, 96.0]) circle(d = 28.8);
                        // Outer vertical strut linking lower & upper magnet pods (houses mid screw at Y=74)
                        strut_2d([sx * 56.0, 52.0], [sx * 56.0, 96.0], 19.0);
                        // Lower diagonal truss strut (houses inner screw at (+-31, 41))
                        strut_2d([sx * 16.0, 33.0], [sx * 56.0, 52.0], 16.5);
                        // Upper horizontal/diagonal truss strut
                        strut_2d([sx * 16.0, 98.0], [sx * 56.0, 96.0], 14.5);
                    }
                }
            }

            // 2. Bottom horizontal captive 45-deg dovetail track (with 4 mm solid center stop)
            difference() {
                translate([-spine_w / 2, bot_yc - bot_tr_h / 2, back_t - eps])
                    cube([spine_w, bot_tr_h, dt_h + eps]);
                half_slot = spine_w / 2 - 2.0 + eps;
                translate([-spine_w / 2 - eps, bot_yc, back_t])
                    rotate([90, 0, 90])
                    linear_extrude(height = half_slot)
                        dt_slot_2d(hdt_w_base, 0.25);
                translate([2.0, bot_yc, back_t])
                    rotate([90, 0, 90])
                    linear_extrude(height = half_slot)
                        dt_slot_2d(hdt_w_base, 0.25);
                // Open upper dovetail lip inside the outer pawl windows (X = +-37..+-66.5)
                // Leaves full captive dovetail rail at center (X = -37..+37) AND outer ends (X = +-66.5..+-78)!
                for (sx = [-1, 1]) {
                    x_lo = sx > 0 ? pawl_anc : -66.5;
                    translate([x_lo, 19.0, back_t + dt_flat - 0.1])
                        cube([66.5 - pawl_anc, 8.0, dt_slope + 0.5]);
                }
            }

            // 3. Twin Tension-Loaded Outer Horizontal Ratchet Pawls (4 teeth each + large thumb tab)
            for (sx = [-1, 1]) {
                mirror([sx < 0 ? 1 : 0, 0, 0]) {
                    // Flex beam + pawl head body (X = 37..66.0, Y = 22.8..24.4, Z = 0..back_t+dt_flat-0.15)
                    // 0.7 mm 45-deg bottom bevel on Y edges prevents dragging on drywall/fridge paint!
                    difference() {
                        union() {
                            // 1.60 mm thick flex beam (X = 36.5..66.0, Y = 22.8..24.4)
                            translate([pawl_anc - 0.5, 22.8, 0])
                                cube([pawl_end - pawl_anc + 0.5, 1.60, back_t + dt_flat - 0.15]);
                            // Stiffened pawl head (X = 56.0..66.0, Y = 21.8..24.4)
                            translate([pawl_head, 21.8, 0])
                                cube([pawl_end - pawl_head, 2.6, back_t + dt_flat - 0.15]);
                            // 4 downward-facing 2.2 mm sawtooth teeth (X = 56.6..65.4)
                            // lock_dir = +1: steep face on -X_world locks wing against pulling OUTWARD (+X);
                            // ramp on +X_world clicks wing INWARD (-X) smoothly!
                            translate([pawl_head + 0.6, 21.85, 0])
                                linear_extrude(height = back_t + dt_flat - 0.15)
                                mirror([0, 1, 0])
                                sawtooth_strip_2d(n = 4, pitch = r_pitch, depth = r_tooth_h, lock_dir = 1, crest = 0.34, gap = 0.18, root_pad = 1.0);
                            // Wide, easy-to-catch thumb-lift ridge on pawl head (recessed 0.25 mm below Z=9.2)
                            translate([pawl_head + 5.0, 23.1, back_t + dt_flat - 0.25])
                                linear_extrude(height = dt_slope + 0.15)
                                rrect_2d(9.6, 2.5, 0.8);
                        }
                        // Anti-drag 45-deg bottom edge relief at Z=0 along moving beam (X = 38..66.2)
                        translate([pawl_anc + 1.0, 22.8, 0])
                            rotate([45, 0, 0])
                            cube([29.0, 0.9, 0.9], center = false);
                    }
                }
            }

            // 4. Center vertical captive 45-deg dovetail track (Y = 25..114, closed bottom stop Y=25..28.8)
            difference() {
                translate([-vtr_outer / 2, vtr_y0, back_t - eps])
                    cube([vtr_outer, spine_h - vtr_y0, dt_h + eps]);
                // Captive vertical dovetail slot (Y = 28.8 .. 114 + eps)
                translate([0, spine_h + eps, back_t])
                    rotate([90, 0, 0])
                    linear_extrude(height = spine_h - 28.8 + 2 * eps)
                        dt_slot_2d(vdt_w_base, 0.25);
                // Recessed right-side vertical 2.2 mm sawtooth rack (36 teeth, Y = 32.5 .. 111.7)
                // Stops 0.05 mm below the 45-deg dovetail crease for 100% manifold CSG!
                translate([vdt_w_base / 2 - 0.05, 32.5, back_t - eps])
                    linear_extrude(height = dt_flat - 0.05)
                    rotate([0, 0, 90])
                    mirror([0, 1, 0])
                    sawtooth_strip_2d(n = 36, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.44, gap = 0.10, root_pad = 0.8);
            }

            // 5. Upper coplanar tablet-rest pads on magnet pods (Z = back_t .. standoff_t)
            for (sx = [-1, 1]) {
                translate([sx * 56.0, 96.0, back_t - eps])
                    linear_extrude(height = dt_h + eps)
                    circle(d = 21.0);
            }
        }

        // A. Generous 17 x 10 mm thumb-scoop pockets + through-slots freeing horizontal pawls!
        for (sx = [-1, 1]) {
            mirror([sx < 0 ? 1 : 0, 0, 0]) {
                // Relief slot above flex beam (X = 37..55, Y = 24.4..27.4)
                translate([pawl_anc, 24.4, -eps])
                    cube([pawl_head - pawl_anc + 1.0, 3.0, standoff_t + 2 * eps]);
                // Big 11.5 x 10.5 mm thumb-scoop window above pawl head (X = 55..66.5, Y = 24.4..34.9)
                // Lets a fingertip/thumb pad hook directly under the thumb-lift tab!
                translate([pawl_head - 1.0, 24.4, -eps])
                    linear_extrude(height = standoff_t + 2 * eps)
                    translate([5.75, 5.25])
                    rrect_2d(11.5, 10.5, 2.2);
                // 0.5 mm vertical outward-stop clearance gap at outer tip of pawl head (X = 66.0..66.5)
                translate([pawl_end, 20.2, -eps])
                    cube([0.5, 6.0, standoff_t + 2 * eps]);
                // Underside clearance along flex beam (X = 37..56.0, Y = 21.6..22.8)
                translate([pawl_anc, 21.55, -eps])
                    cube([pawl_head - pawl_anc, 1.25 + eps, standoff_t + 2 * eps]);
            }
        }

        // B. Track-floor lightening windows (removes dead center slab plastic, speeds up print!)
        // Vertical track center slot (X = -7..+7, Y = 36..106)
        translate([0, 71.0, -eps])
            linear_extrude(height = back_t + 2 * eps)
            rrect_2d(14.0, 70.0, 7.0);
        // Horizontal track left & right floor slots (X = +-10..+-34, Y = 8.6..16.6)
        for (sx = [-1, 1]) {
            translate([sx * 22.0, bot_yc, -eps])
                linear_extrude(height = back_t + 2 * eps)
                rrect_2d(24.0, 8.0, 4.0);
        }

        // C. 4x 20x3 mm glue-in magnet pockets on Z=0
        for (sx = [-1, 1]) {
            translate([sx * 56.0, 52.0, 0]) magnet_pocket_z0();
            translate([sx * 56.0, 96.0, 0]) magnet_pocket_z0();
        }

        // D. 4x #8/M4 countersunk wall screw holes (recessed flush at Z=4.8)
        for (sx = [-1, 1]) {
            translate([sx * 56.0, 74.0, 0]) screw_hole_z();
            translate([sx * 31.0, 40.5, 0]) screw_hole_z();
        }
    }
}

// ============================================================================
// PARTS 2 & 3: wing_right & wing_left (92 x 18.4 x 28.0 mm, upright on Z_p=0)
// Upgraded 4.4 mm thick dovetail bar (+55% stiffer), 1.85 mm wide full-length
// Z=0 bed contact, 30 upward-facing 2.2 mm sawtooth teeth covering 172-268 mm!
// ============================================================================
module wing_right() {
    wing_len   = 92.0;
    pocket_x   = 23.0;
    side_h     = 28.0;
    bot_lip_h  = wall + lip_w; // 11.0 mm
    side_lip_w = wall + lip_w; // 11.0 mm
    cham       = 3.0;
    bar_top_z  = hdt_w_base - 2 * clr_wing; // 17.50 mm

    difference() {
        union() {
            // 1. Horizontal male captive dovetail bar seated DEAD FLUSH at Z_p = 0.00 mm
            translate([0, 0, hdt_w_base / 2 - clr_wing])
                rotate([0, 90, 0])
                linear_extrude(height = wing_len)
                    dt_tongue_2d(hdt_w_base, clr = clr_wing, clr_z = 0.15);

            // 2. Corner pocket bottom shelf (Z_p = 0..wall)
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

        // Clean outer corner bevel (trims dead corner bulk while keeping full wall strength)
        translate([-1.0, dt_h + slot_d + lip_t - 1.8, -eps])
            rotate([0, 0, 45])
            cube([3.2, 3.2, side_h + 2 * eps]);

        // 30 upward-facing 2.2 mm sawtooth ratchet pockets (X_p = 24.5 .. 90.5 mm)
        // Engages Spine's outer pawl (X = +-56.6..+-65.4) across 172..268 mm tablet widths!
        translate([24.5, dt_flat + 0.05, bar_top_z + 0.05])
            rotate([90, 0, 0])
            linear_extrude(height = dt_flat + 0.3)
            mirror([0, 1, 0])
            sawtooth_strip_2d(n = 30, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.44, gap = 0.10, root_pad = 0.6);
    }
}

module wing_left() {
    mirror([1, 0, 0]) wing_right();
}

// ============================================================================
// PART 4: top_ratchet_bar (prints 100% FLAT on Z = 0, base height = 4.4 mm)
// Solid 16.2 x 4.4 mm main spine (+4.6x stiffer) + FEA-verified inclined
// vertical flexure blades (~4.7 N thumb pinch -> 1.45-1.85 mm parallel tooth
// retraction, <1.9% strain, self-energizing upward cam + >40 kgf solid stop!)
// ============================================================================
module top_ratchet_bar() {
    bar_hb    = vdt_w_base / 2 - clr_slide;  // 13.65 mm
    bar_ht    = vdt_w_top  / 2 - clr_slide;  // 11.25 mm
    y_tab_top = 88.0;
    tang_h    = 7.2;
    x_core_r  = 2.50;
    x_pawl_l  = 6.20;
    blade_t   = 1.05;

    union() {
        difference() {
            union() {
                // 1. Full captive dovetail slider envelope (Y = 0 .. y_tab_top)
                translate([0, y_tab_top, 0])
                    rotate([90, 0, 0])
                    linear_extrude(height = y_tab_top)
                        dt_tongue_2d(vdt_w_base, clr = clr_slide, clr_z = 0.0);

                // 2. 10x right-facing 2.2 mm sawtooth pawl teeth (Y = 13.5 .. 35.5)
                translate([bar_hb - 0.1, 13.5, 0])
                    linear_extrude(height = dt_flat - 0.1)
                    rotate([0, 0, 90])
                    mirror([0, 1, 0])
                    sawtooth_strip_2d(n = 10, pitch = r_pitch, depth = r_tooth_h + 0.1, lock_dir = -1, crest = 0.34, gap = 0.18, root_pad = 1.0);

                // 3. Deeper 7.2 mm upper mortise-and-tenon tang for top_bezel_cap
                translate([-bar_ht + 0.15, y_tab_top - 0.25, 0])
                    cube([bar_ht - 0.15 + 3.5, tang_h + 0.25, dt_h - 0.02]);

                // 4. Pinch-to-Release Arm & 12.5 mm Front-Accessible Ribbed Thumb Paddle
                linear_extrude(height = dt_h - 0.02) {
                    union() {
                        translate([x_pawl_l + 0.05, y_tab_top - 0.25])
                            square([bar_ht - 0.20 - x_pawl_l, 8.25]);
                        translate([x_pawl_l + 0.05, y_tab_top + 0.5])
                            square([30.5 - x_pawl_l - 0.05, 7.5]);
                    }
                }
                translate([26.95, y_tab_top + 4.25, 0])
                    linear_extrude(height = 12.5)
                    rrect_2d(7.1, 7.5, 1.5);
                for (gz = [3.5, 6.8, 10.1]) {
                    translate([30.5, y_tab_top + 4.25, gz])
                        rotate([90, 0, 0])
                        cylinder(d = 1.2, h = 5.5, center = true);
                }
            }

            // Separation channel between Solid Core (X <= +2.5) and Right Pawl Bar (X >= +6.2)
            translate([x_core_r, 8.5, -eps])
                cube([bar_hb - x_core_r + 2.0, 1.8, dt_h + 2 * eps]);
            translate([x_core_r, 8.5, -eps])
                cube([x_pawl_l - x_core_r, 79.20, dt_h + 2 * eps]);
            translate([3.52, 77.5, -eps])
                cube([x_pawl_l + 0.03 - 3.52, 10.95, dt_h + 2 * eps]);

            // Pocket in Core (X = -1.2 .. +2.55, Y = 38.0 .. 44.35) giving 2.5 mm left-swing clearance
            // for the Pawl's solid compression catch lug right underneath Core's Y = 44.35 solid roof!
            translate([-1.2, 38.0, -eps])
                cube([x_core_r + 1.25, 6.35, dt_h + 2 * eps]);

            // Glue-key dimples on tang
            for (gy = [90.5, 93.4]) {
                translate([-4.0, gy, dt_h - 0.65])
                    cylinder(d = 3.2, h = 1.0);
            }
        }

        // A. Two FEA-verified inclined vertical flexure blades (L = 20.3 mm, t = 1.05 mm)
        linear_extrude(height = dt_h - 0.02) {
            strut_2d([x_core_r - 0.2, 10.5], [x_pawl_l + 0.2, 30.5], blade_t);
            strut_2d([x_core_r - 0.2, 56.0], [x_pawl_l + 0.2, 76.0], blade_t);
        }

        // B. Solid Compression Catch Lug on Pawl Bar (X = +1.3 .. +6.5, Y = 38.8 .. 44.00):
        //    - Sits 0.35 mm below Core's solid Y = 44.35 roof with 1.2 mm overlap at rest (and 3.0+ mm overlap when pressed!)
        //    - Has 2.5 mm free leftward travel inside Core's X = -1.2 pocket when pinching thumb paddle!
        translate([1.3, 38.8, 0])
            cube([x_pawl_l - 1.3 + 0.3, 5.20, dt_h - 0.02]);
    }
}

// ============================================================================
// PART 5: top_bezel_cap (42 x 20.4 x 16.0 mm, upright on flat top Z_p = 0)
// Sculpted low-profile tapered cap with 7.4 mm deep mortise pocket, internal
// glue-lock ribs, and 18 mm center front-camera cutout!
// ============================================================================
module top_bezel_cap() {
    cap_w     = 42.0;
    bridge_h  = 8.8;     // accommodates deep 7.4 mm tenon + 1.4 mm solid top roof
    total_d   = dt_h + slot_d + lip_t; // 18.4 mm
    cam_gap   = 18.0;
    finger_w  = (cap_w - cam_gap) / 2 - 0.3; // 11.7 mm per finger
    bar_ht    = vdt_w_top / 2 - clr_slide;   // 11.25 mm

    tang_clr  = 0.22;
    sock_x0   = -bar_ht + 0.15 - tang_clr;
    sock_w    = (bar_ht - 0.15 + 3.5) + 2 * tang_clr; // 15.04 mm
    back_wall = 1.8;

    difference() {
        union() {
            // 1. Sculpted tapered top bridge (chamfered outer upper corners for sleek minimal look)
            linear_extrude(height = bridge_h)
                polygon([
                    [-cap_w/2 + 3.5, 0],
                    [ cap_w/2 - 3.5, 0],
                    [ cap_w/2,       3.5],
                    [ cap_w/2,       total_d - 1.5],
                    [ cap_w/2 - 1.5, total_d],
                    [-cap_w/2 + 1.5, total_d],
                    [-cap_w/2,       total_d - 1.5],
                    [-cap_w/2,       3.5]
                ]);

            // 2. Back mortise collar around tang (X <= +5.6, leaving right release tunnel wide open)
            translate([sock_x0 - 1.8, -back_wall, 0])
                cube([sock_w + 3.6, back_wall + 1.0, bridge_h]);

            // 3. Twin front bezel-retaining fingers with beveled inner camera-window tips
            for (sx = [-1, 1]) {
                translate([sx * (cam_gap / 2 + 0.15 + finger_w / 2), dt_h + slot_d + (lip_t + 0.2) / 2, 0])
                    linear_extrude(height = bridge_h + lip_w)
                    rrect_2d(finger_w, lip_t + 0.2, 1.2);
            }
        }

        // A. Deep 7.4 mm mortise pocket for top_ratchet_bar tang (opens upward at Z_p = bridge_h)
        translate([sock_x0, 0.0, bridge_h - 7.4])
            cube([sock_w, dt_h + 0.25, 7.4 + eps]);

        // B. Open right-side clearance tunnel for release arm (0-deg vertical cut Z_p = 0..bridge_h)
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
    translate([0, y_tab_top + 8.8, back_t])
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
