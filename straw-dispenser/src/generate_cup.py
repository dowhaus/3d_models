#!/usr/bin/env python3
"""Generate watertight manifold STL for the curvy ogee straw dispenser cup.

Outer surface reproduces an interlocking sinusoidal ogee wave-lattice of raised
rounded ribs around a smooth cylinder with unpatterned bottom and top collars.
Pure Python stdlib (no numpy dependency).
"""

import math
import os
import struct
import sys

# --- Dimensional parameters (mm) ---
R_OUT = 57.0          # Outer radius at raised ribs and smooth collars (114.0 mm OD)
R_CELL = 55.0         # Outer radius at recessed ogee cell floor (2.0 mm relief)
R_IN = 52.0           # Smooth inner wall radius (104.0 mm ID)
HEIGHT = 210.0        # Total cup height (rim at z = 210.0 mm)
FLOOR_THICK = 3.0     # Solid bottom thickness

# Pattern layout
N_LOBES = 16          # Columns of ogee cells around circumference
Z_BOT_COLLAR = 14.0   # Smooth bottom band height
Z_TOP_COLLAR = 24.0   # Smooth top band height (taller collar, matches reference)
N_TIERS = 4.0         # Full vertical wave periods inside patterned zone
FADE_H = 4.5          # Smooth transition ramp into top/bottom collars

# Subtle edge chamfers
BOT_CHAMFER = 1.0     # Outer bottom elephant's-foot chamfer
TOP_IN_CHAMFER = 0.8  # Inner top lip chamfer to guide straws in

# Mesh resolution
N_THETA = 320         # 20 segments per lobe around circumference
N_Z_PAT = 260         # Vertical slices across patterned zone


