#!/usr/bin/env python3
"""Package all 3 tablet mount styles (6 plates) into a Bambu Studio .3mf for P2S.

Plates (256 x 256 mm Textured PEI, 0.4 mm nozzle, Generic PETG @BBL P2S):
  Plate 1: Universal 4-Piece Edge-Clip System (6 parts)
  Plate 2: Adjustable Linked Crossbar Mount (6 parts)
  Plate 3: Fire HD 10 Cradle — 11th/13th Gen (5 parts)
  Plate 4: Fire HD 8 Cradle — 10th/12th Gen (5 parts)
  Plate 5: Generic 10" Android Cradle (5 parts)
  Plate 6: Generic 7" Android Cradle (5 parts)

Pure Python stdlib; uses stock Generic PETG @BBL P2S + 0.20mm Standard @BBL P2S,
3 walls, 20% gyroid infill, zero supports, no brim.
"""

import json
import math
import os
import shutil
import struct
import subprocess
import tempfile
import uuid
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STL_DIR = os.path.join(ROOT, "stl")
OUT_3MF = os.path.join(ROOT, "Tablet_Mount_System_PETG.3mf")
TEMPLATE_3MF = os.path.join(os.path.dirname(ROOT), "rv-kitchen-tech-rack", "RV_Kitchen_Tech_Rack_PETG.3mf")

# Bambu Lab P2S bed is 256 x 256 mm; multi-plate spacing is 307.2 mm (1.2 * 256).
# For 6 plates, Bambu Studio uses a 3-column x 2-row grid (0..2 across, 0..-1 down).
PLATE_STEP = 307.2
PLATE_COLS = 3

PLATES = [
    (1, "1 - Universal Edge Clips (7-10 in)"),
    (2, "2 - Adjustable Linked Crossbar (7-10 in)"),
    (3, "3 - Fire HD 10 Cradle (11th-13th Gen)"),
    (4, "4 - Fire HD 8 Cradle (10th-12th Gen)"),
    (5, "5 - Generic 10 in Android Cradle"),
    (6, "6 - Generic 7 in Android Cradle"),
]

# (stl_filename, display_name, plate_id, x_mm, y_mm, rot_z_deg, brim_mm)
PARTS = [
    # Plate 1: Universal 4-Piece Edge Clips (2x bottom, 2x side, 1x top base, 1x top latch)
    ("clip_bottom.stl",          "clip_bottom_1",          1,  68.0,  86.0,  0, 0),
    ("clip_bottom.stl",          "clip_bottom_2",          1, 114.0,  86.0,  0, 0),
    ("clip_side.stl",            "clip_side_1",            1, 160.0,  86.0,  0, 0),
    ("clip_side.stl",            "clip_side_2",            1, 204.0,  86.0,  0, 0),
    ("clip_top_base.stl",        "clip_top_base",          1,  90.0, 166.0,  0, 0),
    ("top_latch_univ.stl",       "top_latch_univ",         1, 182.0, 166.0,  0, 0),

    # Plate 2: Adjustable Linked Crossbar (7"-10", zero fridge drift)
    ("crossbar_spine.stl",       "crossbar_spine",         2, 100.0, 100.0,  0, 0),
    ("crossbar_carrier.stl",     "crossbar_carrier",       2, 214.0,  92.0,  0, 0),
    ("crossbar_wing_l.stl",      "crossbar_wing_l",        2,  74.0, 188.0,  0, 5),
    ("crossbar_wing_r.stl",      "crossbar_wing_r",        2, 186.0, 188.0,  0, 5),
    ("top_latch_univ.stl",       "crossbar_latch",         2,  96.0, 224.0,  0, 0),
    ("crossbar_pins.stl",        "crossbar_pins",          2, 184.0, 217.0, 90, 4),

    # Plate 3: Fire HD 10 Cradle (11th/13th Gen, 247 x 166 mm)
    ("fire_hd_10_backplate.stl", "fire_hd_10_backplate",   3,  98.0, 128.0, 90, 0),
    ("fire_hd_10_wing_l.stl",    "fire_hd_10_wing_l",      3, 204.5,  82.0, 90, 4),
    ("fire_hd_10_wing_r.stl",    "fire_hd_10_wing_r",      3, 233.0,  82.0, 90, 4),
    ("fire_hd_10_latch.stl",     "fire_hd_10_latch",       3, 216.0, 184.0, 90, 0),
    ("cradle_pins.stl",          "fire_hd_10_pins",        3, 218.0, 222.0, 90, 4),

    # Plate 4: Fire HD 8 Cradle (10th/12th Gen, 202 x 137.3 mm)
    ("fire_hd_8_backplate.stl",  "fire_hd_8_backplate",    4, 100.0, 108.0,  0, 0),
    ("fire_hd_8_wing_l.stl",     "fire_hd_8_wing_l",       4,  70.0, 212.0,  0, 5),
    ("fire_hd_8_wing_r.stl",     "fire_hd_8_wing_r",       4, 186.0, 212.0,  0, 5),
    ("fire_hd_8_latch.stl",      "fire_hd_8_latch",        4, 216.0, 128.0, 90, 0),
    ("cradle_pins.stl",          "fire_hd_8_pins",         4, 216.0,  62.0,  0, 4),

    # Plate 5: Generic 10" Android Cradle (~244 x 162 mm)
    ("generic_10_backplate.stl", "generic_10_backplate",   5,  98.0, 128.0, 90, 0),
    ("generic_10_wing_l.stl",    "generic_10_wing_l",      5, 204.0,  82.0, 90, 4),
    ("generic_10_wing_r.stl",    "generic_10_wing_r",      5, 233.0,  82.0, 90, 4),
    ("generic_10_latch.stl",     "generic_10_latch",       5, 216.0, 184.0, 90, 0),
    ("cradle_pins.stl",          "generic_10_pins",        5, 218.0, 222.0, 90, 4),

    # Plate 6: Generic 7" Android Cradle (~188 x 118 mm)
    ("generic_7_backplate.stl",  "generic_7_backplate",    6,  98.0, 102.0,  0, 0),
    ("generic_7_wing_l.stl",     "generic_7_wing_l",       6,  74.0, 202.0,  0, 5),
    ("generic_7_wing_r.stl",     "generic_7_wing_r",       6, 184.0, 202.0,  0, 5),
    ("generic_7_latch.stl",      "generic_7_latch",        6, 210.0, 124.0, 90, 0),
    ("cradle_pins.stl",          "generic_7_pins",         6, 210.0,  62.0,  0, 4),
]


