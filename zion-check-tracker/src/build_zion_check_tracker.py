#!/usr/bin/env python3
"""Build the Zion Check Tracker v5 PETG and PLA deliverables plus compact fit tests.

Outputs at project root:
  Zion_Check_Tracker_PETG.3mf       (6 plates: core, full base, faceplates, axles+caps, cards-only base, minimal base)
  Zion_Check_Tracker_PLA.3mf        (same 6 plates configured with stock Generic PLA @BBL P2S)
  Zion_Check_Tracker_Test_PETG.3mf  (1 plate: shortened 100%-scale test core, 1 faceplate, 1 axle, 1 snug cap)
  Zion_Check_Tracker_Test_PLA.3mf   (same 1-plate fit test configured with stock Generic PLA @BBL P2S)

STLs exported into stl/:
  barrel_core.stl, base.stl, base_cards_only.stl, base_minimal.stl,
  axle_plug.stl, bearing_cap.stl,
  faceplate_body_0..6.stl, faceplate_letters_0..6.stl,
  test_core.stl, test_plate_body.stl, test_plate_letters.stl

Uses stock Bambu Studio profiles:
  - Filament: Generic PETG @BBL P2S / Generic PLA @BBL P2S (all 5 slots; slot 1 red, slot 3 blue)
  - Process:  0.20mm Standard @BBL P2S (with brim_width=0, enable_support=0)
"""
import collections
import glob
import json
import os
import re
import subprocess
import uuid
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SCAD = os.path.join(HERE, "zion_check_tracker_v5.scad")
STL_DIR = os.path.join(ROOT, "stl")

OUT_MAIN = os.path.join(ROOT, "Zion_Check_Tracker_PETG.3mf")
OUT_TEST = os.path.join(ROOT, "Zion_Check_Tracker_Test_PETG.3mf")

# Template for Bambu Studio machine/3MF boilerplate (uses existing archive or root file)
TEMPLATE_CANDIDATES = [
    os.path.join(ROOT, "Zion_Check_Tracker_PETG.3mf"),
    os.path.join(ROOT, "Zion_Check_Tracker_NotebookPen_v12_PETG_flatback.3mf"),
    os.path.join(ROOT, "archive", "Zion_Check_Tracker_NotebookPen_v12_PETG_flatback.3mf"),
]

BBL_FILAMENT_DIR = "/Applications/BambuStudio.app/Contents/Resources/profiles/BBL/filament"
BBL_PROCESS_DIR = "/Applications/BambuStudio.app/Contents/Resources/profiles/BBL/process"

PROCESS_NAME = "0.20mm Standard @BBL P2S"
FILAMENT_COUNT = 5

MATERIALS = [
    {
        "label": "PETG",
        "filament_name": "Generic PETG @BBL P2S",
        "filament_id": "GFG99",
        "main_out": os.path.join(ROOT, "Zion_Check_Tracker_PETG.3mf"),
        "test_out": os.path.join(ROOT, "Zion_Check_Tracker_Test_PETG.3mf"),
    },
    {
        "label": "PLA",
        "filament_name": "Generic PLA @BBL P2S",
        "filament_id": "GFL99",
        "main_out": os.path.join(ROOT, "Zion_Check_Tracker_PLA.3mf"),
        "test_out": os.path.join(ROOT, "Zion_Check_Tracker_Test_PLA.3mf"),
    },
]

# Bambu Studio lays out plates in a row-major 3-column grid (step = 256 * 1.2 = 307.2 mm)
PLATE_ORIGINS = {
    1: (0.0, 0.0),
    2: (307.2, 0.0),
    3: (614.4, 0.0),
    4: (0.0, -307.2),
    5: (307.2, -307.2),
    6: (614.4, -307.2),
    7: (0.0, -614.4),
    8: (307.2, -614.4),
}

# Constants mirrored from zion_check_tracker_v5.scad for automated geometry checks
PLATE_LEN = 118.6
PLATE_W = 25.4
PLATE_T = 1.20
TEST_PLATE_LEN = 62.6

TRAVEL_SCALE = 0.70
TRAVEL_BARREL_LEN = 124.0 * TRAVEL_SCALE
TRAVEL_SIDE_OUT = 2 * (34.0 * TRAVEL_SCALE) * 0.4338837391175581  # 2 * R_OUT * sin(180/7)
TRAVEL_PLATE_W = (TRAVEL_SIDE_OUT - 3.0) - 0.6
TRAVEL_PLATE_LEN = (TRAVEL_BARREL_LEN - 2 * 1.8 - 1.20) - 0.6


def fmt(v):
    return "%.8f" % v


def stable_uuid(key):
    return str(uuid.uuid5(uuid.NAMESPACE_DNS, "zion-check-tracker-v5:" + key))