def smoothstep(edge0, edge1, x):
    if edge1 == edge0:
        return 1.0 if x >= edge1 else 0.0
    t = max(0.0, min(1.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def wrap_dist(x):
    """Shortest distance to an integer."""
    f = x - math.floor(x)
    return min(f, 1.0 - f)


def outer_radius(theta, z):
    """Compute outer radius at cylindrical angle theta and height z."""
    r = R_OUT
    z_pat_start = Z_BOT_COLLAR
    z_pat_end = HEIGHT - Z_TOP_COLLAR

    if z_pat_start < z < z_pat_end:
        # Normalized fade mask at top & bottom of pattern zone
        fade_in = smoothstep(z_pat_start, z_pat_start + FADE_H, z)
        fade_out = 1.0 - smoothstep(z_pat_end - FADE_H, z_pat_end, z)
        mask = fade_in * fade_out

        u = N_LOBES * theta / (2.0 * math.pi)
        v = N_TIERS * (z - z_pat_start) / (z_pat_end - z_pat_start)
        s = math.sin(2.0 * math.pi * v)

        # Two counter-phased sinusoidal ribs that kiss tangentially every half-period
        # forming staggered teardrop/ogee cells matching the MakerWorld reference.
        d_a = wrap_dist(u - 0.25 - 0.25 * s)
        d_b = wrap_dist(u + 0.25 + 0.25 * s)
        d = min(d_a, d_b)  # in [0.0, 0.5]

        # Rib profile: smoothly rounded crest around d=0 curving organically into recessed cell
        rib_flat = 0.015
        rib_slope_end = 0.185
        if d <= rib_flat:
            cell_depth = 0.0
        elif d >= rib_slope_end:
            cell_depth = 1.0
        else:
            t = (d - rib_flat) / (rib_slope_end - rib_flat)
            cell_depth = 0.5 - 0.5 * math.cos(math.pi * t)

        r = R_OUT - mask * cell_depth * (R_OUT - R_CELL)

    # Bottom outer chamfer (elephant's foot prevention)
    if z < BOT_CHAMFER:
        r = min(r, R_OUT - (BOT_CHAMFER - z))
    return r


def build_z_levels():
    """Construct ordered Z levels concentrating resolution in the patterned zone."""
    z_pat_start = Z_BOT_COLLAR
    z_pat_end = HEIGHT - Z_TOP_COLLAR
    levels = [0.0, BOT_CHAMFER]
    # Smooth bottom collar
    levels.extend([z_pat_start * 0.5, z_pat_start])
    # Patterned zone
    for i in range(1, N_Z_PAT):
        levels.append(z_pat_start + (z_pat_end - z_pat_start) * (i / N_Z_PAT))
    levels.append(z_pat_end)
    # Smooth top collar
    levels.extend([
        z_pat_end + Z_TOP_COLLAR * 0.5,
        HEIGHT - TOP_IN_CHAMFER,
        HEIGHT,
    ])
    return levels


def tri_normal(p0, p1, p2):
    ux, uy, uz = p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2]
    vx, vy, vz = p2[0] - p0[0], p2[1] - p0[1], p2[2] - p0[2]
    nx = uy * vz - uz * vy
    ny = uz * vx - ux * vz
    nz = ux * vy - uy * vx
    length = math.sqrt(nx * nx + ny * ny + nz * nz)
    if length > 0.0:
        return (nx / length, ny / length, nz / length)
    return (0.0, 0.0, 0.0)


def write_binary_stl(path, triangles):
    with open(path, "wb") as f:
        header = b"straw-dispenser curvy ogee cup (manifold)"
        f.write(header.ljust(80, b"\x00"))
        f.write(struct.pack("<I", len(triangles)))
        for p0, p1, p2 in triangles:
            n = tri_normal(p0, p1, p2)
            f.write(struct.pack(
                "<12fH",
                n[0], n[1], n[2],
                p0[0], p0[1], p0[2],
                p1[0], p1[1], p1[2],
                p2[0], p2[1], p2[2],
                0,
            ))


def generate_cup_stl(out_path):
    thetas = [2.0 * math.pi * i / N_THETA for i in range(N_THETA)]
    cos_t = [math.cos(t) for t in thetas]
    sin_t = [math.sin(t) for t in thetas]

    z_outer = build_z_levels()
    outer_rings = []
    for z in z_outer:
        ring = []
        for i in range(N_THETA):
            r = outer_radius(thetas[i], z)
            ring.append((r * cos_t[i], r * sin_t[i], z))
        outer_rings.append(ring)

    # Inner cylinder rings (from floor up to top rim with chamfer)
    z_inner = [FLOOR_THICK, HEIGHT - TOP_IN_CHAMFER, HEIGHT]
    r_inner = [R_IN, R_IN, R_IN + TOP_IN_CHAMFER]
    inner_rings = []
    for z, r in zip(z_inner, r_inner):
        inner_rings.append([(r * cos_t[i], r * sin_t[i], z) for i in range(N_THETA)])

    tris = []

    # 1. Outer wall (outward normals: CCW when viewed from outside)
    for k in range(len(outer_rings) - 1):
        r0 = outer_rings[k]
        r1 = outer_rings[k + 1]
        for i in range(N_THETA):
            j = (i + 1) % N_THETA
            tris.append((r0[i], r0[j], r1[j]))
            tris.append((r0[i], r1[j], r1[i]))

    # 2. Top rim annulus (connect outer top ring to inner top ring, normal +Z)
    top_out = outer_rings[-1]
    top_in = inner_rings[-1]
    for i in range(N_THETA):
        j = (i + 1) % N_THETA
        tris.append((top_out[i], top_out[j], top_in[j]))
        tris.append((top_out[i], top_in[j], top_in[i]))

    # 3. Inner wall (inward normals: point toward -r / Z-axis)
    for k in range(len(inner_rings) - 1):
        r0 = inner_rings[k]
        r1 = inner_rings[k + 1]
        for i in range(N_THETA):
            j = (i + 1) % N_THETA
            tris.append((r0[i], r1[j], r0[j]))
            tris.append((r0[i], r1[i], r1[j]))

    # 4. Inner floor cap (at z = FLOOR_THICK, normal +Z)
    center_in = (0.0, 0.0, FLOOR_THICK)
    floor_ring = inner_rings[0]
    for i in range(N_THETA):
        j = (i + 1) % N_THETA
        tris.append((center_in, floor_ring[i], floor_ring[j]))

    # 5. Outer bottom cap (at z = 0.0, normal -Z)
    center_out = (0.0, 0.0, 0.0)
    base_ring = outer_rings[0]
    for i in range(N_THETA):
        j = (i + 1) % N_THETA
        tris.append((center_out, base_ring[j], base_ring[i]))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    write_binary_stl(out_path, tris)
    print(f"Wrote {out_path}: {len(tris)} triangles")


if __name__ == "__main__":
    default_out = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "stl",
        "cup.stl",
    )
    out = sys.argv[1] if len(sys.argv) > 1 else default_out
    generate_cup_stl(out)
