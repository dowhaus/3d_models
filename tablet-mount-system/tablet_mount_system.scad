// Universal Minimal Tablet Mount System (Fridge Magnets + Wall Screws)
// Designed for Bambu Lab P2S (256 x 256 mm bed, 0.4 mm nozzle, 0.20 mm layers)
// Material: PETG (recommended) or PLA; 3 walls, 20% gyroid infill, ZERO supports.
//
// Supports 3 mount styles on separate Bambu Studio plates:
//   Plate 1: Universal 4-Piece Edge-Clip System (fits any 7"-10" bare tablet)
//   Plate 2: Adjustable Linked Crossbar Mount (172-264 W x 104-172 H mm, zero fridge drift)
//   Plate 3: Per-Tablet Cradle - Amazon Fire HD 10 (11th / 13th Gen, 247 x 166 mm)
//   Plate 4: Per-Tablet Cradle - Amazon Fire HD 8 (10th / 12th Gen, 202 x 137.3 mm)
//   Plate 5: Per-Tablet Cradle - Generic 10" Android (244 x 162 mm)
//   Plate 6: Per-Tablet Cradle - Generic 7" Android (188 x 118 mm)
//
// Hardware (dual-mount on every style):
//   - Fridge mount: 20 x 3 mm neodymium disc magnets (glue-in back pockets)
//   - Wall mount:   #8 / M4 countersunk wood/drywall screws (recessed behind tablet)
//   - Tablet fit:   Bare tablets 7.5-10.5 mm thick with quick top slide-lock removal

/* [Part Selection] */
part = "assembly_all";
// Options:
//   assembly_all, assembly_clips, assembly_crossbar, assembly_fire_hd_10,
//   clip_bottom, clip_side, clip_top_base, top_latch_univ,
//   crossbar_spine, crossbar_carrier, crossbar_wing_l, crossbar_wing_r,
//   crossbar_latch, crossbar_pins,
//   fire_hd_10_backplate, fire_hd_10_wing_l, fire_hd_10_wing_r, fire_hd_10_latch,
//   fire_hd_8_backplate,  fire_hd_8_wing_l,  fire_hd_8_wing_r,  fire_hd_8_latch,
//   generic_10_backplate, generic_10_wing_l, generic_10_wing_r, generic_10_latch,
//   generic_7_backplate,  generic_7_wing_l,  generic_7_wing_r,  generic_7_latch,
//   cradle_pins

/* [Hardware & Fit Tolerances (mm)] */
mag_d        = 20.35;  // 20.0 mm magnet + 0.35 mm glue-in clearance
mag_h        = 3.25;   // 3.0 mm magnet + 0.25 mm headroom for flush seating
mag_chamfer  = 0.6;    // entrance chamfer at Z=0 to eliminate elephant's foot
screw_d      = 4.6;    // #8 / M4 shank clearance
screw_cs_d   = 9.2;    // countersink head outer diameter
screw_cs_h   = 2.8;    // countersink depth

back_t       = 4.8;    // base backplate thickness (1.55 mm solid roof over magnets)
dt_h         = 3.8;    // dovetail track height (tablet back rests at back_t + dt_h = 8.6 mm)
standoff_t   = back_t + dt_h; // 8.6 mm uniform tablet-back plane across all parts

wall         = 3.8;    // cradle bottom/side wall thickness
lip_w        = 7.2;    // front retaining bezel lip width
lip_t        = 3.0;    // front retaining lip thickness
slot_d_univ  = 11.0;   // universal slot depth for 7.5-10.5 mm bare tablets

/* [Dovetail Profile (45-deg, 100% Support-Free)] */
dt_w_base    = 18.0;   // slot width at bottom (z = 0..dt_flat)
dt_flat      = 1.8;    // wide vertical land (1.65 mm solid bed contact on wings!)
dt_slope     = 2.0;    // 45-deg taper height (dt_flat + dt_slope == dt_h)
dt_w_top     = dt_w_base - 2 * dt_slope; // 14.0 mm mouth width
dt_rail_w    = 4.0;    // outer rail wall thickness (total track width = 26.0 mm)

clr_slide    = 0.35;   // smooth thumb-slide clearance for top latch
clr_snug     = 0.22;   // snug structural fit clearance for corner wings

/* [Locking Pins (mm)] */
pin_wing_d   = 4.0;
pin_wing_hd  = 4.4;    // hole diameter
pin_seam_d   = 4.6;
pin_seam_hd  = 5.0;    // seam hole diameter

/* [Per-Tablet Preset Dimensions (Internal Cavity W, H, D in mm)] */
// Edit these to customize for any other tablet size!
t_f10_w = 248.4; t_f10_h = 167.2; t_f10_d = 10.4; // Fire HD 10 (11th/13th gen: 247 x 166 x 9.2)
t_f8_w  = 203.4; t_f8_h  = 138.6; t_f8_d  = 10.8; // Fire HD 8  (10th/12th gen: 202 x 137.3 x 9.7)
t_g10_w = 246.0; t_g10_h = 164.0; t_g10_d = 10.8; // Generic 10" Android (~244 x 162 x 8-10)
t_g7_w  = 190.0; t_g7_h  = 120.5; t_g7_d  = 11.0; // Generic 7"  Android (~188 x 118 x 8.5-10.2)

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