def find_template():
    for cand in TEMPLATE_CANDIDATES:
        if os.path.exists(cand):
            return cand
    raise RuntimeError("No baseline 3MF template found in: %s" % TEMPLATE_CANDIDATES)


def read_stl(path):
    verts, tris, tri = [], [], []
    with open(path, "r", encoding="utf-8") as fh:
        for line in fh:
            s = line.strip()
            if not s.startswith("vertex"):
                continue
            tri.append(len(verts))
            verts.append(tuple(float(x) for x in s.split()[1:4]))
            if len(tri) == 3:
                tris.append(tuple(tri))
                tri = []
    if tri or not tris:
        raise RuntimeError("Invalid ASCII STL: " + path)
    return verts, tris


def weld_verts_tris(verts, tris):
    lookup, welded, remap = {}, [], {}
    for idx, (x, y, z) in enumerate(verts):
        k = (fmt(0.0 if x == 0 else x),
             fmt(0.0 if y == 0 else y),
             fmt(0.0 if z == 0 else z))
        if k not in lookup:
            lookup[k] = len(welded)
            welded.append((0.0 if x == 0 else x,
                           0.0 if y == 0 else y,
                           0.0 if z == 0 else z))
        remap[idx] = lookup[k]
    wtris = [tuple(remap[i] for i in t) for t in tris]
    return welded, wtris


def signed_volume(verts, tris):
    total = 0.0
    for a, b, c in tris:
        A, B, C = verts[a], verts[b], verts[c]
        total += (A[0] * (B[1] * C[2] - B[2] * C[1])
                  - A[1] * (B[0] * C[2] - B[2] * C[0])
                  + A[2] * (B[0] * C[1] - B[1] * C[0])) / 6.0
    return total


def horizontal_area(verts, tris, z):
    area = 0.0
    for a, b, c in tris:
        A, B, C = verts[a], verts[b], verts[c]
        if abs(A[2] - z) < 1e-5 and abs(B[2] - z) < 1e-5 and abs(C[2] - z) < 1e-5:
            area += abs((B[0] - A[0]) * (C[1] - A[1])
                        - (C[0] - A[0]) * (B[1] - A[1])) / 2.0
    return area


def validate_mesh(label, verts, tris):
    edges = collections.Counter()
    for a, b, c in tris:
        for u, v in [(a, b), (b, c), (c, a)]:
            edges[tuple(sorted((u, v)))] += 1
    open_edges = sum(c == 1 for c in edges.values())
    nonman = sum(c > 2 for c in edges.values())
    vol = signed_volume(verts, tris)
    if vol < 0:
        tris = [(a, c, b) for a, b, c in tris]
        vol = -vol
    if open_edges or nonman or vol <= 0:
        raise RuntimeError(
            "%s invalid mesh: open=%d nonman=%d vol=%.3f" % (label, open_edges, nonman, vol))
    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]
    bbox = (min(xs), max(xs), min(ys), max(ys), min(zs), max(zs))
    return verts, tris, vol, bbox


def build_object_model_xml(verts, tris, obj_id, uuid_str):
    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<model unit="millimeter" xml:lang="en-US" '
        'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
        'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
        'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
        'requiredextensions="p">',
        ' <metadata name="BambuStudio:3mfVersion">1</metadata>',
        ' <resources>',
        '  <object id="%d" p:UUID="%s" type="model">' % (obj_id, uuid_str),
        '   <mesh>',
        '    <vertices>',
    ]
    lines += ['     <vertex x="%s" y="%s" z="%s"/>' % (fmt(x), fmt(y), fmt(z))
              for x, y, z in verts]
    lines += [
        '    </vertices>',
        '    <triangles>',
    ]
    lines += ['     <triangle v1="%d" v2="%d" v3="%d"/>' % t for t in tris]
    lines += [
        '    </triangles>',
        '   </mesh>',
        '  </object>',
        ' </resources>',
        '</model>',
    ]
    return "\n".join(lines).encode("utf-8")


def export_stl(name, part, extra_defs=None):
    os.makedirs(STL_DIR, exist_ok=True)
    path = os.path.join(STL_DIR, name)
    cmd = ["openscad", "-o", path, "-D", 'PART="%s"' % part]
    if extra_defs:
        for k, v in extra_defs.items():
            cmd.extend(["-D", "%s=%s" % (k, v)])
    cmd.append(SCAD)
    subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    verts, tris = read_stl(path)
    verts, tris = weld_verts_tris(verts, tris)
    verts, tris, vol, bbox = validate_mesh(name, verts, tris)
    print("%-26s %6d tris  vol=%10.2f mm3  X[%.2f,%.2f] Y[%.2f,%.2f] Z[%.2f,%.2f]"
          % (name, len(tris), vol, *bbox))
    return {"file": name, "verts": verts, "tris": tris, "vol": vol, "bbox": bbox}


