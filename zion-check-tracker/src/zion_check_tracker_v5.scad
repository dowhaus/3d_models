// Zion Check seven-face tracker — v5 (standing barrel + drop-in faceplates + timing pointers)
//
// Architecture:
//   Plate 1: barrel_core — single-piece standing heptagonal barrel (no text, no supports),
//            hollow with 45-deg self-supporting top ceiling, 7 recessed faceplate pockets
//            with 45-deg upper bevels, and 7-flat axle sockets on both ends.
//   Plate 2: base        — compact one-piece notebook/card/pen base (flat back wall,
//            15 mm pen bore), fixed barrel & +X axle clearances, flat axle saddles, and
//            harmonic-balancer timing pointers at both ends pointing to active face (k=0).
//   Plate 3: faceplates  — 7 thin 2-color inlaid plates (1.20 mm = 6 layers at 0.20 mm)
//            that glue cleanly into the barrel recesses.
//   Plate 4: axles/caps  — 2 standing 7-flat axle plugs + 2 snug-bore bearing caps
//            calibrated for the flat saddle (12.94 mm U-channel).
//   Plate 5: base_cards_only — card storage + stands + timing pointers (no notebook/pen).
//   Plate 6: base_minimal    — lowered base plate + stands + timing pointers (no storage).
//
// Units: millimeters.

$fn = 48;
PART = "assembly";
FACE_INDEX = 0;

SIDES = 7;
BARREL_LENGTH = 124.0;
R_OUT = 34.0;
STAVE_T = 5.0;

// Recess & faceplate dimensions (6 layers = 1.20 mm at 0.20 mm layer height)
POCKET_DEPTH = 1.20;
PLATE_THICKNESS = 1.20;
POCKET_W = 26.0;         // on 29.504 mm face -> 1.75 mm side rims
PLATE_W = 25.4;          // 0.30 mm clearance per side
POCKET_BOTTOM_Z = 1.8;   // 1.8 mm bottom rim
POCKET_STRAIGHT_H = 119.2; // straight pocket Z = 1.8 .. 121.0
// 45-deg top chamfer: Z = 121.0 .. 122.2 (leaves 1.8 mm top rim)
PLATE_LEN = 118.6;       // 0.30 mm clearance per end inside 119.2 mm pocket

// Axle & socket dimensions (enlarged for 2.9x strength and wider detent flats)
AXLE_FLAT_R = 5.80;
AXLE_CIRC_R = AXLE_FLAT_R / cos(180 / SIDES); // 6.437574 mm (~12.9 mm corner dia)
AXLE_LENGTH = 15.0;
SOCKET_DEPTH = 12.0;
SOCKET_CLEAR = 0.20;     // radial clearance for glued 7-flat plug

// Base / assembly dimensions (flat saddle at Z=54.0; no round detent bump so 5.59 mm flat sits solid)
AXLE_CENTER_X = 70.0;    // supports at |X| 63..77 -> 1.0 mm clear per side for 124 mm barrel
SUPPORT_TOP_Z = 54.0;
BARREL_Z = SUPPORT_TOP_Z + AXLE_FLAT_R; // 59.80 mm (axle flat rests directly on 54.0 mm flat saddle)
BARREL_ROT = 180 / SIDES; // puts one flat down (-Z) and face k=0 at +25.714 deg top-front

// Flat-saddle heptagon kinematics (relative to SUPPORT_TOP_Z=54.0, cz=5.80):
//   rest (flat down): top_z = 12.238 mm | mid-turn peak (12.857 deg): top_z = 12.552 mm
CAP_SNUG_R = AXLE_CIRC_R + 0.03;      // 6.467574 mm (12.94 mm bore; 12.27 mm ceiling)