// Side-printed magnet pocket (extruded along +Z, circle in XY with truncated 45-deg teardrop crown in +Y)
// Avoids circular roof droop when clip is printed on its side!
module teardrop_circle_2d(d, bridge_w = 6.0) {
    r  = d / 2;
    xt = r * 0.70710678;
    xb = min(xt, bridge_w / 2);
    yb = xt + (xt - xb);
    hull() {
        circle(r = r);
        translate([0, yb - 0.2])
            square([2 * xb, 0.4], center = true);
    }
}

module magnet_pocket_side_x0() {
    rotate([0, 90, 0])
    union() {
        translate([0, 0, -eps])
            linear_extrude(height = mag_h + eps)
                rotate([0, 0, 90]) teardrop_circle_2d(mag_d, bridge_w = 6.5);
        // Smooth circular entrance chamfer at X=0 (eliminates elephant's foot cleanly)
        translate([0, 0, -eps])
            cylinder(d1 = mag_d + 2 * mag_chamfer, d2 = mag_d - 0.4, h = mag_chamfer + 0.25);
    }
}

// Countersunk #8/M4 screw hole through back_t (opens flush at Z = back_t, clearance above if thicker)
module screw_hole_z(total_h = back_t, cs_z = back_t) {
    translate([0, 0, -eps]) {
        cylinder(d = screw_d, h = total_h + 2 * eps);
        translate([0, 0, cs_z - screw_cs_h])
            cylinder(d1 = screw_d, d2 = screw_cs_d, h = screw_cs_h + eps);
        if (total_h > cs_z) {
            translate([0, 0, cs_z - eps])
                cylinder(d = screw_cs_d + 0.4, h = total_h - cs_z + 2 * eps);
        }
    }
}

// Side-printed screw hole (for Plate 1 clips printed on side; +Z_print is clip width)
module screw_hole_side_x0(total_x = standoff_t, cs_x = back_t) {
    rotate([0, 90, 0])
    union() {
        translate([0, 0, -eps])
            linear_extrude(height = total_x + 2 * eps)
                rotate([0, 0, 90]) teardrop_circle_2d(screw_d, bridge_w = 2.0);
        // Tapered countersink overlaps cleanly without tangent seam
        translate([0, 0, cs_x - screw_cs_h - 0.15])
            cylinder(d1 = screw_d - 0.25, d2 = screw_cs_d + 0.25, h = screw_cs_h + 0.30);
        if (total_x > cs_x) {
            translate([0, 0, cs_x - 0.15])
                linear_extrude(height = total_x - cs_x + 0.15 + eps)
                    rotate([0, 0, 90]) teardrop_circle_2d(screw_cs_d + 0.5, bridge_w = 3.5);
        }
    }
}

// 2D Female Dovetail Slot Cross-Section (X = width centered at 0, Y = Z-height 0..dt_h)
module dt_slot_2d(expand_y = 0.2) {
    hb = dt_w_base / 2;
    ht = dt_w_top / 2;
    polygon([
        [-hb, -expand_y],
        [ hb, -expand_y],
        [ hb,  dt_flat],
        [ ht,  dt_h + expand_y],
        [-ht,  dt_h + expand_y],
        [-hb,  dt_flat]
    ]);
}

// 2D Male Dovetail Tongue Cross-Section (X = width centered at 0, Y = Z-height clr_z..dt_h)
module dt_tongue_2d(clr = clr_snug, clr_z = 0.15) {
    hb = dt_w_base / 2 - clr;
    ht = dt_w_top / 2 - clr;
    polygon([
        [-hb, clr_z],
        [ hb, clr_z],
        [ hb, dt_flat],
        [ ht, dt_h],
        [-ht, dt_h],
        [-hb, dt_flat]
    ]);
}

// Cleanly oriented Female Dovetail Track along +Y (y = 0..len), sitting on Z = z0..z0+dt_h
module dt_track_y(len, z0 = back_t, outer_w = dt_w_base + 2 * dt_rail_w, closed_bot = 3.5, detent_ys = []) {
    difference() {
        translate([-outer_w / 2, 0, z0 - eps])
            cube([outer_w, len, dt_h + eps]);
        // Slot extruded along +Y using rotate([90, 0, 0]) from y = len + eps back to y = closed_bot
        slot_len = len - closed_bot + 2 * eps;
        translate([0, len + eps, z0])
            rotate([90, 0, 0])
            linear_extrude(height = slot_len)
                dt_slot_2d(0.25);
        // V-notches on both inner walls for Top Latch spring detents
        for (dy = detent_ys) {
            for (sx = [-1, 1]) {
                translate([sx * (dt_w_base / 2 - 0.1), dy, z0 + (dt_flat + 0.8) / 2])
                    rotate([0, 0, 45])
                    cube([1.6, 1.6, dt_flat + 0.8 + eps], center = true);
            }
        }
    }
}

