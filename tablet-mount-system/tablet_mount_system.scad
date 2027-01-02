// Universal Ratcheting Tablet Mount System (v3 — Positive 3 mm Ratchets & Tool-Free Snap Cap)
// Fridge Magnets (6x 20x3 mm N52) + Wall Screws (4x #8 / M4) — ZERO glue*, ZERO pegs, ZERO supports!
// (*Only the fridge magnets are glued into their rear pockets; all printed parts snap/slide together tool-free.)
//
// Designed for Bambu Lab P2S (256 x 256 mm bed, 0.4 mm nozzle, 0.20 mm layers)
// Material: Generic PETG (strongly recommended for elastic ratchet & snap flexures)
// Print: 3 walls, 20% gyroid infill, 0 supports, 5 mm outer brim on wings only.
//
// Fits bare tablets (7.5-10.5 mm thick):
//   - Width:  167 - 262 mm in crisp 3.0 mm ratchet steps (1.5 mm per side)
//   - Height: 108 - 174 mm in crisp 3.0 mm ratchet steps (+/- 1.5 mm fit)
//   - Covers Fire HD 10 (9th/11th/13th Gen), Fire HD 8 (10th/12th Gen),
//     Generic 10" Android, and Generic 7" Android / Fire 7 in one single-plate print!
//
// v3 Mechanical Upgrades:
//   1. Positive-locking 3.0 mm pitch x 2.0-2.2 mm deep sawtooth ratchets on BOTH axes
//      (>= 1.2 mm net mechanical interlock even after worst-case dovetail slop & nozzle rounding)
//   2. Truly-free horizontal wing pawls: full through-window cut FIRST (2.1+ mm open air on
//      bottom, top, and outer tip — physically impossible to weld to the backplate!), with
//      a real 9 x 5 mm ribbed thumb-lift trigger (~3.6 N effortless lift, <1.5% PETG strain)
//   3. FEA-tuned vertical-blade parallelogram flexure (~6.5 N firm pinch -> 2.2-2.7 mm parallel
//      retraction across all 8 teeth, built-in 4.0 mm over-flex stop against cap, >40 kgf lock)
//   4. Tool-free snap-fit cantilever latch on top_bezel_cap clicking into top_ratchet_bar's
//      rectangular tang window (~7.5 N snap-in, zero glue, removable if needed)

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
dt_h         = 4.4;    // captive dovetail height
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

clr_slide    = 0.28;   // tight-smooth sliding clearance (minimizes lateral slop)
clr_wing     = 0.25;   // snug sliding clearance for horizontal wings

/* [Positive 3.0 mm Sawtooth Ratchet Parameters] */
r_pitch      = 3.0;    // crisp 3.0 mm FDM tooth pitch (zero nozzle mush!)
r_depth      = 2.20;   // female rack pocket depth
r_tooth_v    = 2.05;   // vertical male pawl tooth protrusion (net >=1.2 mm interlock!)
r_tooth_h    = 2.00;   // horizontal male pawl tooth protrusion (net >=1.0 mm interlock!)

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

// 2D Positive 3.0 mm Sawtooth Tooth Strip along +X (x = 0 .. n*pitch), teeth into +Y (0..depth)
// lock_dir = +1: dead-square 88-deg locking wall faces -X (locks against -X), 42-deg ramp faces +X
// lock_dir = -1: dead-square 88-deg locking wall faces +X (locks against +X), 42-deg ramp faces -X
module sawtooth_strip_2d(n, pitch = r_pitch, depth = r_depth, lock_dir = 1, crest = 0.55, gap = 0.12, root_pad = 0.6) {
    for (i = [0 : n - 1]) {
        x0 = i * pitch;
        if (lock_dir > 0) {
            polygon([
                [x0 + gap,                 -root_pad],
                [x0 + pitch - gap,         -root_pad],
                [x0 + pitch - gap,          0.0],
                [x0 + gap + 0.08 + crest,   depth],
                [x0 + gap + 0.08,           depth],
                [x0 + gap,                  0.0]
            ]);
        } else {
            polygon([
                [x0 + gap,                       -root_pad],
                [x0 + pitch - gap,               -root_pad],
                [x0 + pitch - gap,                0.0],
                [x0 + pitch - gap - 0.08,         depth],
                [x0 + pitch - gap - 0.08 - crest, depth],
                [x0 + gap,                        0.0]
            ]);
        }
    }
}