def load_stl(path, rot_z_deg=0):
    """Load binary STL, apply optional Z rotation, center XY, set z_min = 0."""
    size = os.path.getsize(path)
    raw_tris = []
    with open(path, "rb") as f:
        f.read(80)
        n_tris = struct.unpack("<I", f.read(4))[0]
        assert 84 + 50 * n_tris == size, f"Expected binary STL: {path}"
        raw = f.read(50 * n_tris)
        for i in range(n_tris):
            v = struct.unpack_from("<12fH", raw, i * 50)
            raw_tris.append((
                (v[3], v[4], v[5]),
                (v[6], v[7], v[8]),
                (v[9], v[10], v[11]),
            ))

    rad = math.radians(rot_z_deg)
    c, s = math.cos(rad), math.sin(rad)

    vert_map = {}
    verts = []
    tris = []
    for t in raw_tris:
        idxs = []
        for x, y, z in t:
            if rot_z_deg:
                rx = x * c - y * s
                ry = x * s + y * c
            else:
                rx, ry = x, y
            key = (round(rx, 5), round(ry, 5), round(z, 5))
            idx = vert_map.get(key)
            if idx is None:
                idx = len(verts)
                vert_map[key] = idx
                verts.append((rx, ry, z))
            idxs.append(idx)
        if idxs[0] != idxs[1] and idxs[1] != idxs[2] and idxs[2] != idxs[0]:
            tris.append(tuple(idxs))

    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]
    cx = 0.5 * (min(xs) + max(xs))
    cy = 0.5 * (min(ys) + max(ys))
    z0 = min(zs)
    verts = [(v[0] - cx, v[1] - cy, v[2] - z0) for v in verts]
    bbox = (max(xs) - min(xs), max(ys) - min(ys), max(zs) - z0)
    return verts, tris, bbox


def object_model_xml(obj_id, obj_uuid, verts, tris):
    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<model unit="millimeter" xml:lang="en-US" '
        'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
        'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
        'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
        'requiredextensions="p">',
        ' <metadata name="BambuStudio:3mfVersion">1</metadata>',
        ' <resources>',
        f'  <object id="{obj_id}" p:UUID="{obj_uuid}" type="model">',
        '   <mesh>',
        '    <vertices>',
    ]
    for x, y, z in verts:
        lines.append(f'     <vertex x="{x:.5f}" y="{y:.5f}" z="{z:.5f}"/>')
    lines.append('    </vertices>')
    lines.append('    <triangles>')
    for v1, v2, v3 in tris:
        lines.append(f'     <triangle v1="{v1}" v2="{v2}" v3="{v3}"/>')
    lines.extend([
        '    </triangles>',
        '   </mesh>',
        '  </object>',
        ' </resources>',
        ' <build/>',
        '</model>',
    ])
    return "\n".join(lines).encode("utf-8")