// Cleanly oriented Female Dovetail Track along X (x = -len/2..+len/2), centered at Y = yc, Z = z0..z0+dt_h
module dt_track_x(len, yc, z0 = back_t, outer_h = dt_w_base + 2 * dt_rail_w, center_stop = 0) {
    difference() {
        translate([-len / 2, yc - outer_h / 2, z0 - eps])
            cube([len, outer_h, dt_h + eps]);
        if (center_stop <= 0) {
            // Open full-length horizontal slot
            translate([-len / 2 - eps, yc, z0])
                rotate([90, 0, 90])
                linear_extrude(height = len + 2 * eps)
                    dt_slot_2d(0.25);
        } else {
            // Two symmetric slots meeting a solid center stop rib of width center_stop
            half_slot = len / 2 - center_stop / 2 + eps;
            translate([-len / 2 - eps, yc, z0])
                rotate([90, 0, 90])
                linear_extrude(height = half_slot)
                    dt_slot_2d(0.25);
            translate([center_stop / 2, yc, z0])
                rotate([90, 0, 90])
                linear_extrude(height = half_slot)
                    dt_slot_2d(0.25);
        }
    }
}

// ============================================================================
// SHARED COMPONENT: Quick-Release Top Slide-Lock Latch
// Prints UPRIGHT on its flat top bridge (Z=0) -> 0 deg overhangs, ZERO supports!
// Features: 18 mm center front-camera cutout, twin spring detent arms, thumb ridge.
// ============================================================================
module top_latch_clean(slot_d = slot_d_univ) {
    latch_w     = 48.0;
    bridge_t    = 4.0;
    tongue_len  = 35.0;
    total_d     = dt_h + slot_d + lip_t;
    cam_gap     = 18.0;
    lip_h       = lip_w;

    difference() {
        union() {
            // 1. Flat top bridge (Z = 0..bridge_t, sits flat on print bed)
            linear_extrude(height = bridge_t)
                translate([0, total_d / 2])
                rrect_2d(latch_w, total_d, 2.2);

            // 2. Thumb grip ridge (45-deg self-supporting taper)
            translate([0, total_d - 0.6, 0])
                hull() {
                    translate([0, 2.4, 0])
                        linear_extrude(height = 1.6)
                        rrect_2d(24.0, 2.6, 1.0);
                    translate([0, 0, bridge_t - 0.2])
                        linear_extrude(height = 0.2)
                        rrect_2d(26.0, 1.0, 0.4);
                }

            // 3. Twin front bezel-retaining fingers (18 mm center camera clearance)
            // Slightly proud (0.2 mm) at front face so zero coplanar seam with bridge rounded corners
            finger_w = (latch_w - cam_gap) / 2 - 0.4;
            for (sx = [-1, 1]) {
                translate([sx * (cam_gap / 2 + 0.2 + finger_w / 2), dt_h + slot_d + (lip_t + 0.2) / 2, 0])
                    linear_extrude(height = bridge_t + lip_h)
                    rrect_2d(finger_w, lip_t + 0.2, 1.2);
            }

            // 4. Vertical male dovetail slider tongue
            translate([0, 0, bridge_t - eps])
                linear_extrude(height = tongue_len + eps)
                dt_tongue_2d(clr = clr_slide, clr_z = 0.20);

            // 5. Self-supporting 45-deg diamond detent nubs at Z_p = 28.0 mm (0 flat overhang!)
            for (sx = [-1, 1]) {
                translate([sx * (dt_w_base / 2 - clr_slide), 0.90, 28.0])
                    hull() {
                        cube([0.2, 1.0, 3.6], center = true);
                        translate([sx * 0.75, 0, 0])
                            cube([0.2, 1.0, 1.6], center = true);
                    }
            }
        }

        // Symmetrical spring-flex beam relief slots (cantilever anchored at Z_p=13, free at Z_p=33.5)
        // Cut extends cleanly to the tip of the tongue (Z_p=40) so zero floating plastic remains!
        for (sx = [-1, 1]) {
            x_inner = sx > 0 ? 4.3 : -5.7;
            translate([x_inner, -eps, 13.0])
                cube([1.4, dt_h + 2 * eps, 28.0]);
            x_exit = sx > 0 ? 4.1 : -(dt_w_base / 2 + 1.0);
            w_exit = dt_w_base / 2 - 4.1 + 1.0;
            translate([x_exit, -eps, 33.4])
                cube([w_exit, dt_h + 2 * eps, 8.0]);
        }
    }
}

// ============================================================================
// SHARED COMPONENT: L-Corner Pocket + Horizontal Dovetail Wing
// Prints UPRIGHT on bottom edge (Z_p = 0) -> 0 deg overhangs, continuous-fiber strength!
//
// Print coordinate frame (right wing, mirror([1,0,0]) for left wing):
//   X_p: 0 (outer side corner wall) .. wing_len (inner dovetail bar tip)
//   Y_p: 0 (back of dovetail, mates at Z=back_t) .. dt_h + slot_d + lip_t (front lip face)
//   Z_p: 0 (bottom edge on print bed, = Y=3.6 on backplate) .. side_h (top of side ear)
// ============================================================================
module corner_wing_r(wing_len, slot_d = slot_d_univ, pin_xs = []) {
    pocket_x  = 24.0;    // wraps 24 mm along bottom edge
    side_h    = 28.0;    // rises 24.2 mm above tablet bottom edge (below all buttons/USB)
    bot_lip_h = wall + lip_w; // 11.0 mm
    side_lip_w = wall + lip_w; // 11.0 mm
    cham = 2.8;