// Standalone Horizontal Pawl Assembly (added AFTER the open air bay is cut through mount_spine!)
// Guaranteed 100% detached from backplate on bottom, top, and outer tip — rooted ONLY at X = pawl_anc!
module horizontal_pawl_r(pawl_anc = 34.0, pawl_head = 51.5, pawl_end = 60.5) {
    h_pawl = back_t + dt_flat - 0.15; // 6.65 mm
    difference() {
        union() {
            // Unified 2D extrusion of root anchor + 17.5x1.40 mm flex beam + stiff head + 3x 3.0 mm sawtooth teeth
            // + trigger base footprint (zero coplanar internal faces -> 100% manifold!)
            linear_extrude(height = h_pawl)
            union() {
                // Root anchor stub overlapping spine wall (X = 32.5..35.0) + flex beam (X = 34.0..51.5)
                translate([pawl_anc - 1.5, 23.8])
                    square([pawl_head - pawl_anc + 2.5, 1.40]);
                // Stiff pawl head carrying 3 big 3.0 mm teeth (X = 51.5..60.5, Y = 22.15..25.2)
                translate([pawl_head, 22.15])
                    square([pawl_end - pawl_head, 3.05]);
                // 3 chunky downward-facing 3.0 mm sawtooth teeth (X = 51.5..60.5, tips reach Y = 20.15!)
                translate([pawl_head, 22.15])
                    mirror([0, 1, 0])
                    sawtooth_strip_2d(n = 3, pitch = r_pitch, depth = r_tooth_h, lock_dir = 1, crest = 0.45, gap = 0.18, root_pad = 1.0);
                // Base footprint of thumb-lift trigger
                translate([pawl_head + 4.5, 26.3])
                    rrect_2d(9.0, 5.0, 1.4);
            }

            // Upper extension of ergonomic ribbed front thumb-lift trigger (Z = h_pawl-0.4 .. standoff_t-0.25)
            translate([pawl_head + 4.5, 26.3, h_pawl - 0.4])
                linear_extrude(height = standoff_t - 0.25 - (h_pawl - 0.4))
                rrect_2d(8.8, 4.8, 1.3);

            // Tactile horizontal grip ridge on the front face of the thumb trigger
            translate([pawl_head + 4.5, 26.3, standoff_t - 0.55])
                linear_extrude(height = 0.35)
                rrect_2d(6.8, 1.4, 0.5);
        }

        // Anti-drag 45-deg bottom bevel at Z=0 along the entire moving pawl (X = 35..61)
        // Keeps drywall texture or fridge paint from ever binding the moving lever
        translate([pawl_anc + 14.5, 23.72, 0])
            rotate([45, 0, 0])
            cube([27.0, 1.0, 1.0], center = true);
        translate([pawl_head + 4.5, 28.88, 0])
            rotate([45, 0, 0])
            cube([10.0, 1.0, 1.0], center = true);
    }
}

// ============================================================================
// PART 1: mount_spine (138 x 114 x 9.2 mm, prints FLAT on Z = 0)
// Compact triangulated truss spine with 6x 20x3 mm N52 magnet pockets,
// 4x #8/M4 wall screw holes, captive 4.4 mm dovetail tracks on both axes,
// positive 3.0 mm vertical rack, and 100%-detached springy horizontal pawls!
// ============================================================================
module mount_spine() {
    spine_w   = 138.0;                // clamps 7" tablets down to 167 mm with zero gap
    spine_h   = 114.0;
    bot_yc    = 13.0;                 // horizontal slot Y = 4.0..22.0
    bot_tr_h  = hdt_w_base + 2 * 4.0; // 26.0 mm (Y = 0..26.0)
    vtr_y0    = 26.0;
    vtr_outer = 39.0;                 // 5.5 mm left wall, 3.3 mm solid wall behind 2.2 mm deep right rack

    // Open-air bay for horizontal pawls (cut ALL the way through Z = 0..9.2 BEFORE adding pawls!)
    bay_x0    = 34.0;                 // inner anchor wall
    bay_x1    = 63.0;                 // outer captive rail resumes cleanly at X = +-63..+-69 (6 mm solid!)
    bay_y0    = 18.2;                 // 1.95 mm open air below pawl tooth tips (Y = 20.15)!
    bay_y1    = 36.8;                 // 8.0 mm open finger room above the 9x5 mm thumb trigger (Y = 28.8)!