def build_project_settings():
    with zipfile.ZipFile(TEMPLATE_3MF) as z:
        ps = json.loads(z.read("Metadata/project_settings.config").decode("utf-8"))

    ps["printer_settings_id"] = "Bambu Lab P2S 0.4 nozzle"
    ps["print_settings_id"] = "0.20mm Standard @BBL P2S"
    ps["filament_settings_id"] = ["Generic PETG @BBL P2S"] * len(ps.get("filament_settings_id", [1]))
    ps["curr_bed_type"] = "Textured PEI Plate"
    ps["layer_height"] = "0.2"
    ps["initial_layer_print_height"] = "0.2"
    ps["wall_loops"] = "3"
    ps["bottom_shell_layers"] = "4"
    ps["top_shell_layers"] = "5"
    ps["sparse_infill_density"] = "20%"
    ps["sparse_infill_pattern"] = "gyroid"
    ps["enable_support"] = "0"
    ps["brim_type"] = "no_brim"
    return json.dumps(ps, indent=2).encode("utf-8")


def plate_origin(plate_id):
    col = (plate_id - 1) % PLATE_COLS
    row = (plate_id - 1) // PLATE_COLS
    return col * PLATE_STEP, -row * PLATE_STEP


def main():
    content_types = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
 <Default Extension="png" ContentType="image/png"/>
 <Default Extension="gcode" ContentType="text/x.gcode"/>