    difference() {
        union() {
            // 1. Horizontal male dovetail bar running cleanly from X_p = 0..wing_len
            // Shifted down by -clr_snug so the bottom flat face sits DEAD FLUSH at Z_p = 0.00 mm
            // on the print bed across the entire wing length (zero floating regions!).
            // rotate([0, 90, 0]) maps 2D (x, y) + extrude z -> (z, y, -x)
            translate([0, 0, dt_w_base / 2 - clr_snug])
                rotate([0, 90, 0])
                linear_extrude(height = wing_len)
                    dt_tongue_2d(clr = clr_snug, clr_z = 0.15);

            // 2. Corner pocket base (bottom shelf, sits flat at Z_p = 0..wall)
            translate([0, dt_h - 1.2, 0])
                cube([pocket_x, slot_d + lip_t + 1.2, wall]);

            // 3. Outer side wall (X_p = 0..wall, Z_p = 0..side_h)
            translate([0, dt_h - 1.2, 0])
                cube([wall, slot_d + lip_t + 1.2, side_h]);

            // 4. Unified sleek L-shaped front retaining lip with clean 45-deg beveled tips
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

        // Pin holes through dovetail bar (at X_p measured from outer edge)
        for (px = pin_xs) {
            translate([px, -eps, dt_w_base / 2])
                rotate([-90, 0, 0])
                cylinder(d = pin_wing_hd, h = dt_h + 2 * eps);
        }
    }
}

module corner_wing_l(wing_len, slot_d = slot_d_univ, pin_xs = []) {
    mirror([1, 0, 0])
        corner_wing_r(wing_len, slot_d, pin_xs);
}

// ============================================================================
// SHARED COMPONENT: Horizontal-Printed Shear-Strong Locking Pins
// Flat-bottomed D-profile slices BOTH head and shaft flush to Z=0.00 mm so
// the entire pin rests solidly on the bed (zero floating cantilever, max shear strength!).
// ============================================================================
module lock_pin_flat(shaft_d = pin_wing_d, shaft_l = 7.4, head_d = 6.6, head_h = 1.0) {
    r_head   = head_d / 2;
    r_shaft  = shaft_d / 2;
    // Slice flat at z_axis = r_shaft - 0.55 so head, full shaft, AND tip all sit flat at Z=0!
    z_axis   = r_shaft - 0.55;
    r_tip    = z_axis + 0.12; // sliced cleanly at Z=0.00 mm (zero tangent pinch)
    tot_l    = head_h + shaft_l;

    translate([0, 0, z_axis])
    difference() {
        rotate([0, 90, 0])
            rotate_extrude()
            polygon([
                [0,       0],
                [r_head,  0],
                [r_head,  head_h],
                [r_shaft, head_h],
                [r_shaft, tot_l - 0.7],
                [r_tip,   tot_l],
                [0,       tot_l]
            ]);
        // Flat bottom plane at Z=0 across entire head + shaft + tip
        translate([-1, -head_d, -z_axis - 5])
            cube([tot_l + 2, 2 * head_d, 5]);
    }
}

module pin_set_cradle() {
    // 2 active + 1 spare wing-lock pins
    for (i = [0:2]) {
        translate([0, i * 11.0, 0])
            lock_pin_flat(pin_wing_d, 7.4, 6.6, 1.0);
    }
}

module pin_set_crossbar() {
    // 4 wing pins (2 active + 2 spares) + 4 seam pins (flush inside back_t = 4.8 mm)
    for (i = [0:3]) {
        translate([0, i * 11.0, 0])
            lock_pin_flat(pin_wing_d, 7.4, 6.6, 1.0);
    }
    for (i = [0:3]) {
        translate([16.0, i * 11.0, 0])
            lock_pin_flat(pin_seam_d, 3.7, 7.0, 0.9);
    }
}

// ============================================================================
// PLATE 1: Universal 4-Piece Edge-Clip System
// All clips maintain the exact same 8.4 mm tablet-back standoff plane!
// ============================================================================

// Universal J-Cleat printed ON ITS SIDE (J cross-section flat on Z=0 print bed!)
// Print coordinates:
//   X = wall-to-front depth (0 = fridge/wall, standoff_t = tablet back, standoff_t+slot_d+lip_t = front)
//   Y = cleat height (0 = bottom/outer wall, h = top of backplate)
//   Z = cleat width (extruded vertically from print bed: 0..w)
module universal_j_clip(w = 66.0, h = 36.0, slot_d = slot_d_univ, mag_zs = [14.0, 52.0], screw_zs = [33.0]) {
    total_x = standoff_t + slot_d + lip_t;
    y_center = wall + (h - wall) / 2; // 19.9 mm