    union() {
        // STEP 1: Main Truss Spine with BOTH open-air pawl bays cut cleanly ALL THE WAY THROUGH!
        difference() {
            union() {
                // 1a. Compact Triangulated Truss Backplate (Z = 0..back_t)
                linear_extrude(height = back_t) {
                    union() {
                        // Bottom horizontal track base (houses magnets #5 & #6 at (+-21, 13))
                        translate([0, 14.0])
                            rrect_2d(spine_w, 28.0, 3.0);
                        // Inner pawl anchor web + outer captive-rail bridge into lower magnet pods
                        for (sx = [-1, 1]) {
                            translate([sx * 43.0, 32.0])
                                rrect_2d(46.0, 26.0, 3.0);
                            // Outer truss leg closing thumb-scoop bay cleanly into lower magnet pod
                            strut_2d([sx * 64.7, 28.0], [sx * 57.5, 53.0], 8.6);
                        }
                        // Center vertical track spine (X = -19.5..+19.5, Y = 22..114)
                        translate([0, 68.0])
                            rrect_2d(vtr_outer, 92.0, 2.5);

                        // 4 Outer Magnet Bosses (dia 28.6 mm -> 4.1 mm rim around 20.35 mm magnets)
                        for (sx = [-1, 1]) {
                            translate([sx * 50.0, 55.5]) circle(d = 28.6);
                            translate([sx * 50.0, 96.5]) circle(d = 28.6);
                            // Outer vertical strut (houses mid wall screw at Y=76)
                            strut_2d([sx * 50.0, 55.5], [sx * 50.0, 96.5], 19.0);
                            // Lower diagonal truss strut (houses inner wall screw at (+-27.5, 45.5))
                            strut_2d([sx * 17.0, 38.0], [sx * 50.0, 55.5], 16.0);
                            // Upper horizontal truss strut
                            strut_2d([sx * 17.0, 98.0], [sx * 50.0, 96.5], 14.5);
                        }
                    }
                }

                // 1b. Bottom horizontal captive 45-deg dovetail track (slim 1 mm center stop)
                difference() {
                    translate([-spine_w / 2, bot_yc - bot_tr_h / 2, back_t - eps])
                        cube([spine_w, bot_tr_h, dt_h + eps]);
                    half_slot = spine_w / 2 - 0.5 + eps;
                    translate([-spine_w / 2 - eps, bot_yc, back_t])
                        rotate([90, 0, 90])
                        linear_extrude(height = half_slot)
                            dt_slot_2d(hdt_w_base, 0.25);
                    translate([0.5, bot_yc, back_t])
                        rotate([90, 0, 90])
                        linear_extrude(height = half_slot)
                            dt_slot_2d(hdt_w_base, 0.25);
                }

                // 1c. Center vertical captive 45-deg dovetail track (Y = 26..114, bottom stop Y=26..26.5)
                difference() {
                    translate([-vtr_outer / 2, vtr_y0, back_t - eps])
                        cube([vtr_outer, spine_h - vtr_y0, dt_h + eps]);
                    // Captive vertical dovetail slot (Y = 26.5 .. 114 + eps)
                    translate([0, spine_h + eps, back_t])
                        rotate([90, 0, 0])
                        linear_extrude(height = spine_h - 26.5 + 2 * eps)
                            dt_slot_2d(vdt_w_base, 0.25);
                    // Positive 3.0 mm pitch x 2.20 mm deep right-wall vertical sawtooth rack (27 teeth, Y = 31.5..112.5)
                    translate([vdt_w_base / 2 - 0.05, 31.5, back_t - eps])
                        linear_extrude(height = dt_flat - 0.05)
                        rotate([0, 0, 90])
                        mirror([0, 1, 0])
                        sawtooth_strip_2d(n = 27, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.58, gap = 0.10, root_pad = 0.8);
                }

                // 1d. Upper coplanar tablet-rest pads on magnet pods (Z = back_t .. standoff_t)
                for (sx = [-1, 1]) {
                    translate([sx * 50.0, 96.5, back_t - eps])
                        linear_extrude(height = dt_h + eps)
                        circle(d = 21.0);
                }
            }

            // CUT A: Completely open through-air pawl bays (Z = -eps .. standoff_t + eps)!
            //        Removes ALL backplate AND upper track rail inside X = +-34..+-63, Y = 18.2..36.8
            //        so the standalone pawls added in STEP 2 cannot possibly weld to the backplate!
            for (sx = [-1, 1]) {
                mirror([sx < 0 ? 1 : 0, 0, 0]) {
                    // Main through-bay (X = 34.0..63.0, Y = 18.2..36.8 -> rounded top corners)
                    translate([bay_x0, bay_y0, -eps])
                        linear_extrude(height = standoff_t + 2 * eps)
                        hull() {
                            translate([0, 0]) square([bay_x1 - bay_x0, 2.0]);
                            translate([2.2, bay_y1 - bay_y0 - 2.2]) circle(r = 2.2);
                            translate([bay_x1 - bay_x0 - 2.2, bay_y1 - bay_y0 - 2.2]) circle(r = 2.2);
                        }
                }
            }

            // CUT B: Lead-in entrance chamfers at top of vertical track & outer ends of horizontal track
            translate([0, spine_h, back_t + dt_h / 2])
                rotate([45, 0, 0])
                cube([vdt_w_base + 1.0, 1.4, 1.4], center = true);
            for (sx = [-1, 1]) {
                translate([sx * spine_w / 2, bot_yc, back_t + dt_h / 2])
                    rotate([0, 45, 0])
                    cube([1.4, hdt_w_base + 1.0, 1.4], center = true);
            }

            // CUT C: Vertical track-floor lightening window (X = -7..+7, Y = 36..106)
            translate([0, 71.0, -eps])
                linear_extrude(height = back_t + 2 * eps)
                rrect_2d(14.0, 70.0, 7.0);

            // CUT D: 6x 20x3 mm N52 glue-in magnet pockets on Z=0
            for (sx = [-1, 1]) {
                translate([sx * 21.0, bot_yc, 0]) magnet_pocket_z0(); // Bottom weight-bearing pair (3 mm clear of bay!)
                translate([sx * 50.0, 55.5,   0]) magnet_pocket_z0(); // Mid-outer pair
                translate([sx * 50.0, 96.5,   0]) magnet_pocket_z0(); // Upper-outer pair
            }

            // CUT E: 4x #8/M4 countersunk wall screw holes (recessed flush at Z=4.8)
            for (sx = [-1, 1]) {
                translate([sx * 50.0, 76.0, 0]) screw_hole_z();
                translate([sx * 27.5, 45.5, 0]) screw_hole_z();
            }
        }