</Types>""".encode("utf-8")

    root_rels = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>""".encode("utf-8")

    model_rels_lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
    ]
    main_resources = []
    main_build = []
    ms_objects = []
    plate_instances = {pid: [] for pid, _ in PLATES}
    assemble_items = []
    object_files = {}

    for idx, (fname, disp_name, plate_id, px, py, rot_z, brim_mm) in enumerate(PARTS, start=1):
        stl_path = os.path.join(STL_DIR, fname)
        verts, tris, (dx, dy, dz) = load_stl(stl_path, rot_z_deg=rot_z)

        # Verify P2S bed margin [10..246, 12..246] including any per-object outer brim
        x0, x1 = px - dx / 2 - brim_mm, px + dx / 2 + brim_mm
        y0, y1 = py - dy / 2 - brim_mm, py + dy / 2 + brim_mm
        assert 10.0 <= x0 and x1 <= 246.0 and 12.0 <= y0 and y1 <= 246.0, (
            f"Plate {plate_id} {disp_name} outside P2S margin (w/ {brim_mm}mm brim): "
            f"X=[{x0:.1f},{x1:.1f}] Y=[{y0:.1f},{y1:.1f}]"
        )

        mesh_id = 2 * idx - 1
        obj_id = 2 * idx
        obj_uuid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"tablet-mount-obj-{idx}"))
        comp_uuid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"tablet-mount-comp-{idx}"))
        item_uuid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"tablet-mount-item-{idx}"))
        part_uuid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"tablet-mount-part-{idx}"))
        rel_path = f"/3D/Objects/object_{idx}.model"
        ox, oy = plate_origin(plate_id)
        wx = px + ox
        wy = py + oy

        model_rels_lines.append(
            f' <Relationship Target="{rel_path}" Id="rel-{idx}" '
            'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
        )
        object_files[rel_path.lstrip("/")] = object_model_xml(mesh_id, comp_uuid, verts, tris)

        main_resources.append(
            f'  <object id="{obj_id}" p:UUID="{obj_uuid}" type="model">\n'
            f'   <components>\n'
            f'    <component p:path="{rel_path}" objectid="{mesh_id}" p:UUID="{comp_uuid}" '
            f'transform="1 0 0 0 1 0 0 0 1 0 0 0"/>\n'
            f'   </components>\n'
            f'  </object>'
        )
        main_build.append(
            f'  <item objectid="{obj_id}" p:UUID="{item_uuid}" '
            f'transform="1 0 0 0 1 0 0 0 1 {wx:.5f} {wy:.5f} 0" printable="1"/>'
        )
        brim_meta = (
            f'    <metadata key="brim_type" value="outer_only"/>\n'
            f'    <metadata key="brim_width" value="{brim_mm}"/>\n'
            if brim_mm > 0
            else ""
        )
        ms_objects.append(
            f'  <object id="{obj_id}">\n'
            f'    <metadata key="name" value="{disp_name}"/>\n'
            f'    <metadata key="extruder" value="1"/>\n'
            f'    <metadata face_count="{len(tris)}"/>\n'
            f'{brim_meta}'
            f'    <part id="{mesh_id}" subtype="normal_part" uuid="{part_uuid}">\n'
            f'      <metadata key="name" value="{disp_name}"/>\n'
            f'      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
            f'      <metadata key="source_file" value="{fname}"/>\n'
            f'      <metadata key="source_object_id" value="0"/>\n'
            f'      <metadata key="source_volume_id" value="0"/>\n'
            f'      <metadata key="source_offset_x" value="0"/>\n'
            f'      <metadata key="source_offset_y" value="0"/>\n'
            f'      <metadata key="source_offset_z" value="0"/>\n'
            f'      <mesh_stat face_count="{len(tris)}" edges_fixed="0" degenerate_facets="0" '
            f'facets_removed="0" facets_reversed="0" backwards_edges="0"/>\n'
            f'    </part>\n'
            f'  </object>'
        )
        plate_instances[plate_id].append(
            f'    <model_instance>\n'
            f'      <metadata key="object_id" value="{obj_id}"/>\n'
            f'      <metadata key="instance_id" value="0"/>\n'
            f'      <metadata key="identify_id" value="{100 + idx * 11}"/>\n'
            f'    </model_instance>'
        )
        assemble_items.append(
            f'    <assemble_item object_id="{obj_id}" instance_id="0" '
            f'transform="1 0 0 0 1 0 0 0 1 {wx:.5f} {wy:.5f} {dz/2:.5f}" offset="0 0 0"/>\n'
            f'    <assemble_item object_id="{obj_id}" volume_id="0" '
            f'transform="1 0 0 0 1 0 0 0 1 0 0 0"/>'
        )

    model_rels_lines.append("</Relationships>")
    model_rels = "\n".join(model_rels_lines).encode("utf-8")

    main_model = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<model unit="millimeter" xml:lang="en-US" '
        'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
        'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
        'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
        'requiredextensions="p">\n'
        ' <metadata name="Application">BambuStudio-02.09.02.65</metadata>\n'
        ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
        ' <metadata name="Title">Universal Minimal Tablet Mount System</metadata>\n'
        ' <resources>\n'
        + "\n".join(main_resources)
        + '\n </resources>\n'
        ' <build p:UUID="9a11e500-22b5-4d84-8835-1976022ea369">\n'
        + "\n".join(main_build)
        + '\n </build>\n'
        '</model>'
    ).encode("utf-8")

    plates_xml = []
    for pid, pname in PLATES:
        plates_xml.append(
            f'  <plate>\n'
            f'    <metadata key="plater_id" value="{pid}"/>\n'
            f'    <metadata key="plater_name" value="{pname}"/>\n'
            f'    <metadata key="locked" value="false"/>\n'
            f'    <metadata key="filament_map_mode" value="Auto For Flush"/>\n'
            + "\n".join(plate_instances[pid])
            + '\n  </plate>'
        )

    model_settings = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<config>\n'
        + "\n".join(ms_objects)
        + "\n"
        + "\n".join(plates_xml)
        + '\n  <assemble>\n'
        + "\n".join(assemble_items)
        + '\n  </assemble>\n'
        '</config>'
    ).encode("utf-8")

    project_settings = build_project_settings()
    cut_info = b'<?xml version="1.0" encoding="utf-8"?>\n<objects>\n</objects>\n'

    with zipfile.ZipFile(OUT_3MF, "w", compression=zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", root_rels)
        z.writestr("3D/3dmodel.model", main_model)
        z.writestr("3D/_rels/3dmodel.model.rels", model_rels)
        for path, data in object_files.items():
            z.writestr(path, data)
        z.writestr("Metadata/model_settings.config", model_settings)
        z.writestr("Metadata/project_settings.config", project_settings)
        z.writestr("Metadata/cut_information.xml", cut_info)

    # Canonicalize via Bambu Studio CLI so --slice 0 --outputdir passes cleanly
    bs = "/Applications/BambuStudio.app/Contents/MacOS/BambuStudio"
    if os.path.exists(bs):
        with tempfile.TemporaryDirectory() as td:
            canon = os.path.join(td, "canon.3mf")
            subprocess.run([bs, "--export-3mf", canon, OUT_3MF], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            shutil.move(canon, OUT_3MF)

    print(f"Wrote {OUT_3MF} ({os.path.getsize(OUT_3MF) / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