// Storage pocket dimensions (2.0 mm PETG walls, shifted +Y to clear barrel, +X to clear +X axle)
WALL_T = 2.0;
WALL_BOTTOM_Z = 6.0;
WALL_TOP_Z = 70.0;
COMMON_OUTER_H = WALL_TOP_Z - WALL_BOTTOM_Z;            // 64
COMMON_OUTER_CENTER_Z = WALL_BOTTOM_Z + COMMON_OUTER_H / 2; // 38
COMMON_CLEAR_MIN_Z = 5.8;                               // flush with 6.0 mm base plate (-0.2 mm avoids coplanar CSG)
COMMON_CLEAR_H = WALL_TOP_Z + 1 - COMMON_CLEAR_MIN_Z;   // 65.2
COMMON_CLEAR_CENTER_Z = COMMON_CLEAR_MIN_Z + COMMON_CLEAR_H / 2; // 38.4

// Card pocket outboard on +X (starts at X=78.0, clearing X=77.0 axle & cap by 1.0 mm)
// Clear opening 38.5 x 68.0 mm with 2.0 mm outer walls (-X, +X, -Y) and 3.5 mm shared +Y wall.
CARD_CLEAR_X = 38.5;     // clear X 80.0..118.5
CARD_CLEAR_Y = 68.0;     // clear Y -34.0..34.0
CARD_OUTER_MIN_X = 78.0;
CARD_OUTER_MAX_X = CARD_OUTER_MIN_X + CARD_CLEAR_X + 2 * WALL_T; // 120.5
CARD_OUTER_X = CARD_OUTER_MAX_X - CARD_OUTER_MIN_X;     // 42.5
CARD_OUTER_CENTER_X = (CARD_OUTER_MIN_X + CARD_OUTER_MAX_X) / 2; // 99.25
HOLDER_X = CARD_OUTER_CENTER_X;

BASE_MIN_X = -79.5;
BASE_MAX_X = CARD_OUTER_MAX_X;                          // 120.5
BASE_SPAN_X = BASE_MAX_X - BASE_MIN_X;                  // 200.0
BASE_CENTER_X = (BASE_MIN_X + BASE_MAX_X) / 2;          // 20.5

// Notebook pocket shifted +4.0 mm in +Y (outer Y 37..56) -> 3.0 mm radial clearance to R=34 barrel
// Clear opening 156 x 15 mm with 2.0 mm walls.
NB_CLEAR_X = 156.0;      // clear X -72..84, outer X -74..86
NB_CLEAR_Y = 15.0;       // clear Y 39..54, outer Y 37..56
NB_CENTER_X = 6.0;
NB_CENTER_Y = 37.0 + WALL_T + NB_CLEAR_Y / 2;           // 46.5
NB_OUTER_X = NB_CLEAR_X + 2 * WALL_T;                   // 160.0
NB_OUTER_Y = NB_CLEAR_Y + 2 * WALL_T;                   // 19.0

// Support-to-notebook bridges (X = +-70, width 14, Y = 24..38)
BRIDGE_Y_MIN = 24.0;
BRIDGE_Y_MAX = 38.0;
BRIDGE_SPAN_Y = BRIDGE_Y_MAX - BRIDGE_Y_MIN;            // 14
BRIDGE_CENTER_Y = (BRIDGE_Y_MIN + BRIDGE_Y_MAX) / 2;    // 31
BRIDGE_SPAN_X = 14.0;

// Flat-back pen block aligned to notebook outer walls (Y = 37..56), 15 mm pen bore (2.0 mm front/back walls)
PEN_BLOCK_MIN_X = 84.0;
PEN_BLOCK_MAX_X = CARD_OUTER_MAX_X;                     // 120.5
PEN_BLOCK_MIN_Y = 37.0;
PEN_BLOCK_MAX_Y = 37.0 + NB_OUTER_Y;                    // 56.0
PEN_BLOCK_X = PEN_BLOCK_MAX_X - PEN_BLOCK_MIN_X;        // 36.5
PEN_BLOCK_Y = PEN_BLOCK_MAX_Y - PEN_BLOCK_MIN_Y;        // 19.0
PEN_BLOCK_CENTER_X = (PEN_BLOCK_MIN_X + PEN_BLOCK_MAX_X) / 2; // 102.25
PEN_BLOCK_CENTER_Y = (PEN_BLOCK_MIN_Y + PEN_BLOCK_MAX_Y) / 2; // 46.5
PEN_INNER_R = 7.5;       // 15 mm clear bore