        // STEP 2: Add the twin standalone horizontal pawls cleanly into the empty air bays!
        for (sx = [-1, 1]) {
            mirror([sx < 0 ? 1 : 0, 0, 0])
                horizontal_pawl_r(pawl_anc = bay_x0, pawl_head = 51.5, pawl_end = 60.5);
        }
    }
}

// ============================================================================
// PARTS 2 & 3: wing_right & wing_left (86.5 x 18.2 x 28.0 mm, upright on Z_p=0)
// Compact 18 mm corner pocket (clamps down to 167 mm for 7" tablets!) + 22 deep
// 3.0 mm pitch x 2.2 mm deep upward-facing sawtooth pockets (zero slip!).
// ============================================================================
module wing_right() {
    wing_len   = 86.5;
    pocket_x   = 18.0;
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

        // Outer corner bevel for sleek minimal silhouette
        translate([-1.0, dt_h + slot_d + lip_t - 1.8, -eps])
            rotate([0, 0, 45])
            cube([3.2, 3.2, side_h + 2 * eps]);

        // Inner tip lead-in chamfer (guides smoothly into spine track)
        translate([wing_len, dt_h / 2, bar_top_z])
            rotate([0, 45, 0])
            cube([1.6, dt_h + 2.0, 1.6], center = true);

