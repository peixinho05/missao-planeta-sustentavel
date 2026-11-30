"""Original EcoVille civic buildings, eco upgrades, vehicles and rangers.
Run: Blender --background --python tools/create_city_props.py -- .
"""
import bpy
import math
import sys
from pathlib import Path

root = Path(sys.argv[-1]).resolve()
out = root / "game" / "assets" / "models"
out.mkdir(parents=True, exist_ok=True)

palette = {
    "brick": "B66C53",
    "ochre": "E3B469",
    "teal": "498B86",
    "mint": "62B397",
    "cream": "F7E7C8",
    "edge": "E8D8B9",
    "roof": "425B6B",
    "navy": "2C4D6E",
    "glass": "366275",
    "sky": "77BAC4",
    "stone": "B5B29E",
    "walk": "D7CCB7",
    "wood": "94603E",
    "iron": "34484B",
    "cloth": "DC6350",
    "grass": "79A65E",
    "hedge": "457F54",
    "leaves": "609D56",
    "sun": "9CB555",
    "water": "5BB2C2",
    "flower": "F0B446",
    "rose": "E06B7D",
    "gold": "EBC24E",
    "solar": "234C73",
    "solar_grid": "B9DBE0",
    "bin_blue": "3B87CE",
    "bin_red": "D9524F",
    "bin_green": "3DA666",
    "bin_yellow": "E3B93B",
    "bin_brown": "8F6144",
    "skin": "E0B58E",
    "tire": "283638",
    "headlight": "FFF5C9",
    "taillight": "E0544C",
    "bumper": "C8D2D4",
    "white": "FFF6E0",
}

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for data_block in (bpy.data.meshes, bpy.data.materials):
        for item in list(data_block):
            if item.users == 0:
                data_block.remove(item)