function apothem(r) = r * cos(180 / SIDES);
APO_OUT = apothem(R_OUT);               // 30.63294
APO_IN = APO_OUT - STAVE_T;             // 25.63294
SIDE_OUT = 2 * R_OUT * sin(180 / SIDES); // 29.50409
R_IN = APO_IN / cos(180 / SIDES);

// Typography (approved v3/v4 layout, nudged 0.8 mm inward for clean border on 118.6 mm plate)
FONT = "Liberation Sans:style=Bold";
LEFT_SIZE = 5.4;
RULE_SIZE = 7.5;
LEFT_X = -57.2;
RULE_X = 57.2;
LEFT_ROW_TOP_Y = 6.5;
LEFT_ROW_BOTTOM_Y = -6.5;
RULE_Y = 0.0;

label_cells = [
    ["10 Cards", "Start", "2 Books"],
    ["10 Cards", "", "1 Book 1 Run"],
    ["10 Cards", "", "2 Runs"],
    ["10 Cards", "", "3 Books"],
    ["12 Cards", "", "2 Books 1 Run"],
    ["12 Cards", "", "2 Runs 1 Book"],
    ["12 Cards", "No Discard", "3 Runs"]
];

module cell(s, x, y, size, align="left") {
    if (s != "") {
        translate([x, y, 0])
            text(s, size=size, font=FONT, halign=align, valign="center");
    }
}

module label2d(i) {
    c = label_cells[i];
    cell(c[0], LEFT_X, LEFT_ROW_TOP_Y, LEFT_SIZE);
    cell(c[1], LEFT_X, LEFT_ROW_BOTTOM_Y, LEFT_SIZE);
    cell(c[2], RULE_X, RULE_Y, RULE_SIZE, "right");
}

// Regular heptagon prism in XY with flat at 180 deg (-X) and vertex at 0 deg (+X).
// Matches rotate([0, -90, 0]) of horizontal barrel faces where face 0 is at +Z.
module hept_prism(r_circ, h) {
    linear_extrude(height=h)
        polygon([for (k = [0:SIDES-1])
            [r_circ * cos(k * 360 / SIDES),
             r_circ * sin(k * 360 / SIDES)]]);
}

// Recess cutter in standing coordinates for face i (0..6).
// Outer face sits at x = -APO_OUT when rotated to 180 deg, or we build in horizontal
// barrel coords and rotate([0, -90, 0]) + translate([0, 0, BARREL_LENGTH/2]) so face
// indices and chiralities match the base assembly identically.
module pocket_cutter_horizontal(i, z0, straight_h, depth, width) {
    x_start = z0 - BARREL_LENGTH / 2;
    x_end = x_start + straight_h;
    x_bevel_end = x_end + depth; // 45-deg slope at top end of standing print (+X)
    rotate([i * 360 / SIDES, 0, 0])
        translate([0, 0, APO_OUT])
            polyhedron(
                points = [
                    [x_start,     -width/2, -depth],
                    [x_end,       -width/2, -depth],
                    [x_end,        width/2, -depth],
                    [x_start,      width/2, -depth],
                    [x_start,     -width/2,  0.2],
                    [x_bevel_end, -width/2,  0.2],
                    [x_bevel_end,  width/2,  0.2],
                    [x_start,      width/2,  0.2]
                ],
                faces = [
                    [0, 1, 2, 3], // pocket floor
                    [4, 7, 6, 5], // outer past face
                    [0, 4, 5, 1], // -Y side
                    [3, 2, 6, 7], // +Y side
                    [0, 3, 7, 4], // bottom rim (90 deg floor)
                    [1, 5, 6, 2]  // top 45-deg self-supporting overhang bevel
                ],
                convex = true
            );
}

module hollow_cavity(r_circ, straight_h, cone_h) {
    hull() {
        hept_prism(r_circ, straight_h);
        translate([0, 0, straight_h + cone_h - 0.1])
            hept_prism(0.5, 0.1);
    }
}