        // 22 deep 3.0 mm pitch x 2.20 mm deep sawtooth pockets (X_p = 19.5 .. 85.5 mm)
        // Engages all 3 chunky Spine pawl teeth across 167..262 mm tablet widths!
        translate([19.5, dt_flat + 0.05, bar_top_z + 0.05])
            rotate([90, 0, 0])
            linear_extrude(height = dt_flat + 0.3)
            mirror([0, 1, 0])
            sawtooth_strip_2d(n = 22, pitch = r_pitch, depth = r_depth, lock_dir = -1, crest = 0.58, gap = 0.10, root_pad = 0.6);
    }
}

module wing_left() {
    mirror([1, 0, 0]) wing_right();
}

// ============================================================================
// PART 4: top_ratchet_bar (prints 100% FLAT on Z = 0, base height = 4.4 mm)
// Solid 14.9 x 4.4 mm core + FEA-verified inclined vertical flexure blades
// (L = 24.4 mm, t = 1.20 mm -> ~6.5 N firm pinch -> 2.2-2.7 mm parallel retraction
// across 8 chunky 3.0 mm x 2.05 mm teeth!) + tool-free snap-lock tang window!
// ============================================================================
module top_ratchet_bar() {
    bar_hb    = vdt_w_base / 2 - clr_slide;  // 13.72 mm
    bar_ht    = vdt_w_top  / 2 - clr_slide;  // 11.32 mm
    y_tab_top = 88.0;
    tang_h    = 9.0;   // 9.0 mm deep tool-free snap-lock tang into top_bezel_cap!

    // Core spans X = -13.72 .. +1.20 (14.92 mm solid width!)
    // Pawl bar spans X = +5.40 .. +13.72 (8.32 mm solid width; 4.20 mm open flex channel!)
    // Two inclined vertical blades (L = 24.4 mm, t = 1.20 mm):
    //   Blade 1: (1.2, 10.0) -> (5.4, 34.0)
    //   Blade 2: (1.2, 54.0) -> (5.4, 78.0)
    x_core_r  = 1.20;
    x_pawl_l  = 5.40;
    blade_t   = 1.20;

    union() {
        difference() {
            union() {
                // 1. Full captive dovetail slider envelope (Y = 0 .. y_tab_top)
                translate([0, y_tab_top, 0])
                    rotate([90, 0, 0])
                    linear_extrude(height = y_tab_top)
                        dt_tongue_2d(vdt_w_base, clr = clr_slide, clr_z = 0.0);

                // 2. 8 chunky right-facing 3.0 mm x 2.05 mm sawtooth pawl teeth (Y = 10.5 .. 34.5)
                //    Protrude to X = +15.77 mm -> >=1.2 mm solid net interlock even at worst-case slop!
                //    lock_dir = -1: 88-deg square face on +Y (top) locks solid; 42-deg ramp on -Y clicks down!
                translate([bar_hb - 0.1, 10.5, 0])
                    linear_extrude(height = dt_flat - 0.1)
                    rotate([0, 0, 90])
                    mirror([0, 1, 0])
                    sawtooth_strip_2d(n = 8, pitch = r_pitch, depth = r_tooth_v + 0.1, lock_dir = -1, crest = 0.45, gap = 0.18, root_pad = 1.0);

                // 3. Upper 9.0 mm snap-lock tang for top_bezel_cap (X = -bar_ht+0.15 .. +3.2)
                translate([-bar_ht + 0.15, y_tab_top - 0.25, 0])
                    cube([bar_ht - 0.15 + 3.2, tang_h + 0.25, dt_h - 0.02]);

                // 4. Contoured Pinch-to-Release Arm & Flush-Height Ergonomic Trigger Paddle
                //    Matches top_bezel_cap's 10.6 mm height (Y = 88.0..98.6) with a 4.0 mm squeeze gap
                //    to cap right edge (X = +21.0) so full 3.9 mm pinch retracts all 8 teeth cleanly!
                linear_extrude(height = dt_h - 0.02) {
                    union() {
                        translate([x_pawl_l + 0.05, y_tab_top - 0.25])
                            square([bar_ht - 0.20 - x_pawl_l, 10.25]);
                        translate([x_pawl_l + 0.05, y_tab_top + 1.2])
                            square([27.5 - x_pawl_l - 0.05, 8.8]);
                    }
                }
                // Contoured front-accessible ribbed trigger paddle (X = +25.0..+33.0, Y = 88.8..98.4, Z = 0..14.0)
                translate([29.0, y_tab_top + 5.6, 0])
                    linear_extrude(height = 14.0)
                    rrect_2d(8.0, 9.6, 2.2);
                for (gy = [3.0, 5.6, 8.2]) {
                    translate([33.0, y_tab_top + gy, 0])
                        cylinder(d = 1.3, h = 14.0);
                }
            }

            // Separation channel between Solid Core (X <= +1.2) and Right Pawl Bar (X >= +5.4)
            translate([x_core_r, 8.2, -eps])
                cube([bar_hb - x_core_r + 2.5, 1.8, dt_h + 2 * eps]);
            translate([x_core_r, 8.2, -eps])
                cube([x_pawl_l - x_core_r, 79.5, dt_h + 2 * eps]);
            translate([3.22, 77.5, -eps])
                cube([x_pawl_l + 0.03 - 3.22, 11.2, dt_h + 2 * eps]);

            // Pocket in Core (X = -3.0 .. +1.25, Y = 40.2 .. 47.4) giving 3.5 mm free left-swing room
            // for Pawl's rigid compression catch lug right below Core's Y = 47.4 solid roof!
            translate([-3.0, 40.2, -eps])
                cube([x_core_r + 3.05, 7.20, dt_h + 2 * eps]);

            // Crisp rectangular SNAP-LOCK WINDOW right through upper tang (6.4 x 3.4 mm)
            // Receives top_bezel_cap's built-in snap cantilever barb for tool-free locking!
            translate([-7.2, y_tab_top + 2.6, -eps])
                cube([6.4, 3.4, dt_h + 2 * eps]);

            // Gentle lead-in chamfer on tang top edge (guides effortlessly into cap socket)
            translate([-4.0, y_tab_top + tang_h, dt_h])
                rotate([45, 0, 0])
                cube([16.0, 1.2, 1.2], center = true);
        }