    difference() {
        // Extrude J-profile vertically along Z (0 deg overhang, max strength!)
        linear_extrude(height = w) {
            union() {
                // Backplate (X = 0..standoff_t, Y = 0..h)
                translate([standoff_t / 2, h / 2])
                    rrect_2d(standoff_t, h, 1.5);
                // Bottom/side support wall (X = 0..total_x, Y = 0..wall)
                translate([total_x / 2, wall / 2])
                    rrect_2d(total_x, wall, 1.2);
                // Front retaining lip (X = standoff_t+slot_d .. total_x, Y = 0 .. wall+lip_w)
                translate([standoff_t + slot_d + lip_t / 2, (wall + lip_w) / 2])
                    rrect_2d(lip_t, wall + lip_w, 1.2);
            }
        }

        // Magnet pockets opening on X=0 (fridge face)
        for (mz = mag_zs) {
            translate([0, y_center, mz])
                magnet_pocket_side_x0();
        }

        // Countersunk #8/M4 screw holes (recessed at back_t so head is 3.6 mm behind tablet)
        for (sz = screw_zs) {
            translate([0, y_center, sz])
                screw_hole_side_x0(standoff_t, back_t);
        }
    }
}

module clip_bottom() {
    universal_j_clip(w = 66.0, h = 36.0, slot_d = slot_d_univ, mag_zs = [14.0, 52.0], screw_zs = [33.0]);
}

module clip_side() {
    universal_j_clip(w = 42.0, h = 34.0, slot_d = slot_d_univ, mag_zs = [14.5], screw_zs = [33.5]);
}

// Top Slide-Lock Base for Plate 1 (prints FLAT on Z=0)
module clip_top_base() {
    w = 66.0;
    h = 46.0;
    difference() {
        union() {
            // Flat backplate
            translate([0, h / 2, 0])
                linear_extrude(height = back_t)
                rrect_2d(w, h, 3.0);

            // Centered vertical dovetail track (Y = 0..46, slot Y = 4..46)
            dt_track_y(len = h, z0 = back_t, closed_bot = 4.0, detent_ys = [18.0, 31.0]);

            // Raised tablet-rest pads flanking the track (so tablet back rests evenly at Z=8.4)
            for (sx = [-1, 1]) {
                translate([sx * 24.0, h / 2, back_t - eps])
                    linear_extrude(height = dt_h + eps)
                    rrect_2d(14.0, h - 8.0, 2.5);
            }
        }

        // 2x 20x3 mm magnet pockets on Z=0
        for (sx = [-1, 1]) {
            translate([sx * 19.5, h / 2, 0])
                magnet_pocket_z0();
        }

        // Centered #8/M4 countersunk screw hole inside track floor (hidden once latch slides in!)
        translate([0, h / 2, 0])
            screw_hole_z(back_t, back_t);
    }
}

// ============================================================================
// PLATE 2: Adjustable Linked Crossbar Mount
// Width: 172 - 264 mm | Height: 104 - 172 mm | Bare tablets 7.5 - 10.5 mm
// ============================================================================

// Coplanar vertical dovetail channel parameters (in Z = 0..back_t = 0..4.8 mm)
cb_chan_base = 32.0;   // width at Z = 0..1.4 (X = +-16.0)
cb_chan_flat = 1.4;
cb_chan_top  = cb_chan_base - 2 * (back_t - cb_chan_flat); // 25.2 mm at Z = 4.8 (X = +-12.6)
cb_seam_x    = (cb_chan_base / 2 + cb_chan_top / 2) / 2;   // 14.3 mm (exact seam center!)

module cb_channel_2d(clr = 0.0) {
    hb = cb_chan_base / 2 - clr;
    ht = cb_chan_top / 2 - clr;
    polygon([
        [-hb, -0.1],
        [ hb, -0.1],
        [ hb,  cb_chan_flat],
        [ ht,  back_t + 0.1],
        [-ht,  back_t + 0.1],
        [-hb,  cb_chan_flat]
    ]);
}

module crossbar_spine() {
    spine_w  = 152.0;
    spine_h  = 114.0;
    bot_yc   = 12.6;   // bottom dovetail track center (slot spans Y = 3.6..21.6)
    bot_tr_h = dt_w_base + 2 * 3.6; // 25.2 mm (Y = 0..25.2)