// Standing single-piece barrel core (Z = 0 .. BARREL_LENGTH)
module barrel_core_standing(len=BARREL_LENGTH, z_pock_start=POCKET_BOTTOM_Z, pock_h=POCKET_STRAIGHT_H, two_sockets=true) {
    hollow_bot = 16.0;
    cone_h = APO_IN; // 45-deg internal self-supporting ceiling
    top_bulkhead = 14.0; // >= SOCKET_DEPTH + 2.0 mm so top socket sits cleanly in solid
    hollow_top = len - top_bulkhead - cone_h; // 124 - 14 - 25.63 = 84.37
    difference() {
        hept_prism(R_OUT, len);

        // Hollow interior with 45-deg self-supporting top cone (single convex hull)
        if (hollow_top > hollow_bot + 1) {
            translate([0, 0, hollow_bot])
                hollow_cavity(R_IN, hollow_top - hollow_bot, cone_h);
        }

        // Bottom 7-flat axle socket (Z = -0.1 .. SOCKET_DEPTH + 0.3)
        translate([0, 0, -0.1])
            hept_prism(AXLE_CIRC_R + SOCKET_CLEAR, SOCKET_DEPTH + 0.4);

        // Top 7-flat axle socket (Z = len - SOCKET_DEPTH - 0.3 .. len + 0.1)
        if (two_sockets) {
            translate([0, 0, len - SOCKET_DEPTH - 0.3])
                hept_prism(AXLE_CIRC_R + SOCKET_CLEAR, SOCKET_DEPTH + 0.4);
        }

        // 7 recessed faceplate pockets
        translate([0, 0, len / 2])
            rotate([0, -90, 0])
                for (i = [0:SIDES-1]) {
                    // Use local offset for custom len (supports shortened test core)
                    rotate([i * 360 / SIDES, 0, 0])
                        translate([0, 0, APO_OUT])
                            polyhedron(
                                points = [
                                    [z_pock_start - len/2,                  -POCKET_W/2, -POCKET_DEPTH],
                                    [z_pock_start + pock_h - len/2,         -POCKET_W/2, -POCKET_DEPTH],
                                    [z_pock_start + pock_h - len/2,          POCKET_W/2, -POCKET_DEPTH],
                                    [z_pock_start - len/2,                   POCKET_W/2, -POCKET_DEPTH],
                                    [z_pock_start - len/2,                  -POCKET_W/2,  0.2],
                                    [z_pock_start + pock_h + POCKET_DEPTH - len/2, -POCKET_W/2,  0.2],
                                    [z_pock_start + pock_h + POCKET_DEPTH - len/2,  POCKET_W/2,  0.2],
                                    [z_pock_start - len/2,                   POCKET_W/2,  0.2]
                                ],
                                faces = [
                                    [0, 1, 2, 3],
                                    [4, 7, 6, 5],
                                    [0, 4, 5, 1],
                                    [3, 2, 6, 7],
                                    [0, 3, 7, 4],
                                    [1, 5, 6, 2]
                                ],
                                convex = true
                            );
                }
    }
}

// Thin 2-color faceplate (prints flat in XY, Z = 0 .. PLATE_THICKNESS)
module faceplate_blank(len=PLATE_LEN, w=PLATE_W, t=PLATE_THICKNESS) {
    translate([-len/2, -w/2, 0])
        cube([len, w, t]);
}

module faceplate_body(i) {
    difference() {
        faceplate_blank();
        translate([0, 0, -0.1])
            linear_extrude(height=PLATE_THICKNESS + 0.2)
                label2d(i);
    }
}

module faceplate_letters(i) {
    linear_extrude(height=PLATE_THICKNESS)
        label2d(i);
}