def load_profile_index(directory):
    index = {}
    for path in glob.glob(directory + "/**/*.json", recursive=True):
        try:
            with open(path, "r", encoding="utf-8") as fh:
                data = json.load(fh)
        except Exception:
            continue
        name = data.get("name")
        if name:
            index.setdefault(name, data)
    return index


def resolve_profile(index, name):
    values = {}
    seen = set()
    chain = []
    skip = {"inherits", "name", "from", "setting_id", "instantiation",
            "version", "type", "description", "compatible_printers", "include"}
    while name and name not in seen:
        seen.add(name)
        chain.append(name)
        data = index.get(name, {})
        for k, v in data.items():
            if k not in skip:
                values.setdefault(k, v)
        for inc in data.get("include", []):
            inc_data = index.get(inc, {})
            for k, v in inc_data.items():
                if k not in skip:
                    values.setdefault(k, v)
        name = data.get("inherits")
    return values, chain


def expand_filament_list(values, size):
    if not isinstance(values, list):
        return [str(values)] * size
    if len(values) == size:
        return [str(v) for v in values]
    if len(values) == 1:
        return [str(values[0])] * size
    if size % len(values) == 0:
        return [str(v) for v in values] * (size // len(values))
    if len(values) > size:
        return [str(v) for v in values[:size]]
    return [str(v) for v in values] + [str(values[-1])] * (size - len(values))


def broaden_nil(group):
    if "nil" not in group:
        return group
    base = next((v for v in group if v != "nil"), group[0])
    return [base if v == "nil" else v for v in group]


def build_stock_config(template_cfg_bytes, filament_name, filament_id):
    """Apply stock filament + 0.20mm Standard @BBL P2S onto template config."""
    cfg = json.loads(template_cfg_bytes.decode("utf-8"))
    fil_idx = load_profile_index(BBL_FILAMENT_DIR)
    proc_idx = load_profile_index(BBL_PROCESS_DIR)

    fil_prof, fchain = resolve_profile(fil_idx, filament_name)
    proc, pchain = resolve_profile(proc_idx, PROCESS_NAME)
    print("Stock filament chain:", " -> ".join(fchain))
    print("Stock process chain: ", " -> ".join(pchain))

    # Apply stock process settings (matching existing config key format)
    for k, v in proc.items():
        if k not in cfg:
            continue
        if isinstance(cfg[k], list):
            cfg[k] = [str(x) for x in v] if isinstance(v, list) else [str(v)] * len(cfg[k])
        else:
            cfg[k] = str(v[0]) if isinstance(v, list) else str(v)

    # Apply stock filament settings uniformly across all 5 AMS slots
    for k, v in fil_prof.items():
        cur = cfg.get(k)
        if not isinstance(cur, list):
            continue
        size = len(cur) // FILAMENT_COUNT
        if size * FILAMENT_COUNT != len(cur) or size == 0:
            continue
        group = expand_filament_list(v, size)
        if "nil" not in cur:
            group = broaden_nil(group)
        cfg[k] = group * FILAMENT_COUNT

    # Preset identities & clean overrides (only brim_width=0, enable_support=0)
    cfg["print_settings_id"] = PROCESS_NAME
    cfg["filament_settings_id"] = [filament_name] * FILAMENT_COUNT
    cfg["filament_vendor"] = ["Generic"] * FILAMENT_COUNT
    cfg["filament_ids"] = [filament_id] * FILAMENT_COUNT
    cfg["brim_width"] = "0"
    cfg["brim_type"] = "no_brim"
    cfg["enable_support"] = "0"
    cfg["enable_prime_tower"] = "1"
    cfg["wipe_tower_x"] = ["205.000", "205.000"]
    cfg["wipe_tower_y"] = ["40.000", "40.000"]
    cfg["different_settings_to_system"] = [
        "brim_type;brim_width;enable_support", "", "", "", "", "", ""
    ]
    return json.dumps(cfg, indent=4, ensure_ascii=False).encode("utf-8")


def write_zip(path, entries, order):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as zf:
        for name in order:
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o600 << 16
            zf.writestr(info, entries[name])


def build_3mf(out_path, plates_spec, template_bytes_map, filament_name, filament_id):
    forbidden = set('<>:/\\|?*"')
    for p in plates_spec:
        if any(c in forbidden for c in p["name"]):
            raise ValueError("Invalid character in plate name: %r" % p["name"])
        for obj in p["objects"]:
            if any(c in forbidden for c in obj["name"]):
                raise ValueError("Invalid character in object name: %r" % obj["name"])
            for part in obj["parts"]:
                if any(c in forbidden for c in part["name"]):
                    raise ValueError("Invalid character in part name: %r" % part["name"])
    """Assemble a valid multi-plate Bambu Studio 3MF from plates_spec.

    plates_spec: list of dicts:
      {
        "id": int (1..4),
        "name": str,
        "objects": [
          {
            "name": str,
            "extruder": int,
            "pos": (local_x, local_y, local_z),
            "wall_generator": "arachne" | "classic",
            "parts": [{"name": str, "extruder": int, "mesh": dict}, ...]
          }, ...
        ]
      }
    """
    entries = {}
    order = []

    # Static boilerplate from template
    for name in ["[Content_Types].xml", "_rels/.rels", "Metadata/slice_info.config",
                 "Metadata/cut_information.xml"]:
        if name in template_bytes_map:
            entries[name] = template_bytes_map[name]
            order.append(name)

    entries["Metadata/project_settings.config"] = build_stock_config(
        template_bytes_map["Metadata/project_settings.config"],
        filament_name, filament_id)
    order.append("Metadata/project_settings.config")

    # Thumbnails (copy plate_1 placeholders per plate; Bambu regenerates on open/save)
    for p in plates_spec:
        pid = p["id"]
        for tmpl_key, out_key in [
            ("Metadata/plate_1.png", "Metadata/plate_%d.png" % pid),
            ("Metadata/plate_no_light_1.png", "Metadata/plate_no_light_%d.png" % pid),
            ("Metadata/top_1.png", "Metadata/top_%d.png" % pid),
            ("Metadata/pick_1.png", "Metadata/pick_%d.png" % pid),
            ("Metadata/plate_1_small.png", "Metadata/plate_%d_small.png" % pid),
        ]:
            entries[out_key] = template_bytes_map[tmpl_key]
            order.append(out_key)

    entries["Metadata/filament_sequence.json"] = json.dumps(
        {"plate_%d" % p["id"]: {"nozzle_sequence": [], "optimal_assignment": [], "sequence": []}
         for p in plates_spec},
        separators=(",", ":")
    ).encode("utf-8")
    order.append("Metadata/filament_sequence.json")

    # Assign sequential IDs (part mesh ids = odd, wrapper object ids = even)
    next_id = 1
    rels = []
    res_objects = []
    build_items = []
    ms_objects = []
    ms_assemble = []
    ms_plates = []

    for p in plates_spec:
        pid = p["id"]
        ox, oy = PLATE_ORIGINS[pid]
        plate_instances = []

        for obj in p["objects"]:
            parts_meta = []
            components_xml = []
            total_faces = 0
            for part in obj["parts"]:
                part_id = next_id
                next_id += 1
                mesh = part["mesh"]
                mesh_path = "3D/Objects/object_%d.model" % part_id
                part_uuid = stable_uuid("part:%s:%d:%s" % (out_path, part_id, part["name"]))
                obj_inner_uuid = stable_uuid("inner:%s:%d" % (out_path, part_id))

                entries[mesh_path] = build_object_model_xml(
                    mesh["verts"], mesh["tris"], part_id, obj_inner_uuid)
                order.append(mesh_path)
                rels.append(
                    ' <Relationship Target="/%s" Id="rel-%d" '
                    'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
                    % (mesh_path, len(rels) + 1))
                components_xml.append(
                    '    <component p:path="/%s" objectid="%d" p:UUID="%s" '
                    'transform="1 0 0 0 1 0 0 0 1 0 0 0"/>'
                    % (mesh_path, part_id, part_uuid))

                fc = len(mesh["tris"])
                total_faces += fc
                parts_meta.append(
                    '  <part id="%d" subtype="normal_part" uuid="%s">\n'
                    '   <metadata key="name" value="%s"/>\n'
                    '   <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                    '   <metadata key="source_file" value="%s"/>\n'
                    '   <metadata key="source_object_id" value="0"/>\n'
                    '   <metadata key="source_volume_id" value="0"/>\n'
                    '   <metadata key="source_offset_x" value="0"/>\n'
                    '   <metadata key="source_offset_y" value="0"/>\n'
                    '   <metadata key="source_offset_z" value="0"/>\n'
                    '   <metadata key="extruder" value="%d"/>\n'
                    '   <mesh_stat face_count="%d" edges_fixed="0" degenerate_facets="0" '
                    'facets_removed="0" facets_reversed="0" backwards_edges="0"/>\n'
                    '  </part>'
                    % (part_id, part_uuid, part["name"], mesh["file"], part["extruder"], fc))

            wrap_id = next_id
            next_id += 1
            wrap_uuid = stable_uuid("wrap:%s:%d:%s" % (out_path, wrap_id, obj["name"]))
            lx, ly, lz = obj["pos"]
            gx, gy, gz = ox + lx, oy + ly, lz
            tstr = "1.00000000 0.00000000 0.00000000 0.00000000 1.00000000 0.00000000 0.00000000 0.00000000 1.00000000 %s %s %s" % (
                fmt(gx), fmt(gy), fmt(gz))

            res_objects.append(
                '  <object id="%d" p:UUID="%s" type="model">\n'
                '   <components>\n'
                '%s\n'
                '   </components>\n'
                '  </object>' % (wrap_id, wrap_uuid, "\n".join(components_xml)))
            build_items.append(
                '  <item objectid="%d" p:UUID="%s" transform="%s" printable="1"/>'
                % (wrap_id, wrap_uuid, tstr))

            wg = obj.get("wall_generator", "arachne")
            ms_objects.append(
                ' <object id="%d">\n'
                '  <metadata key="name" value="%s"/>\n'
                '  <metadata key="extruder" value="%d"/>\n'
                '  <metadata face_count="%d"/>\n'
                '  <metadata key="enable_support" value="0"/>\n'
                '  <metadata key="wall_generator" value="%s"/>\n'
                '%s\n'
                ' </object>'
                % (wrap_id, obj["name"], obj["extruder"], total_faces, wg, "\n".join(parts_meta)))
            ms_assemble.append(
                '  <assemble_item object_id="%d" instance_id="0" transform="%s" offset="0 0 0"/>'
                % (wrap_id, tstr))
            plate_instances.append(
                '  <model_instance>\n'
                '   <metadata key="object_id" value="%d"/>\n'
                '   <metadata key="instance_id" value="0"/>\n'
                '   <metadata key="identify_id" value="%d"/>\n'
                '  </model_instance>' % (wrap_id, 10000 + wrap_id * 10))

        ms_plates.append(
            ' <plate>\n'
            '  <metadata key="plater_id" value="%d"/>\n'
            '  <metadata key="plater_name" value="%s"/>\n'
            '  <metadata key="locked" value="false"/>\n'
            '  <metadata key="filament_map_mode" value="Auto For Flush"/>\n'
            '  <metadata key="gcode_file" value=""/>\n'
            '  <metadata key="thumbnail_file" value="Metadata/plate_%d.png"/>\n'
            '  <metadata key="thumbnail_no_light_file" value="Metadata/plate_no_light_%d.png"/>\n'
            '  <metadata key="top_file" value="Metadata/top_%d.png"/>\n'
            '  <metadata key="pick_file" value="Metadata/pick_%d.png"/>\n'
            '%s\n'
            ' </plate>' % (pid, p["name"], pid, pid, pid, pid, "\n".join(plate_instances)))

    entries["3D/_rels/3dmodel.model.rels"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
        + "\n".join(rels) + "\n</Relationships>"
    ).encode("utf-8")
    order.append("3D/_rels/3dmodel.model.rels")

    entries["3D/3dmodel.model"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<model unit="millimeter" xml:lang="en-US" '
        'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
        'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
        'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
        'requiredextensions="p">\n'
        ' <metadata name="Application">BambuStudio-02.09.02.62</metadata>\n'
        ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
        ' <metadata name="CreationDate">2026-12-03</metadata>\n'
        ' <metadata name="ModificationDate">2026-12-03</metadata>\n'
        ' <metadata name="Thumbnail_Middle">/Metadata/plate_1.png</metadata>\n'
        ' <metadata name="Thumbnail_Small">/Metadata/plate_1_small.png</metadata>\n'
        ' <resources>\n' + "\n".join(res_objects) + '\n </resources>\n'
        ' <build>\n' + "\n".join(build_items) + '\n </build>\n'
        '</model>'
    ).encode("utf-8")
    order.append("3D/3dmodel.model")

    entries["Metadata/model_settings.config"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n<config>\n'
        + "\n".join(ms_objects) + "\n"
        + "\n".join(ms_plates) + "\n"
        + " <assemble>\n" + "\n".join(ms_assemble) + "\n </assemble>\n</config>"
    ).encode("utf-8")
    order.append("Metadata/model_settings.config")

    write_zip(out_path, entries, order)
    print("Wrote", out_path)


def verify_inlay_areas(bodies, letters, expected_area, expected_t, label):
    for i, (b, l) in enumerate(zip(bodies, letters)):
        for z in (0.0, expected_t):
            area = (horizontal_area(b["verts"], b["tris"], z)
                    + horizontal_area(l["verts"], l["tris"], z))
            if abs(area - expected_area) > 0.5:
                raise RuntimeError(
                    "%s[%d] Z=%.2f area mismatch: %.2f vs %.2f"
                    % (label, i, z, area, expected_area))


def raytrace_hits(verts, tris, axis, target_coords):
    """Return hit coordinates along `axis` ('y' at (X,Z) or 'x' at (Y,Z))."""
    idx_hit = 1 if axis == "y" else 0
    idx_u = 0 if axis == "y" else 1
    idx_v = 2
    tx, tz = target_coords
    hits = []
    for a, b, c in tris:
        p0, p1, p2 = verts[a], verts[b], verts[c]
        if not (min(p0[idx_u], p1[idx_u], p2[idx_u]) - 1e-6 <= tx <= max(p0[idx_u], p1[idx_u], p2[idx_u]) + 1e-6
                and min(p0[idx_v], p1[idx_v], p2[idx_v]) - 1e-6 <= tz <= max(p0[idx_v], p1[idx_v], p2[idx_v]) + 1e-6):
            continue
        v0 = (p2[idx_u] - p0[idx_u], p2[idx_v] - p0[idx_v])
        v1 = (p1[idx_u] - p0[idx_u], p1[idx_v] - p0[idx_v])
        v2 = (tx - p0[idx_u], tz - p0[idx_v])
        d00 = v0[0]*v0[0] + v0[1]*v0[1]
        d01 = v0[0]*v1[0] + v0[1]*v1[1]
        d02 = v0[0]*v2[0] + v0[1]*v2[1]
        d11 = v1[0]*v1[0] + v1[1]*v1[1]
        d12 = v1[0]*v2[0] + v1[1]*v2[1]
        denom = d00*d11 - d01*d01
        if abs(denom) < 1e-9:
            continue
        u = (d11*d02 - d01*d12) / denom
        v = (d00*d12 - d01*d02) / denom
        if u >= -1e-6 and v >= -1e-6 and u + v <= 1.0 + 1e-6:
            hits.append(p0[idx_hit] + u*(p2[idx_hit]-p0[idx_hit]) + v*(p1[idx_hit]-p0[idx_hit]))
    return hits


def verify_base_clearances(mesh, label, dz=0.0, check_notebook=False, check_cards=False):
    verts, tris = mesh["verts"], mesh["tris"]
    sup_neg = max(v[0] for v in verts if v[0] < 0 and (50 + dz) <= v[2] <= (69 + dz) and abs(v[1]) <= 25)
    sup_pos = min(v[0] for v in verts if v[0] > 0 and (50 + dz) <= v[2] <= (69 + dz) and abs(v[1]) <= 25)
    assert sup_neg <= -63.0 + 1e-4 and sup_pos >= 63.0 - 1e-4, (label, sup_neg, sup_pos)
    ptr_neg = max(v[0] for v in verts if v[0] < 0 and v[2] > (70.5 + dz))
    ptr_pos = min(v[0] for v in verts if v[0] > 0 and v[2] > (70.5 + dz))
    assert ptr_neg <= -62.2 + 1e-4 and ptr_pos >= 62.2 - 1e-4, (label, ptr_neg, ptr_pos)
    extras = []
    if check_notebook:
        nb_min_y = min(y for y in raytrace_hits(verts, tris, "y", (0.0, 59.8 + dz)) if y > 0)
        assert nb_min_y >= 37.0 - 1e-4, (label, nb_min_y)
        extras.append("notebook Y_min=%.2f mm" % nb_min_y)
    if check_cards:
        card_min_x = min(x for x in raytrace_hits(verts, tris, "x", (0.0, 59.8 + dz)) if x > 76.0)
        assert card_min_x >= 78.0 - 1e-4, (label, card_min_x)
        extras.append("card wall X_min=%.2f mm" % card_min_x)
    print("Clearances OK (%s): support X gap=[%.2f, %.2f] (%.1f mm)%s"
          % (label, sup_neg, sup_pos, sup_pos - sup_neg,
             (", " + ", ".join(extras)) if extras else ""))


def main():
    tmpl_path = find_template()
    with zipfile.ZipFile(tmpl_path) as zf:
        template_map = {n: zf.read(n) for n in zf.namelist()}

    print("=== Exporting and validating STLs ===")
    barrel_core = export_stl("barrel_core.stl", "barrel_core")
    base = export_stl("base.stl", "base")
    base_cards_only = export_stl("base_cards_only.stl", "base_cards_only")
    base_minimal = export_stl("base_minimal.stl", "base_minimal")
    axle_plug = export_stl("axle_plug.stl", "axle_plug")
    bearing_cap = export_stl("bearing_cap.stl", "bearing_cap")

    faceplate_bodies = []
    faceplate_letters = []
    for i in range(7):
        faceplate_bodies.append(export_stl(
            "faceplate_body_%d.stl" % i, "faceplate_body", {"FACE_INDEX": i}))
        faceplate_letters.append(export_stl(
            "faceplate_letters_%d.stl" % i, "faceplate_letters", {"FACE_INDEX": i}))

    # Travel-size (70%) STLs
    travel_barrel_core = export_stl("travel_barrel_core.stl", "barrel_core", {"SCALE": TRAVEL_SCALE})
    travel_base_minimal = export_stl("travel_base_minimal.stl", "base_minimal", {"SCALE": TRAVEL_SCALE})
    travel_axle_plug = export_stl("travel_axle_plug.stl", "axle_plug", {"SCALE": TRAVEL_SCALE})
    travel_bearing_cap = export_stl("travel_bearing_cap.stl", "bearing_cap", {"SCALE": TRAVEL_SCALE})

    travel_faceplate_bodies = []
    travel_faceplate_letters = []
    for i in range(7):
        travel_faceplate_bodies.append(export_stl(
            "travel_faceplate_body_%d.stl" % i, "faceplate_body",
            {"FACE_INDEX": i, "SCALE": TRAVEL_SCALE}))
        travel_faceplate_letters.append(export_stl(
            "travel_faceplate_letters_%d.stl" % i, "faceplate_letters",
            {"FACE_INDEX": i, "SCALE": TRAVEL_SCALE}))

    test_core = export_stl("test_core.stl", "test_core")
    test_plate_body = export_stl("test_plate_body.stl", "test_plate_body")
    test_plate_letters = export_stl("test_plate_letters.stl", "test_plate_letters")

    print("=== Checking inlay areas & assembly clearances ===")
    verify_inlay_areas(faceplate_bodies, faceplate_letters,
                       PLATE_LEN * PLATE_W, PLATE_T, "faceplate")
    verify_inlay_areas(travel_faceplate_bodies, travel_faceplate_letters,
                       TRAVEL_PLATE_LEN * TRAVEL_PLATE_W, PLATE_T, "travel_faceplate")
    verify_inlay_areas([test_plate_body], [test_plate_letters],
                       TEST_PLATE_LEN * PLATE_W, PLATE_T, "test_plate")

    verify_base_clearances(base, "base", check_notebook=True, check_cards=True)
    verify_base_clearances(base_cards_only, "base_cards_only", check_cards=True)
    verify_base_clearances(base_minimal, "base_minimal", dz=-14.0)

    # Travel minimal base clearance check
    t_verts = travel_base_minimal["verts"]
    t_sup_neg = max(v[0] for v in t_verts if v[0] < 0 and 28.0 <= v[2] <= 42.0 and abs(v[1]) <= 20)
    t_sup_pos = min(v[0] for v in t_verts if v[0] > 0 and 28.0 <= v[2] <= 42.0 and abs(v[1]) <= 20)
    assert t_sup_neg <= -(TRAVEL_BARREL_LEN / 2 + 1.0) + 1e-4, t_sup_neg
    assert t_sup_pos >= (TRAVEL_BARREL_LEN / 2 + 1.0) - 1e-4, t_sup_pos
    print("Clearances OK (travel_base_minimal): support X gap=[%.2f, %.2f] (%.1f mm)"
          % (t_sup_neg, t_sup_pos, t_sup_pos - t_sup_neg))

    # Build Main 8-Plate 3MFs (full size + travel size) and Compact Fit Test 3MFs
    plate3_objs = []
    for i in range(7):
        plate3_objs.append({
            "name": "faceplate_%d" % i,
            "extruder": 3,
            "pos": (110.0, 26.0 + 32.0 * i, 0.0),
            "wall_generator": "arachne",
            "parts": [
                {"name": "faceplate_%d_body" % i, "extruder": 3, "mesh": faceplate_bodies[i]},
                {"name": "faceplate_%d_letters" % i, "extruder": 1, "mesh": faceplate_letters[i]},
            ],
        })

    plate7_objs = []
    for i in range(7):
        plate7_objs.append({
            "name": "travel_faceplate_%d" % i,
            "extruder": 3,
            "pos": (128.0, 32.0 + 28.0 * i, 0.0),
            "wall_generator": "arachne",
            "parts": [
                {"name": "travel_faceplate_%d_body" % i, "extruder": 3, "mesh": travel_faceplate_bodies[i]},
                {"name": "travel_faceplate_%d_letters" % i, "extruder": 1, "mesh": travel_faceplate_letters[i]},
            ],
        })

    main_plates = [
        {
            "id": 1,
            "name": "Plate 1 - Barrel Core Axles and Bearing Caps",
            "objects": [
                {
                    "name": "barrel_core",
                    "extruder": 3,
                    "pos": (100.0, 128.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "barrel_core", "extruder": 3, "mesh": barrel_core}],
                },
                {
                    "name": "axle_plug_0",
                    "extruder": 3,
                    "pos": (170.0, 95.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "axle_plug_0", "extruder": 3, "mesh": axle_plug}],
                },
                {
                    "name": "axle_plug_1",
                    "extruder": 3,
                    "pos": (198.0, 95.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "axle_plug_1", "extruder": 3, "mesh": axle_plug}],
                },
                {
                    "name": "bearing_cap_0",
                    "extruder": 3,
                    "pos": (170.0, 155.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "bearing_cap_0", "extruder": 3, "mesh": bearing_cap}],
                },
                {
                    "name": "bearing_cap_1",
                    "extruder": 3,
                    "pos": (202.0, 155.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "bearing_cap_1", "extruder": 3, "mesh": bearing_cap}],
                },
            ],
        },
        {
            "id": 2,
            "name": "Plate 2 - Base Full (cards + notebook + pen)",
            "objects": [{
                "name": "base",
                "extruder": 3,
                "pos": (104.0, 128.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "base", "extruder": 3, "mesh": base}],
            }],
        },
        {
            "id": 3,
            "name": "Plate 3 - Thin Faceplates (two color)",
            "objects": plate3_objs,
        },
        {
            "id": 4,
            "name": "Plate 4 - Base Cards Only (no notebook or pen)",
            "objects": [{
                "name": "base_cards_only",
                "extruder": 3,
                "pos": (107.5, 128.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "base_cards_only", "extruder": 3, "mesh": base_cards_only}],
            }],
        },
        {
            "id": 5,
            "name": "Plate 5 - Base Minimal (stands only, no storage)",
            "objects": [{
                "name": "base_minimal",
                "extruder": 3,
                "pos": (128.0, 128.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "base_minimal", "extruder": 3, "mesh": base_minimal}],
            }],
        },
        {
            "id": 6,
            "name": "Plate 6 - Travel Barrel Core Axles and Bearing Caps",
            "objects": [
                {
                    "name": "travel_barrel_core",
                    "extruder": 3,
                    "pos": (100.0, 128.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "travel_barrel_core", "extruder": 3, "mesh": travel_barrel_core}],
                },
                {
                    "name": "travel_axle_plug_0",
                    "extruder": 3,
                    "pos": (162.0, 100.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "travel_axle_plug_0", "extruder": 3, "mesh": travel_axle_plug}],
                },
                {
                    "name": "travel_axle_plug_1",
                    "extruder": 3,
                    "pos": (186.0, 100.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "travel_axle_plug_1", "extruder": 3, "mesh": travel_axle_plug}],
                },
                {
                    "name": "travel_bearing_cap_0",
                    "extruder": 3,
                    "pos": (162.0, 152.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "travel_bearing_cap_0", "extruder": 3, "mesh": travel_bearing_cap}],
                },
                {
                    "name": "travel_bearing_cap_1",
                    "extruder": 3,
                    "pos": (190.0, 152.0, 0.0),
                    "wall_generator": "arachne",
                    "parts": [{"name": "travel_bearing_cap_1", "extruder": 3, "mesh": travel_bearing_cap}],
                },
            ],
        },
        {
            "id": 7,
            "name": "Plate 7 - Travel Thin Faceplates (two color)",
            "objects": plate7_objs,
        },
        {
            "id": 8,
            "name": "Plate 8 - Travel Base Minimal (stands only)",
            "objects": [{
                "name": "travel_base_minimal",
                "extruder": 3,
                "pos": (128.0, 128.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "travel_base_minimal", "extruder": 3, "mesh": travel_base_minimal}],
            }],
        },
    ]

    test_plates = [{
        "id": 1,
        "name": "Plate 1 - Barrel Fit and Legibility Test",
        "objects": [
            {
                "name": "test_core",
                "extruder": 3,
                "pos": (90.0, 145.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "test_core", "extruder": 3, "mesh": test_core}],
            },
            {
                "name": "test_faceplate",
                "extruder": 3,
                "pos": (110.0, 75.0, 0.0),
                "wall_generator": "arachne",
                "parts": [
                    {"name": "test_faceplate_body", "extruder": 3, "mesh": test_plate_body},
                    {"name": "test_faceplate_letters", "extruder": 1, "mesh": test_plate_letters},
                ],
            },
            {
                "name": "test_axle_plug",
                "extruder": 3,
                "pos": (160.0, 145.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "test_axle_plug", "extruder": 3, "mesh": axle_plug}],
            },
            {
                "name": "test_bearing_cap",
                "extruder": 3,
                "pos": (160.0, 185.0, 0.0),
                "wall_generator": "arachne",
                "parts": [{"name": "test_bearing_cap", "extruder": 3, "mesh": bearing_cap}],
            },
        ],
    }]

    for mat in MATERIALS:
        print("=== Packaging %s deliverables ===" % mat["label"])
        build_3mf(mat["main_out"], main_plates, template_map,
                  mat["filament_name"], mat["filament_id"])
        build_3mf(mat["test_out"], test_plates, template_map,
                  mat["filament_name"], mat["filament_id"])


if __name__ == "__main__":
    main()