class Builder:
    def __init__(self):
        self.verts = []
        self.faces = []
        self.colors = []

    def solid(self, points, polygons, color):
        offset = len(self.verts)
        # Convert Godot-like (x, y_up, z) to Blender (x, -z, y_up)
        self.verts.extend((x, -z, y) for x, y, z in points)
        for poly in polygons:
            self.faces.append(tuple(offset + i for i in poly))
            self.colors.append(color)

    def box(self, x, y, z, w, h, d, c):
        pts = [
            (x + i * w / 2, y + j * h / 2, z + k * d / 2)
            for j in (-1, 1)
            for k in (-1, 1)
            for i in (-1, 1)
        ]
        self.solid(
            pts,
            [
                (0, 1, 3, 2),
                (4, 6, 7, 5),
                (0, 4, 5, 1),
                (2, 3, 7, 6),
                (0, 2, 6, 4),
                (1, 5, 7, 3),
            ],
            c,
        )

    def ring(self, x, y, z, r, h, c, n=12, top=None):
        top = r if top is None else top
        pts = [
            (x + rad * math.cos(i * math.tau / n), yy, z + rad * math.sin(i * math.tau / n))
            for yy, rad in [(y, r), (y + h, top)]
            for i in range(n)
        ]
        polys = [tuple(range(n)), tuple(reversed(range(n, n * 2)))]
        polys += [(i, i + n, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
        self.solid(pts, polys, c)

    def wheel(self, x, y, z, r, w, c, n=12):
        # Cylinder oriented along Z axis (left-right of car travelling along X)
        pts = [
            (x + r * math.cos(i * math.tau / n), y + r * math.sin(i * math.tau / n), zz)
            for zz in (z - w / 2, z + w / 2)
            for i in range(n)
        ]
        polys = [tuple(reversed(range(n))), tuple(range(n, n * 2))]
        polys += [(i, (i + 1) % n, n + (i + 1) % n, i + n) for i in range(n)]
        self.solid(pts, polys, c)

    def gable(self, x, y_base, z, w, h, d, c):
        # Triangular prism roof spanning X width, peak along X
        hw, hd = w / 2, d / 2
        pts = [
            (x - hw, y_base, z - hd),
            (x - hw, y_base, z + hd),
            (x - hw, y_base + h, z),
            (x + hw, y_base, z - hd),
            (x + hw, y_base, z + hd),
            (x + hw, y_base + h, z),
        ]
        self.solid(pts, [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], c)

    def bush(self, x, y, z, s=1.0):
        self.ring(x, y, z, 0.24 * s, 0.22 * s, "hedge", 8, 0.15 * s)
        self.ring(x + 0.10 * s, y + 0.14 * s, z + 0.04 * s, 0.18 * s, 0.18 * s, "leaves", 8, 0.10 * s)

    def build_object(self, name, material_map):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.verts, [], self.faces)
        mesh.update()
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(obj)
        used = []
        idx_map = {}
        for col_name in self.colors:
            if col_name not in idx_map:
                idx_map[col_name] = len(used)
                used.append(col_name)
                mesh.materials.append(material_map[col_name])
        for poly, col_name in zip(mesh.polygons, self.colors):
            poly.material_index = idx_map[col_name]
        return obj


def make_materials():
    mats = {}
    for name, hexcode in palette.items():
        mat = bpy.data.materials.new(name)
        srgb = [int(hexcode[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
        col = tuple(((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in srgb) + (1.0,)
        mat.diffuse_color = col
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        bsdf.inputs["Base Color"].default_value = col
        if name in ("glass", "sky", "solar", "water"):
            bsdf.inputs["Roughness"].default_value = 0.22
        else:
            bsdf.inputs["Roughness"].default_value = 0.72
        mats[name] = mat
    return mats


def export_obj(obj, filename):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(
        filepath=str(out / f"{filename}.glb"),
        use_selection=True,
        export_format="GLB",
    )


def build_energy_station():
    b = Builder()
    # Stone plinth & base
    b.box(0, 0.08, 0, 2.05, 0.16, 1.60, "walk")
    b.box(0, 0.78, 0, 1.72, 1.24, 1.28, "ochre")
    # Cream horizontal trim bands
    b.box(0, 0.22, 0, 1.80, 0.12, 1.36, "cream")
    b.box(0, 1.38, 0, 1.84, 0.14, 1.40, "edge")
    # Recessed roof with parapet
    b.box(0, 1.48, 0, 1.66, 0.08, 1.22, "roof")
    for s in (-1, 1):
        b.box(0, 1.54, s * 0.61, 1.78, 0.14, 0.08, "cream")
        b.box(s * 0.85, 1.54, 0, 0.08, 0.14, 1.30, "cream")
    # Front glass door & framed technical windows
    b.box(0, 0.62, 0.65, 0.56, 0.86, 0.06, "cream")
    b.box(0, 0.60, 0.68, 0.44, 0.78, 0.04, "glass")
    b.box(0, 1.07, 0.74, 0.68, 0.08, 0.24, "teal")
    for dx in (-0.56, 0.56):
        b.box(dx, 0.86, 0.65, 0.34, 0.40, 0.05, "cream")
        b.box(dx, 0.86, 0.68, 0.25, 0.31, 0.03, "sky")
    # Side power conduits / vents
    for dz in (-0.28, 0.28):
        b.box(0.88, 0.78, dz, 0.07, 0.52, 0.32, "teal")
        b.box(0.92, 0.78, dz, 0.03, 0.42, 0.24, "solar_grid")
    # Roof solar panel array tilted gently
    for px in (-0.42, 0.42):
        b.box(px, 1.63, -0.05, 0.70, 0.18, 0.76, "iron")
        b.box(px, 1.75, -0.02, 0.72, 0.06, 0.82, "solar")
        for gx in (-0.20, 0.0, 0.20):
            b.box(px + gx, 1.79, -0.02, 0.02, 0.02, 0.78, "solar_grid")
        b.box(px, 1.79, -0.02, 0.68, 0.02, 0.02, "solar_grid")
    # Small decorative battery cylinder on left side
    b.ring(-0.96, 0.16, 0.22, 0.16, 0.56, "mint", 10)
    b.ring(-0.96, 0.72, 0.22, 0.18, 0.07, "gold", 10)
    return b


def build_police_station():
    # Compact civic eco-ranger post (keeps clear margin from nearby trees at x=6, z=4)
    b = Builder()
    b.box(0, 0.08, 0, 1.50, 0.16, 1.28, "walk")
    b.box(0, 0.74, 0, 1.32, 1.18, 1.12, "cream")
    # Lower slate-blue wainscot
    b.box(0, 0.36, 0, 1.36, 0.42, 1.16, "navy")
    # Cornice and roof
    b.box(0, 1.34, 0, 1.44, 0.14, 1.24, "navy")
    b.box(0, 1.44, 0, 1.28, 0.08, 1.10, "roof")
    # Small eco-beacon cupola on roof
    b.box(0, 1.62, 0, 0.54, 0.28, 0.48, "cream")
    b.box(0, 1.79, 0, 0.62, 0.08, 0.56, "navy")
    b.ring(0, 1.83, 0, 0.12, 0.18, "sky", 10, 0.06)
    # Front entrance canopy + door (kept flush within z <= 0.68)
    b.box(0, 0.56, 0.58, 0.46, 0.78, 0.06, "wood")
    b.box(0, 0.64, 0.62, 0.32, 0.34, 0.03, "sky")
    b.box(0, 1.00, 0.62, 0.58, 0.09, 0.14, "teal")
    # Windows on front & right
    for dx in (-0.42, 0.42):
        b.box(dx, 0.90, 0.58, 0.26, 0.34, 0.05, "edge")
        b.box(dx, 0.90, 0.61, 0.18, 0.26, 0.03, "glass")
    for dz in (-0.24, 0.24):
        b.box(0.68, 0.90, dz, 0.05, 0.34, 0.28, "edge")
        b.box(0.71, 0.90, dz, 0.03, 0.26, 0.20, "glass")
    # Gold eco shield emblem above canopy
    b.ring(0, 1.16, 0.60, 0.10, 0.04, "gold", 8)
    return b


def build_recycling_center():
    # Clean eco community recycling hub (fits safely inside 2.85 x 2.05)
    b = Builder()
    b.box(0, 0.08, 0, 2.88, 0.16, 2.08, "walk")
    b.box(0, 0.88, 0, 2.66, 1.46, 1.84, "cream")
    b.box(0, 0.34, 0, 2.70, 0.36, 1.88, "teal")
    # Pitched green-teal roof with skylight strip
    b.gable(0, 1.60, 0, 2.84, 0.54, 2.04, "teal")
    b.box(0, 2.02, 0, 1.90, 0.22, 0.46, "sky")
    b.box(0, 2.15, 0, 1.98, 0.06, 0.52, "cream")
    # Front sorting bay awning + 5 colorful sorting hatches!
    b.box(0, 1.18, 1.02, 2.46, 0.10, 0.32, "edge")
    bay_colors = ["bin_blue", "bin_red", "bin_green", "bin_yellow", "bin_brown"]
    for i, col in enumerate(bay_colors):
        bx = -0.92 + i * 0.46
        b.box(bx, 0.62, 0.94, 0.36, 0.78, 0.07, "iron")
        b.box(bx, 0.58, 0.98, 0.30, 0.66, 0.04, col)
        b.box(bx, 0.82, 1.00, 0.22, 0.10, 0.03, "white")
    # Side large glass windows
    for dz in (-0.42, 0.42):
        b.box(1.35, 1.00, dz, 0.06, 0.56, 0.54, "edge")
        b.box(1.38, 1.00, dz, 0.04, 0.44, 0.42, "glass")
    # Decorative planter shrubs at corners
    b.bush(-1.26, 0.16, 0.92, 0.65)
    b.bush(1.26, 0.16, 0.92, 0.65)
    return b


def build_cistern():
    b = Builder()
    b.ring(0, 0.0, 0, 0.46, 0.16, "stone", 14)
    b.ring(0, 0.16, 0, 0.38, 0.98, "water", 16)
    for y in (0.36, 0.66, 0.96):
        b.ring(0, y, 0, 0.405, 0.05, "navy", 16)
    b.ring(0, 1.14, 0, 0.44, 0.22, "teal", 16, 0.08)
    b.ring(0, 1.34, 0, 0.09, 0.08, "cream", 10)
    # Little brass faucet on front
    b.box(0, 0.34, 0.42, 0.08, 0.08, 0.14, "gold")
    b.box(0, 0.29, 0.48, 0.06, 0.08, 0.06, "gold")
    return b


def build_solar_panel():
    b = Builder()
    # Two framed solar panel arrays angled neatly on roof
    for dx in (-0.58, 0.58):
        b.box(dx, 0.06, 0, 1.04, 0.08, 1.56, "bumper")
        b.box(dx, 0.11, 0, 0.96, 0.05, 1.48, "solar")
        for gx in (-0.30, 0.0, 0.30):
            b.box(dx + gx, 0.14, 0, 0.025, 0.02, 1.44, "solar_grid")
        for gz in (-0.48, 0.0, 0.48):
            b.box(dx, 0.14, gz, 0.94, 0.02, 0.025, "solar_grid")
    return b


def build_electric_factory():
    b = Builder()
    b.box(0, 0.08, 0, 1.88, 0.16, 1.56, "walk")
    b.box(0, 0.78, 0, 1.60, 1.24, 1.28, "mint")
    b.box(0, 0.22, 0, 1.66, 0.12, 1.34, "cream")
    # Sawtooth eco-factory roof
    for dx in (-0.40, 0.40):
        b.gable(dx, 1.40, 0, 0.80, 0.36, 1.32, "teal")
    # Large glass showroom front
    b.box(0, 0.66, 0.66, 1.18, 0.74, 0.06, "cream")
    b.box(0, 0.66, 0.69, 1.06, 0.62, 0.04, "sky")
    # EV charging bollard in front
    b.box(0.76, 0.36, 0.68, 0.16, 0.52, 0.14, "white")
    b.box(0.76, 0.48, 0.76, 0.10, 0.14, 0.03, "mint")
    return b


def build_tv_campaign():
    b = Builder()
    # Base planter + posts + framed community eco billboard
    b.box(0, 0.12, 0, 1.48, 0.24, 0.48, "wood")
    b.box(0, 0.26, 0, 1.34, 0.12, 0.36, "hedge")
    for dx in (-0.48, 0.48):
        b.box(dx, 0.86, 0, 0.12, 1.32, 0.12, "wood")
    b.box(0, 1.26, 0, 1.48, 0.78, 0.14, "wood")
    b.box(0, 1.26, 0.08, 1.34, 0.64, 0.04, "cream")
    # Colorful eco poster graphic
    b.box(-0.34, 1.26, 0.11, 0.46, 0.44, 0.03, "mint")
    b.ring(-0.34, 1.26, 0.13, 0.14, 0.02, "gold", 10)
    b.box(0.28, 1.36, 0.11, 0.56, 0.10, 0.03, "teal")
    b.box(0.28, 1.18, 0.11, 0.48, 0.08, 0.03, "brick")
    # Little roof cap
    b.box(0, 1.70, 0, 1.62, 0.10, 0.30, "teal")
    return b


def build_jardineira():
    b = Builder()
    b.box(0, 0.22, 0, 1.42, 0.44, 0.66, "wood")
    b.box(0, 0.46, 0, 1.50, 0.08, 0.74, "edge")
    b.box(0, 0.52, 0, 1.26, 0.18, 0.52, "hedge")
    for i, dx in enumerate((-0.44, -0.15, 0.15, 0.44)):
        b.ring(dx, 0.56, 0.0, 0.20, 0.22, "leaves" if i % 2 == 0 else "sun", 8, 0.12)
        b.ring(dx, 0.76, 0.04 if i % 2 else -0.04, 0.08, 0.07, "rose" if i % 2 else "flower", 7)
    return b


def build_lixeira_praca():
    b = Builder()
    b.box(0, 0.05, 0, 0.68, 0.10, 0.64, "stone")
    b.box(0, 0.46, 0, 0.54, 0.74, 0.50, "bin_blue")
    b.box(0, 0.86, 0, 0.62, 0.12, 0.58, "navy")
    b.box(0, 0.93, 0, 0.36, 0.04, 0.16, "iron")
    b.box(0, 0.52, 0.27, 0.28, 0.28, 0.03, "white")
    return b


def build_car_body():
    # Painted body mesh ONLY (so material_override tints paint color cleanly!)
    b = Builder()
    # Lower chassis
    b.box(0, 0.24, 0, 1.12, 0.30, 0.64, "cloth")
    # Sloped upper cabin roof (trapezoidal solid)
    pts = [
        (-0.36, 0.39, -0.27),
        (0.28, 0.39, -0.27),
        (-0.36, 0.39, 0.27),
        (0.28, 0.39, 0.27),
        (-0.26, 0.64, -0.23),
        (0.16, 0.64, -0.23),
        (-0.26, 0.64, 0.23),
        (0.16, 0.64, 0.23),
    ]
    b.solid(
        pts,
        [
            (0, 1, 3, 2),
            (4, 6, 7, 5),
            (0, 4, 5, 1),
            (2, 3, 7, 6),
            (0, 2, 6, 4),
            (1, 5, 7, 3),
        ],
        "cloth",
    )
    return b


def build_car_trim():
    b = Builder()
    # Windows (front, rear, side)
    b.box(-0.05, 0.51, 0, 0.44, 0.18, 0.53, "glass")
    b.box(-0.04, 0.51, 0, 0.56, 0.16, 0.44, "glass")
    # Bumpers
    b.box(0.57, 0.16, 0, 0.06, 0.10, 0.62, "bumper")
    b.box(-0.57, 0.16, 0, 0.06, 0.10, 0.62, "bumper")
    # Headlights (front = +X, since cars travel +X) & taillights (-X)
    for dz in (-0.21, 0.21):
        b.box(0.57, 0.27, dz, 0.04, 0.09, 0.12, "headlight")
        b.box(-0.57, 0.27, dz, 0.04, 0.09, 0.12, "taillight")
    # Four cylindrical wheels + cream hubcaps
    for wx in (-0.34, 0.34):
        for wz in (-0.31, 0.31):
            b.wheel(wx, 0.13, wz, 0.13, 0.10, "tire", 12)
            b.wheel(wx, 0.13, wz + (0.045 if wz > 0 else -0.045), 0.065, 0.03, "cream", 10)
    return b


def build_officer():
    b = Builder()
    # Boots
    for dz in (-0.09, 0.09):
        b.box(0, 0.08, dz, 0.16, 0.16, 0.12, "iron")
    # Legs
    for dz in (-0.08, 0.08):
        b.box(0, 0.25, dz, 0.13, 0.20, 0.12, "navy")
    # Uniform torso + eco vest strap
    b.box(0, 0.50, 0, 0.24, 0.34, 0.34, "teal")
    b.box(0.13, 0.52, 0.08, 0.03, 0.08, 0.08, "gold")
    # Backpack
    b.box(-0.16, 0.51, 0, 0.10, 0.26, 0.24, "wood")
    # Head + ranger hat
    b.ring(0, 0.68, 0, 0.15, 0.24, "skin", 10)
    b.ring(0, 0.90, 0, 0.22, 0.04, "navy", 10)
    b.ring(0, 0.94, 0, 0.14, 0.10, "navy", 10, 0.11)
    return b


clear_scene()
materials = make_materials()
generators = {
    "energy_station": build_energy_station,
    "police_station": build_police_station,
    "recycling_center": build_recycling_center,
    "cistern": build_cistern,
    "solar_panel": build_solar_panel,
    "electric_factory": build_electric_factory,
    "tv_campaign": build_tv_campaign,
    "jardineira": build_jardineira,
    "lixeira_praca": build_lixeira_praca,
    "car_body": build_car_body,
    "car_trim": build_car_trim,
    "officer_model": build_officer,
}

created = []
for idx, (name, fn) in enumerate(generators.items()):
    obj = fn().build_object(name, materials)
    export_obj(obj, name)
    obj.location.x = idx * 3.5
    created.append(obj)

bpy.ops.wm.save_as_mainfile(filepath=str(root / "art_source" / "city_props.blend"))
print("CITY_PROPS_OK:", len(created))