// Glued 7-flat axle plug (12 mm socket end + 15 mm protruding axle = 27 mm total).
// Print orientation: standing vertically on end (Z = 0..27 mm) so all 7 detent flats
// print as clean identical vertical walls with zero overhangs or supports.
// 0.6 mm 45-deg chamfers at both ends eliminate elephant's-foot lip for easy socket entry.
module axle_plug_local() {
    total_len = SOCKET_DEPTH + AXLE_LENGTH; // 27.0 mm
    ch = 0.6;
    hull() {
        translate([0, 0, -total_len / 2])
            hept_prism(AXLE_CIRC_R - ch, 0.01);
        translate([0, 0, -total_len / 2 + ch])
            hept_prism(AXLE_CIRC_R, total_len - 2 * ch);
        translate([0, 0, total_len / 2 - 0.01])
            hept_prism(AXLE_CIRC_R - ch, 0.01);
    }
}

module axle_plug_print() {
    translate([0, 0, (SOCKET_DEPTH + AXLE_LENGTH) / 2])
        axle_plug_local();
}

// Bearing cap (flush with Z=70 tower tops: SUPPORT_TOP_Z + 16.0 = 70.0)
// Open U-channel bottom lets each cap slide straight down onto the installed axle.
// 12.94 mm U-arch (12.27 mm ceiling: 0.03 mm rest clearance, 0.28 mm interference at turn peaks).
module bearing_cap_local() {
    cap_h = WALL_TOP_Z - SUPPORT_TOP_Z; // 16.0
    cz = BARREL_Z - SUPPORT_TOP_Z;      // 5.80
    difference() {
        translate([0, 0, cap_h / 2]) cube([14, 25.5, cap_h], center=true);
        translate([0, 0, cz])
            rotate([0, 90, 0]) cylinder(r=CAP_SNUG_R, h=18, center=true);
        translate([0, 0, (cz - 0.2) / 2])
            cube([18, 2 * CAP_SNUG_R, cz + 0.4], center=true);
    }
}

module bearing_cap_print() {
    translate([0, 0, 7])
        rotate([0, 90, 0])
            bearing_cap_local();
}

// Base modules (dz shifts barrel axis/saddle/cap pocket vertically; 0 for card bases, -14 for minimal)
MINIMAL_BASE_DZ = -14.0; // lowers barrel Z=59.8 -> 45.8 (11.8 mm lowest corner, 5.8 mm above 6 mm base)

module supports(dz = 0) {
    up_bot = WALL_BOTTOM_Z - 0.5;
    up_top = WALL_TOP_Z + dz;
    for (s = [-1, 1]) {
        translate([s * AXLE_CENTER_X, 0, SUPPORT_TOP_Z + dz - 2.0])
            cube([14, 42, 4], center=true);
        for (y = [-19, 19])
            translate([s * AXLE_CENTER_X, y, (up_bot + up_top) / 2])
                cube([14, 12, up_top - up_bot], center=true);
    }
}

// Slot-machine-style active-round arrows on both ends pointing AT EACH OTHER (+X / -X)
// across the exact middle of the active k=0 face (tilted 25.714 deg forward from +Z).
// Each stem rises from the front upright (|X|=65..70, Y=-21.5..-13.5) and
// fuses solidly into a tilted 45-deg self-supporting arrowhead tapering inward to |X|=62.2
// (0.2 mm clear of +-62 mm barrel ends so both early and v5 barrels drop straight in).
module timing_pointers(dz = 0) {
    tip_r = 35.0; // 1.0 mm clear of R_OUT=34.0 rotating corners
    tip_y = -tip_r * sin(BARREL_ROT);             // -15.19
    tip_z = BARREL_Z + dz + tip_r * cos(BARREL_ROT);
    stem_bot = WALL_TOP_Z + dz - 0.5;
    stem_top = tip_z + 2.5;
    for (s = [-1, 1]) {
        // Vertical stem rooted in front upright (|X| = 65.0..70.0, Y = -21.5..-13.5)
        // Entire arrowhead base sits cleanly inside the flat |X|=65.0 inner face of this stem.
        translate([s * 67.5, -17.5, (stem_bot + stem_top) / 2])
            cube([5.0, 8.0, stem_top - stem_bot], center=true);

        // Slot-machine arrowhead protruding inward from |X|=65.3 to sharp tip at |X|=62.2.
        // Rotated by BARREL_ROT so its upper face is parallel to the active k=0 face.
        translate([0, tip_y, tip_z])
            rotate([BARREL_ROT, 0, 0])
                polyhedron(
                    points = [
                        [s * 62.2,  0.0,  0.0],   // 0: sharp arrow tip pointing across face
                        [s * 65.3, -4.5,  1.5],   // 1: front-top corner (inside stem)
                        [s * 65.3,  2.0,  1.5],   // 2: back-top corner (inside stem)
                        [s * 65.3,  0.0, -3.5],   // 3: back-bottom corner (inside stem, >=45 deg slope)
                        [s * 65.3, -4.5, -3.5]    // 4: front-bottom corner (inside stem)
                    ],
                    faces = s > 0 ? [
                        [0, 1, 2],
                        [0, 2, 3],
                        [0, 3, 4],
                        [0, 4, 1],
                        [1, 4, 3, 2]
                    ] : [
                        [0, 2, 1],
                        [0, 3, 2],
                        [0, 4, 3],
                        [0, 1, 4],
                        [1, 2, 3, 4]
                    ],
                    convex = true
                );
    }
}

