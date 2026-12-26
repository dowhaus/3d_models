#!/usr/bin/env python3
"""Package the 5 straw dispenser STLs into a 2-plate Bambu Studio .3mf (P2S).

Plate 1: cup.stl (centered upright)
Plate 2: lid.stl, lift_tray.stl, knob.stl, post.stl (all flat, 0 supports, 0 brim)

Pure Python stdlib; uses stock Generic PLA @BBL P2S + 0.20mm Standard @BBL P2S.
"""

import json
import os
import struct
import uuid
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STL_DIR = os.path.join(ROOT, "stl")
OUT_3MF = os.path.join(ROOT, "straw_dispenser.3mf")
TEMPLATE_3MF = os.path.join(os.path.dirname(ROOT), "alto-sax-clicker", "alto_sax_clicker.3mf")

# Bambu Lab P2S bed is 256 x 256 mm; Plate 2 sits to the right of Plate 1.
PLATE2_X_OFF = 307.2

# (filename, plate_id, x, y)
PARTS = [
    ("cup.stl",       1, 128.0, 128.0),
    ("post.stl",      2, 128.0,  34.0),
    ("lid.stl",       2,  68.0, 130.0),
    ("lift_tray.stl", 2, 191.0, 130.0),
    ("knob.stl",      2, 128.0, 214.0),
]


def load_stl(path):
    """Load binary or ASCII STL; return deduplicated vertices and tris, centered XY, z_min = 0."""
    size = os.path.getsize(path)
    raw_tris = []
    with open(path, "rb") as f:
        f.read(80)
        n_tris = struct.unpack("<I", f.read(4))[0]
        if 84 + 50 * n_tris == size:
            raw = f.read(50 * n_tris)
            for i in range(n_tris):
                vals = struct.unpack_from("<12fH", raw, i * 50)
                raw_tris.append((
                    (vals[3], vals[4], vals[5]),
                    (vals[6], vals[7], vals[8]),
                    (vals[9], vals[10], vals[11]),
                ))
        else:
            f.seek(0)
            tri = []
            for line in f:
                s = line.decode("ascii", "ignore").strip()
                if s.startswith("vertex "):
                    parts = s.split()
                    tri.append((float(parts[1]), float(parts[2]), float(parts[3])))
                    if len(tri) == 3:
                        raw_tris.append(tuple(tri))
                        tri = []

    vert_map = {}
    verts = []
    tris = []
    for t in raw_tris:
        idxs = []
        for p in t:
            key = (round(p[0], 5), round(p[1], 5), round(p[2], 5))
            idx = vert_map.get(key)
            if idx is None:
                idx = len(verts)
                vert_map[key] = idx
                verts.append(p)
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
    z_max = max(zs) - z0
    return verts, tris, z_max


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

    # Stock P2S Generic PLA + 0.20mm Standard profile settings
    ps["printer_settings_id"] = "Bambu Lab P2S 0.4 nozzle"
    ps["print_settings_id"] = "0.20mm Standard @BBL P2S"
    ps["filament_settings_id"] = ["Generic PLA @BBL P2S"] * len(ps.get("filament_settings_id", [1]))
    ps["curr_bed_type"] = "Textured PEI Plate"
    ps["layer_height"] = "0.2"
    ps["initial_layer_print_height"] = "0.2"
    ps["wall_loops"] = "3"
    ps["bottom_shell_layers"] = "4"
    ps["top_shell_layers"] = "5"
    ps["sparse_infill_density"] = "15%"
    ps["sparse_infill_pattern"] = "gyroid"
    ps["enable_support"] = "0"
    ps["brim_type"] = "no_brim"
    ps["outer_wall_speed"] = ["200", "500", "500"]
    ps["inner_wall_speed"] = ["300", "500", "500"]
    ps["initial_layer_speed"] = ["50", "50", "50"]
    ps["initial_layer_infill_speed"] = ["105", "105", "105"]
    ps["sparse_infill_speed"] = ["270", "500", "500"]
    ps["reduce_crossing_wall"] = "0"
    if "nozzle_temperature" in ps:
        ps["nozzle_temperature"] = ["220"] * len(ps["nozzle_temperature"])
    if "nozzle_temperature_initial_layer" in ps:
        ps["nozzle_temperature_initial_layer"] = ["220"] * len(ps["nozzle_temperature_initial_layer"])
    if "textured_plate_temp" in ps:
        ps["textured_plate_temp"] = ["55"] * len(ps["textured_plate_temp"])
    if "textured_plate_temp_initial_layer" in ps:
        ps["textured_plate_temp_initial_layer"] = ["55"] * len(ps["textured_plate_temp_initial_layer"])
    if "filament_max_volumetric_speed" in ps:
        ps["filament_max_volumetric_speed"] = ["12"] * len(ps["filament_max_volumetric_speed"])
    ps["different_settings_to_system"] = [
        "brim_type;sparse_infill_pattern;wall_loops",
        "", "", "", "", "", "",
    ]
    return json.dumps(ps, indent=2).encode("utf-8")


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
    plate_instances = {1: [], 2: []}
    assemble_items = []
    object_files = {}

    for idx, (fname, plate_id, px, py) in enumerate(PARTS, start=1):
        stl_path = os.path.join(STL_DIR, fname)
        verts, tris, z_max = load_stl(stl_path)

        mesh_id = 2 * idx - 1
        obj_id = 2 * idx
        obj_uuid = f"0000000{idx}-61cb-4c03-9d28-80fed5dfa1dc"
        comp_uuid = f"000{idx}0000-b206-40ff-9872-83e8017abed1"
        item_uuid = f"0000000{obj_id}-b1ec-4553-aec9-835e5b724bb4"
        part_uuid = str(uuid.uuid4())
        rel_path = f"/3D/Objects/object_{idx}.model"
        world_x = px + (PLATE2_X_OFF if plate_id == 2 else 0.0)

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
            f'transform="1 0 0 0 1 0 0 0 1 {world_x:.5f} {py:.5f} 0" printable="1"/>'
        )
        ms_objects.append(
            f'  <object id="{obj_id}">\n'
            f'    <metadata key="name" value="{fname}"/>\n'
            f'    <metadata key="extruder" value="1"/>\n'
            f'    <metadata face_count="{len(tris)}"/>\n'
            f'    <part id="{mesh_id}" subtype="normal_part" uuid="{part_uuid}">\n'
            f'      <metadata key="name" value="{fname}"/>\n'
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
            f'transform="1 0 0 0 1 0 0 0 1 {world_x:.5f} {py:.5f} {z_max/2:.5f}" offset="0 0 0"/>\n'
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
        ' <metadata name="Title">Curvy Ogee Straw Dispenser</metadata>\n'
        ' <resources>\n'
        + "\n".join(main_resources)
        + '\n </resources>\n'
        ' <build p:UUID="2c7c17d8-22b5-4d84-8835-1976022ea369">\n'
        + "\n".join(main_build)
        + '\n </build>\n'
        '</model>'
    ).encode("utf-8")

    plates_xml = []
    for pid, pname in ((1, "Cup (Curvy Ogee)"), (2, "Lid, Tray, Knob and Post")):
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

    print(f"Wrote {OUT_3MF} ({os.path.getsize(OUT_3MF) / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