    difference() {
        union() {
            // 1. Bottom horizontal bar (Y = 0..48)
            translate([0, 24.0, 0])
                linear_extrude(height = back_t)
                rrect_2d(spine_w, 48.0, 3.0);

            // 2. Twin central vertical guide rails flanking the coplanar channel (Y = 25..114)
            for (sx = [-1, 1]) {
                translate([sx * 20.0, 69.5, 0])
                    linear_extrude(height = back_t)
                    rrect_2d(16.0, 89.0, 2.0);
            }

            // 3. Twin outer magnet/screw towers (X = +-38..+-70, Y = 25..104)
            for (sx = [-1, 1]) {
                translate([sx * 54.0, 64.5, 0])
                    linear_extrude(height = back_t)
                    rrect_2d(32.0, 79.0, 3.0);
                // Connecting bridge at upper half (Y = 76..102)
                translate([sx * 33.0, 89.0, 0])
                    linear_extrude(height = back_t)
                    square([22.0, 26.0], center = true);
                // Connecting bridge at lower half (Y = 25..48) already covered by bottom bar
            }

            // 4. Bottom horizontal 45-deg dovetail track (open full width X = -76..+76)
            dt_track_x(len = spine_w, yc = bot_yc, z0 = back_t, outer_h = bot_tr_h, center_stop = 0);

            // 5. Raised Z = back_t..standoff_t tablet-rest pads on upper magnet towers
            for (sx = [-1, 1]) {
                translate([sx * 54.0, 90.0, back_t - eps])
                    linear_extrude(height = dt_h + eps)
                    rrect_2d(26.0, 22.0, 3.0);
            }
        }

        // Cut coplanar vertical female channel (Y = 25.6..spine_h + eps, Z = 0..back_t)
        translate([0, spine_h + eps, 0])
            rotate([90, 0, 0])
            linear_extrude(height = spine_h - 25.6 + 2 * eps)
                cb_channel_2d(clr = 0.0);

        // Seam-lock half-holes along vertical channel (every 6 mm: Y = 34..106)
        for (py = [34:6:106]) {
            for (sx = [-1, 1]) {
                translate([sx * cb_seam_x, py, -eps]) {
                    cylinder(d = pin_seam_hd, h = back_t + 2 * eps);
                    // Rear counterbore for pin head at Z=0
                    cylinder(d = 7.4, h = 1.1 + eps);
                }
            }
        }

        // Horizontal width-lock pin holes along bottom dovetail track
        for (sx = [-1, 1]) {
            for (px = [20:8:68]) {
                translate([sx * px, bot_yc, -eps]) {
                    cylinder(d = pin_wing_hd, h = back_t + 2 * eps);
                    cylinder(d = 7.2, h = 1.2 + eps);
                }
            }
        }

        // 4x 20x3 mm magnet pockets on Z=0
        for (sx = [-1, 1]) {
            translate([sx * 54.0, 39.0, 0]) magnet_pocket_z0();
            translate([sx * 54.0, 90.0, 0]) magnet_pocket_z0();
        }

        // 4x #8/M4 countersunk wall screw holes
        for (sx = [-1, 1]) {
            translate([sx * 54.0, 64.5, 0]) screw_hole_z(back_t, back_t);
            translate([sx * 34.5, 39.0, 0]) screw_hole_z(back_t, back_t);
        }
    }
}

module crossbar_carrier() {
    carrier_len = 94.0;
    track_len   = 44.0;
    stem_clr    = 0.25;
    top_w       = cb_chan_top - 2 * stem_clr; // 24.7 mm

    difference() {
        union() {
            // Coplanar male dovetail stem (Y = 0..carrier_len, Z = 0..back_t)
            translate([0, carrier_len, 0])
                rotate([90, 0, 0])
                linear_extrude(height = carrier_len)
                    intersection() {
                        cb_channel_2d(clr = stem_clr);
                        translate([-20, 0]) square([40, back_t]);
                    }

            // Built-in standard Top Latch vertical dovetail track on upper 44 mm (Y = 50..94)
            // Outer width matches stem top width (24.7 mm) -> 0 deg overhang!
            translate([0, carrier_len - track_len, 0])
                dt_track_y(
                    len = track_len,
                    z0 = back_t,
                    outer_w = top_w,
                    closed_bot = 3.5,
                    // Fine 2.5 mm micro-detents in locked zone + open detent at 31
                    detent_ys = [15.5, 18.0, 20.5, 23.0, 31.0]
                );
        }

        // Matching seam-lock half-holes along carrier stem (every 6 mm: Y = 8..80)
        for (py = [8:6:80]) {
            for (sx = [-1, 1]) {
                translate([sx * cb_seam_x, py, -eps]) {
                    cylinder(d = pin_seam_hd, h = back_t + 2 * eps);
                    cylinder(d = 7.4, h = 1.1 + eps);
                }
            }
        }
    }
}

module crossbar_wing_r() {
    // 90 mm long wing with 8 mm spaced pin holes (gives 172..264 mm width range)
    corner_wing_r(wing_len = 90.0, slot_d = slot_d_univ, pin_xs = [34, 42, 50, 58, 66, 74, 82]);
}

module crossbar_wing_l() {
    mirror([1, 0, 0]) crossbar_wing_r();
}

// ============================================================================
// PLATES 3-6: Per-Tablet Dedicated Parametric Cradles
// Open skeletonized H-frame backplate + twin dovetail L-corner wings + Top Latch
// ============================================================================
module cradle_backplate(cav_w, cav_h, plate_w) {
    bot_yc    = 12.6;          // bottom dovetail slot spans Y = 3.6..21.6
    bot_tr_h  = dt_w_base + 2 * 3.6; // 25.2 mm (Y = 0..25.2)
    y_tab_bot = 3.6 + wall;    // 7.4 mm
    y_top     = y_tab_bot + cav_h; // exact top of backplate = tablet top edge
    track_len = 46.0;
    y_tr_bot  = y_top - track_len;

    // Magnet & screw tower coordinates
    mag_x     = min(plate_w / 2 - 18.0, 68.0);
    mag_y_bot = 40.0;
    mag_y_top = min(y_top - 22.0, y_tr_bot + 16.0);
    screw_y   = (mag_y_bot + mag_y_top) / 2;