module deck_rim() {
    translate([0, -36, 8]) cube([98, 2, 4], center=true);
    translate([0,  36, 8]) cube([98, 2, 4], center=true);
    translate([-49, 0, 8]) cube([2, 70, 4], center=true);
    translate([ 49, 0, 8]) cube([2, 70, 4], center=true);
}

module big_card_pocket() {
    // Outboard on +X (X = 78..120.5), clearing X=77 axle & cap by 1.0 mm.
    // 2.0 mm wall on -Y (-36.0..-34.0), and extended to +37.5 on +Y to overlap notebook/pen at Y=37..37.5.
    translate([CARD_OUTER_CENTER_X, (-36.0 + 37.5) / 2, COMMON_OUTER_CENTER_Z])
        cube([CARD_OUTER_X, 37.5 - (-36.0), COMMON_OUTER_H], center=true);
}

module card_support_bridges() {
    // Fuses +X support (X=63..77) into card pocket (X=78..120.5) via front & rear cheek
    // bridges (leaving the saddle arch open like -X and clearing the axle cradle):
    // 1) front cheek bridge (Y = -25..-13, Z = 6..70)
    translate([77.5, -19.0, COMMON_OUTER_CENTER_Z])
        cube([3.0, 12.0, COMMON_OUTER_H], center=true);
    // 2) solid rear bridge (Y = 13..38, Z = 6..70) filling the space between support,
    //    card pocket, and notebook wall so no stray gap remains
    translate([77.5, (13.0 + 38.0) / 2, COMMON_OUTER_CENTER_Z])
        cube([3.0, 25.0, COMMON_OUTER_H], center=true);
}

module card_support_bridges_only() {
    // Symmetric front & rear cheek bridges (Y = +-13..+-25) when no notebook wall is present
    for (sy = [-1, 1])
        translate([77.5, sy * 19.0, COMMON_OUTER_CENTER_Z])
            cube([3.0, 12.0, COMMON_OUTER_H], center=true);
}

module notebook_slot() {
    translate([NB_CENTER_X, NB_CENTER_Y, COMMON_OUTER_CENTER_Z])
        cube([NB_OUTER_X, NB_OUTER_Y, COMMON_OUTER_H], center=true);
}

module support_bridges() {
    for (s = [-1, 1])
        translate([s * AXLE_CENTER_X, BRIDGE_CENTER_Y, COMMON_OUTER_CENTER_Z])
            cube([BRIDGE_SPAN_X, BRIDGE_SPAN_Y, COMMON_OUTER_H], center=true);
}

module pen_block() {
    translate([PEN_BLOCK_CENTER_X, PEN_BLOCK_CENTER_Y, COMMON_OUTER_CENTER_Z])
        cube([PEN_BLOCK_X, PEN_BLOCK_Y, COMMON_OUTER_H], center=true);
}