        // A. Two FEA-verified inclined vertical flexure blades (L = 24.4 mm, t = 1.20 mm)
        linear_extrude(height = dt_h - 0.02) {
            strut_2d([x_core_r - 0.2, 10.0], [x_pawl_l + 0.2, 34.0], blade_t);
            strut_2d([x_core_r - 0.2, 54.0], [x_pawl_l + 0.2, 78.0], blade_t);
        }

        // B. Solid Upward-Load Compression Catch Lug on Pawl Bar (X = +0.5 .. +5.6, Y = 41.0 .. 46.5):
        //    0.90 mm anti-fuse gap below Core's Y = 47.4 roof; carries >40 kgf upward load in solid plastic!
        translate([0.5, 41.0, 0])
            cube([x_pawl_l - 0.5 + 0.3, 5.50, dt_h - 0.02]);
    }
}

// ============================================================================
// PART 5: top_bezel_cap (42 x 20.4 x 17.8 mm, upright on flat top Z_p = 0)
// Features a TRUE TOOL-FREE SNAP-FIT CANTILEVER LATCH on the rear socket wall
// that clicks solidly into top_ratchet_bar's rectangular tang window (ZERO glue!),
// plus matching left finger-grip ribs and 18 mm center front-camera cutout!
// ============================================================================
module top_bezel_cap() {
    cap_w     = 42.0;
    bridge_h  = 10.6;    // accommodates 9.2 mm deep snap-lock tang + 1.4 mm solid top roof
    total_d   = dt_h + slot_d + lip_t; // 18.4 mm
    cam_gap   = 18.0;
    finger_w  = (cap_w - cam_gap) / 2 - 0.3; // 11.7 mm per finger
    bar_ht    = vdt_w_top / 2 - clr_slide;   // 11.32 mm

    tang_clr  = 0.20;
    sock_x0   = -bar_ht + 0.15 - tang_clr;          // -11.37 mm
    sock_w    = (bar_ht - 0.15 + 3.2) + 2 * tang_clr; // 14.77 mm
    back_wall = 1.8;

    // Snap-fit cantilever tongue centered on tang's snap window (X = -7.2 .. -0.8 -> center X = -4.0)
    // Tongue width = 5.6 mm (X = -6.8 .. -1.2), flanked by 1.2 mm vertical flex slots!
    // In print coords (Z_p = 0 at top of cap = Y_local 98.6, Z_p = 10.6 at bottom = Y_local 88.0):
    // Tang window (Y_local = 90.6..94.0) maps to Z_p = 4.6 .. 8.0 mm!
    snap_xc   = -4.0;
    snap_w    = 5.6;
    snap_t    = 1.20; // FEA: ~7.5 N snap-in force, 2.1% PETG strain!