    difference() {
        union() {
            // 1. Lower horizontal bar (Y = 0..54)
            translate([0, 27.0, 0])
                linear_extrude(height = back_t)
                rrect_2d(plate_w, 54.0, 3.0);

            // 2. Upper horizontal bar connecting magnet towers to top latch track
            upper_h = 34.0;
            translate([0, mag_y_top, 0])
                linear_extrude(height = back_t)
                rrect_2d(plate_w, upper_h, 3.0);

            // 3. Twin vertical side struts connecting lower and upper bars
            strut_h = mag_y_top - mag_y_bot + 10.0;
            for (sx = [-1, 1]) {
                translate([sx * mag_x, (mag_y_bot + mag_y_top) / 2, 0])
                    linear_extrude(height = back_t)
                    rrect_2d(28.0, strut_h, 3.0);
            }

            // 4. Central vertical top-track support spine (Y = y_tr_bot .. y_top)
            translate([0, y_tr_bot + track_len / 2, 0])
                linear_extrude(height = back_t)
                rrect_2d(32.0, track_len, 3.0);

            // 5. Bottom horizontal dovetail track with 4.0 mm solid center stop rib
            dt_track_x(len = plate_w, yc = bot_yc, z0 = back_t, outer_h = bot_tr_h, center_stop = 4.0);

            // 6. Top vertical dovetail track for Top Slide-Lock Latch
            translate([0, y_tr_bot, 0])
                dt_track_y(len = track_len, z0 = back_t, closed_bot = 4.0, detent_ys = [18.0, 31.0]);

            // 7. Raised Z = back_t..standoff_t tablet-rest pads at upper corners
            for (sx = [-1, 1]) {
                translate([sx * mag_x, mag_y_top, back_t - eps])
                    linear_extrude(height = dt_h + eps)
                    rrect_2d(24.0, 22.0, 3.0);
            }
        }

        // 4x 20x3 mm magnet pockets on Z=0
        for (sx = [-1, 1]) {
            translate([sx * mag_x, mag_y_bot, 0]) magnet_pocket_z0();
            translate([sx * mag_x, mag_y_top, 0]) magnet_pocket_z0();
        }

        // 3x #8/M4 countersunk wall screw holes (2 mid-side + 1 hidden inside top latch track)
        for (sx = [-1, 1]) {
            translate([sx * mag_x, screw_y, 0]) screw_hole_z(back_t, back_t);
        }
        translate([0, y_tr_bot + track_len / 2, 0])
            screw_hole_z(back_t, back_t);

        // 2x Wing-lock pin holes in bottom dovetail track (at X = +-36 mm)
        for (sx = [-1, 1]) {
            translate([sx * 36.0, bot_yc, -eps]) {
                cylinder(d = pin_wing_hd, h = back_t + 2 * eps);
                cylinder(d = 7.2, h = 1.2 + eps);
            }
        }
    }
}

module cradle_wing_r(cav_w, slot_d) {
    // Wing butts against the 4.0 mm center stop rib (X = +-2.0 mm, +0.2 mm clearance = 2.2 mm)
    half_outer = cav_w / 2 + wall;
    w_len = half_outer - 2.2;
    // Pin hole at X = 36 mm from center -> distance from outer wing edge = half_outer - 36.0
    pin_x = half_outer - 36.0;
    corner_wing_r(wing_len = w_len, slot_d = slot_d, pin_xs = [pin_x]);
}

module cradle_wing_l(cav_w, slot_d) {
    mirror([1, 0, 0])
        cradle_wing_r(cav_w, slot_d);
}

// ============================================================================
// VISUAL ASSEMBLIES (For OpenSCAD Preview Renders Only)
// ============================================================================

module preview_tablet(w, h, d) {
    color([0.15, 0.17, 0.22, 0.45])
        translate([-w / 2, 0, 0])
        cube([w, h, d]);
}

module orient_j_clip(w_clip) {
    // Maps (X_p=depth, Y_p=height, Z_p=width) -> (X_w = Z_p - w/2, Y_w = Y_p, Z_w = X_p)
    translate([-w_clip / 2, 0, 0])
        multmatrix([
            [0, 0, 1, 0],
            [0, 1, 0, 0],
            [1, 0, 0, 0],
            [0, 0, 0, 1]
        ]) children();
}

module orient_wing_r(x_outer) {
    // Maps corner_wing_r (X_p=inward from right edge, Y_p=depth from back_t, Z_p=up from Y=3.6)
    // -> world (X_w = x_outer - X_p, Y_w = 3.6 + Z_p, Z_w = back_t + Y_p)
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

module orient_latch(y_top) {
    // Maps top_latch_clean (X_p=X, Y_p=depth from back_t, Z_p=down from y_top+4)
    // -> world (X_w = X_p, Y_w = y_top + 4 - Z_p, Z_w = back_t + Y_p)
    translate([0, y_top + 4.0, back_t])
        multmatrix([
            [1, 0,  0, 0],
            [0, 0, -1, 0],
            [0, 1,  0, 0],
            [0, 0,  0, 1]
        ]) children();
}

module view_clips() {
    tw = 202.0; th = 137.3; td = 9.6;
    // 2 bottom clips
    color("#2563eb")
    for (sx = [-1, 1])
        translate([sx * 50, 0, 0]) orient_j_clip(66.0) clip_bottom();
    // 2 side clips (left clean edge, right lower edge well clear of bottom clip and upper buttons)
    color("#0ea5e9") {
        translate([-tw/2 - wall, th * 0.52, 0])
            rotate([0, 0, -90]) orient_j_clip(42.0) clip_side();
        translate([ tw/2 + wall, 56.0, 0])
            rotate([0, 0,  90]) orient_j_clip(42.0) clip_side();
    }
    // Top base + latch
    color("#1d4ed8")
        translate([0, wall + th - 46.0 + 1.0, 0]) clip_top_base();
    color("#f59e0b")
        orient_latch(wall + th + 1.0) top_latch_clean(slot_d_univ);
    // Ghost tablet
    translate([0, wall, standoff_t]) preview_tablet(tw, th, td);
}

module view_crossbar() {
    tw = 247.0; th = 166.0; td = 9.2; // Shown expanded for Fire HD 10
    y_tab_top = 7.4 + th + 1.2;
    color("#10b981") crossbar_spine();
    color("#059669") translate([0, y_tab_top - 94.0, 0]) crossbar_carrier();
    color("#34d399") {
        orient_wing_r(tw / 2 + wall + 0.7) crossbar_wing_r();
        orient_wing_l(tw / 2 + wall + 0.7) crossbar_wing_r();
    }
    color("#f59e0b") orient_latch(y_tab_top) top_latch_clean(slot_d_univ);
    translate([0, 7.4, standoff_t]) preview_tablet(tw, th, td);
}

module view_cradle(cav_w, cav_h, slot_d, plate_w, tw, th, td) {
    y_tab_top = 7.4 + cav_h;
    color("#8b5cf6") cradle_backplate(cav_w, cav_h, plate_w);
    color("#a78bfa") {
        orient_wing_r(cav_w / 2 + wall) cradle_wing_r(cav_w, slot_d);
        orient_wing_l(cav_w / 2 + wall) cradle_wing_r(cav_w, slot_d);
    }
    color("#f59e0b") orient_latch(y_tab_top) top_latch_clean(slot_d);
    translate([0, 7.4, standoff_t]) preview_tablet(tw, th, td);
}

module view_all_styles() {
    translate([-260, 0, 0]) view_clips();
    translate([   0, 0, 0]) view_crossbar();
    translate([ 280, 0, 0]) view_cradle(t_f10_w, t_f10_h, t_f10_d, 192.0, 247.0, 166.0, 9.2);
}

// ============================================================================
// PART DISPATCH
// ============================================================================

if (part == "assembly_all") {
    view_all_styles();
} else if (part == "assembly_clips") {
    view_clips();
} else if (part == "assembly_crossbar") {
    view_crossbar();
} else if (part == "assembly_fire_hd_10") {
    view_cradle(t_f10_w, t_f10_h, t_f10_d, 192.0, 247.0, 166.0, 9.2);
}
// Plate 1: Universal 4-Piece Edge Clips
else if (part == "clip_bottom") {
    clip_bottom();
} else if (part == "clip_side") {
    clip_side();
} else if (part == "clip_top_base") {
    clip_top_base();
} else if (part == "top_latch_univ") {
    top_latch_clean(slot_d_univ);
}
// Plate 2: Adjustable Linked Crossbar
else if (part == "crossbar_spine") {
    crossbar_spine();
} else if (part == "crossbar_carrier") {
    crossbar_carrier();
} else if (part == "crossbar_wing_l") {
    crossbar_wing_l();
} else if (part == "crossbar_wing_r") {
    crossbar_wing_r();
} else if (part == "crossbar_latch") {
    top_latch_clean(slot_d_univ);
} else if (part == "crossbar_pins") {
    pin_set_crossbar();
}
// Plate 3: Fire HD 10 (11th / 13th Gen)
else if (part == "fire_hd_10_backplate") {
    cradle_backplate(t_f10_w, t_f10_h, 192.0);
} else if (part == "fire_hd_10_wing_l") {
    cradle_wing_l(t_f10_w, t_f10_d);
} else if (part == "fire_hd_10_wing_r") {
    cradle_wing_r(t_f10_w, t_f10_d);
} else if (part == "fire_hd_10_latch") {
    top_latch_clean(t_f10_d);
}
// Plate 4: Fire HD 8 (10th / 12th Gen)
else if (part == "fire_hd_8_backplate") {
    cradle_backplate(t_f8_w, t_f8_h, 168.0);
} else if (part == "fire_hd_8_wing_l") {
    cradle_wing_l(t_f8_w, t_f8_d);
} else if (part == "fire_hd_8_wing_r") {
    cradle_wing_r(t_f8_w, t_f8_d);
} else if (part == "fire_hd_8_latch") {
    top_latch_clean(t_f8_d);
}
// Plate 5: Generic 10" Android
else if (part == "generic_10_backplate") {
    cradle_backplate(t_g10_w, t_g10_h, 192.0);
} else if (part == "generic_10_wing_l") {
    cradle_wing_l(t_g10_w, t_g10_d);
} else if (part == "generic_10_wing_r") {
    cradle_wing_r(t_g10_w, t_g10_d);
} else if (part == "generic_10_latch") {
    top_latch_clean(t_g10_d);
}
// Plate 6: Generic 7" Android
else if (part == "generic_7_backplate") {
    cradle_backplate(t_g7_w, t_g7_h, 152.0);
} else if (part == "generic_7_wing_l") {
    cradle_wing_l(t_g7_w, t_g7_d);
} else if (part == "generic_7_wing_r") {
    cradle_wing_r(t_g7_w, t_g7_d);
} else if (part == "generic_7_latch") {
    top_latch_clean(t_g7_d);
} else if (part == "cradle_pins") {
    pin_set_cradle();
}