module base() {
    difference() {
        union() {
            translate([BASE_CENTER_X, 0, 3])
                cube([BASE_SPAN_X, 128, 6], center=true);
            deck_rim();
            big_card_pocket();
            card_support_bridges();
            notebook_slot();
            support_bridges();
            pen_block();
            supports();
            timing_pointers();
        }
        translate([0, 0, 5]) cube([96, 70, 2.2], center=true);
        translate([HOLDER_X, 0, COMMON_CLEAR_CENTER_Z])
            cube([CARD_CLEAR_X, CARD_CLEAR_Y, COMMON_CLEAR_H], center=true);
        translate([NB_CENTER_X, NB_CENTER_Y, COMMON_CLEAR_CENTER_Z])
            cube([NB_CLEAR_X, NB_CLEAR_Y, COMMON_CLEAR_H], center=true);
        translate([PEN_BLOCK_CENTER_X, PEN_BLOCK_CENTER_Y, COMMON_CLEAR_CENTER_Z])
            cylinder(r=PEN_INNER_R, h=COMMON_CLEAR_H, center=true);
    }
}

// Variant B: Base with card holders only (no notebook/pen along back)
module base_cards_only() {
    difference() {
        union() {
            translate([BASE_CENTER_X, 0, 3])
                cube([BASE_SPAN_X, 96, 6], center=true); // Y = -48..+48
            deck_rim();
            translate([CARD_OUTER_CENTER_X, 0, COMMON_OUTER_CENTER_Z])
                cube([CARD_OUTER_X, CARD_CLEAR_Y + 2 * WALL_T, COMMON_OUTER_H], center=true);
            card_support_bridges_only();
            supports();
            timing_pointers();
        }
        translate([0, 0, 5]) cube([96, 70, 2.2], center=true);
        translate([HOLDER_X, 0, COMMON_CLEAR_CENTER_Z])
            cube([CARD_CLEAR_X, CARD_CLEAR_Y, COMMON_CLEAR_H], center=true);
    }
}

// Variant C: Minimal base + stands + timing pointers only (no card, notebook, or pen storage)
// Lowered by MINIMAL_BASE_DZ (-14.0 mm -> BARREL_Z = 45.8 mm, max Z = 79.83 mm) while keeping
// the identical 16.0 mm cap pocket for Plate 4 spring/tight caps.
module base_minimal() {
    union() {
        translate([0, 0, 3])
            cube([159, 84, 6], center=true); // X = -79.5..+79.5, Y = -42..+42
        supports(MINIMAL_BASE_DZ);
        timing_pointers(MINIMAL_BASE_DZ);
    }
}

// Full assembled preview
module assembly() {
    base();
    translate([0, 0, BARREL_Z])
        rotate([BARREL_ROT, 0, 0]) {
            // Barrel core rotated back from standing (+Z) to horizontal (+X)
            translate([-BARREL_LENGTH / 2, 0, 0])
                rotate([0, 90, 0])
                    barrel_core_standing();
            // 7 faceplates seated in recesses
            for (i = [0:SIDES-1])
                rotate([i * 360 / SIDES, 0, 0])
                    translate([0, 0, APO_OUT - POCKET_DEPTH]) {
                        color("RoyalBlue") faceplate_body(i);
                        color("Crimson") faceplate_letters(i);
                    }
            // 2 axle plugs seated in sockets (12 mm in, 15 mm out -> center at +-(62 + 15 - 13.5))
            for (s = [-1, 1])
                translate([s * (BARREL_LENGTH/2 + AXLE_LENGTH - (SOCKET_DEPTH + AXLE_LENGTH)/2), 0, 0])
                    rotate([0, 90, 0])
                        axle_plug_local();
        }
    for (s = [-1, 1])
        translate([s * AXLE_CENTER_X, 0, SUPPORT_TOP_Z])
            bearing_cap_local();
}