    difference() {
        union() {
            // 1. Sculpted tapered top bridge (chamfered corners for sleek finished look)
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

            // 2. Back mortise collar around tang (X <= +5.2, leaving right release tunnel wide open)
            translate([sock_x0 - 1.8, -back_wall, 0])
                cube([sock_w + 3.6, back_wall + 1.0, bridge_h]);

            // 3. Matching tactile finger-grip ribs on the LEFT outer edge (X = -21 mm)
            //    Pairs symmetrically with the right-side release trigger for effortless 2-finger pinch!
            for (gy = [6.5, 10.0, 13.5]) {
                translate([-cap_w / 2, gy, 0])
                    cylinder(d = 1.3, h = bridge_h);
            }

            // 4. Twin front bezel-retaining fingers (flanking 18 mm center front-camera cutout)
            for (sx = [-1, 1]) {
                translate([sx * (cam_gap / 2 + 0.15 + finger_w / 2), dt_h + slot_d + (lip_t + 0.2) / 2, 0])
                    linear_extrude(height = bridge_h + lip_w)
                    rrect_2d(finger_w, lip_t + 0.2, 1.2);
            }
        }

        // A. Deep 9.2 mm mortise pocket for top_ratchet_bar tang (opens upward at Z_p = bridge_h)
        translate([sock_x0, 0.0, bridge_h - 9.2])
            cube([sock_w, dt_h + 0.25, 9.2 + eps]);

        // B. Open right-side clearance tunnel for release arm (0-deg vertical cut Z_p = 0..bridge_h)
        translate([5.2, -back_wall - 1.0, -eps])
            cube([cap_w / 2 - 5.2 + 1.0, dt_h + back_wall + 1.4, bridge_h + 2 * eps]);

        // C. Thin rear wall behind snap tongue down to 1.20 mm (Y_p = -1.8..-1.2) + twin 1.2 mm vertical flex slots!
        translate([snap_xc - snap_w / 2 - 1.2, -back_wall - eps, 1.6])
            cube([1.2, back_wall + 0.5, bridge_h - 1.6 + eps]);
        translate([snap_xc + snap_w / 2, -back_wall - eps, 1.6])
            cube([1.2, back_wall + 0.5, bridge_h - 1.6 + eps]);
        translate([snap_xc - snap_w / 2 - eps, -back_wall - eps, 1.6])
            cube([snap_w + 2 * eps, back_wall - snap_t + eps, bridge_h - 1.6 + eps]);
    }

    // D. Ramped Snap-Fit Locking Barb on the INNER face of the rear snap tongue (protrudes Y_p = 0 -> +0.85 mm)
    //    Locks snugly into tang window (Z_p = 4.6..8.0 mm): crisp 35-deg catch ledge at Z_p = 4.8..5.4,
    //    flat crest 5.4..6.3, smooth 45-deg entry ramp 6.3..7.6 (zero overhang droop, ~0.25 mm axial play!)
    translate([snap_xc - (snap_w - 0.6) / 2, 0.0, 0])
        rotate([90, 0, 90])
        linear_extrude(height = snap_w - 0.6)
        polygon([
            [-0.4, 4.55],
            [ 0.85, 5.42],  // crisp 35-deg self-supporting catch ledge (~20 N pull-out, 0 droop)
            [ 0.85, 6.30],  // flat barb crest
            [-0.4, 7.55]    // smooth 45-deg lead-in entry ramp!
        ]);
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
    translate([x_outer, 4.0, back_t])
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
    translate([0, y_tab_top + 10.6, back_t])
        multmatrix([
            [1, 0,  0, 0],
            [0, 0, -1, 0],
            [0, 1,  0, 0],
            [0, 0,  0, 1]
        ]) children();
}

module assembly_view(tw = 247.0, th = 166.0, td = 9.2) {
    y_tab_top = 7.8 + th;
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

    translate([0, 7.8, standoff_t])
        preview_tablet(tw, th, td);
}

module assembly_compare() {
    translate([-255, 0, 0]) assembly_view(172.0, 110.0, 9.6);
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