// Compact 100%-scale fit & legibility test pieces (half-length 68 mm standing test core,
// 1 compact faceplate with full-size text, and 1 axle plug)
TEST_CORE_LEN = 68.0;
TEST_POCK_H = 63.2;     // straight pocket Z = 1.8 .. 65.0 + 1.2 bevel -> 66.2 (1.8 mm top rim)
TEST_PLATE_LEN = 62.6;

module test_label2d() {
    // Full-size text layout compressed horizontally into 62.6 mm plate
    cell("12 Cards", -29.0, LEFT_ROW_TOP_Y, LEFT_SIZE);
    cell("No Discard", -29.0, LEFT_ROW_BOTTOM_Y, LEFT_SIZE);
    cell("3 Runs", 29.0, RULE_Y, RULE_SIZE, "right");
}

module test_core() {
    // Only 1 bottom socket (Z=0..12.3) + 2 opposite test pockets, hollow above Z=16 with 45-deg roof
    difference() {
        hept_prism(R_OUT, TEST_CORE_LEN);
        translate([0, 0, 16.0])
            hollow_cavity(R_IN, TEST_CORE_LEN - 16.0 - 6.0 - APO_IN, APO_IN);
        translate([0, 0, -0.1])
            hept_prism(AXLE_CIRC_R + SOCKET_CLEAR, SOCKET_DEPTH + 0.4);
        translate([0, 0, TEST_CORE_LEN / 2])
            rotate([0, -90, 0])
                for (i = [0, 3]) {
                    rotate([i * 360 / SIDES, 0, 0])
                        translate([0, 0, APO_OUT])
                            polyhedron(
                                points = [
                                    [POCKET_BOTTOM_Z - TEST_CORE_LEN/2, -POCKET_W/2, -POCKET_DEPTH],
                                    [POCKET_BOTTOM_Z + TEST_POCK_H - TEST_CORE_LEN/2, -POCKET_W/2, -POCKET_DEPTH],
                                    [POCKET_BOTTOM_Z + TEST_POCK_H - TEST_CORE_LEN/2,  POCKET_W/2, -POCKET_DEPTH],
                                    [POCKET_BOTTOM_Z - TEST_CORE_LEN/2,  POCKET_W/2, -POCKET_DEPTH],
                                    [POCKET_BOTTOM_Z - TEST_CORE_LEN/2, -POCKET_W/2,  0.2],
                                    [POCKET_BOTTOM_Z + TEST_POCK_H + POCKET_DEPTH - TEST_CORE_LEN/2, -POCKET_W/2,  0.2],
                                    [POCKET_BOTTOM_Z + TEST_POCK_H + POCKET_DEPTH - TEST_CORE_LEN/2,  POCKET_W/2,  0.2],
                                    [POCKET_BOTTOM_Z - TEST_CORE_LEN/2,  POCKET_W/2,  0.2]
                                ],
                                faces = [
                                    [0, 1, 2, 3], [4, 7, 6, 5], [0, 4, 5, 1],
                                    [3, 2, 6, 7], [0, 3, 7, 4], [1, 5, 6, 2]
                                ],
                                convex = true
                            );
                }
    }
}

module test_plate_body() {
    difference() {
        faceplate_blank(len=TEST_PLATE_LEN, w=PLATE_W, t=PLATE_THICKNESS);
        translate([0, 0, -0.1])
            linear_extrude(height=PLATE_THICKNESS + 0.2)
                test_label2d();
    }
}

module test_plate_letters() {
    linear_extrude(height=PLATE_THICKNESS)
        test_label2d();
}

if (PART == "assembly") assembly();
else if (PART == "barrel_core") barrel_core_standing();
else if (PART == "base") base();
else if (PART == "base_cards_only") base_cards_only();
else if (PART == "base_minimal") base_minimal();
else if (PART == "faceplate_body") faceplate_body(FACE_INDEX);
else if (PART == "faceplate_letters") faceplate_letters(FACE_INDEX);
else if (PART == "axle_plug") axle_plug_print();
else if (PART == "bearing_cap") bearing_cap_print();
else if (PART == "test_core") test_core();
else if (PART == "test_plate_body") test_plate_body();
else if (PART == "test_plate_letters") test_plate_letters();
