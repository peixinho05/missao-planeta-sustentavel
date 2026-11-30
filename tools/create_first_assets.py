"""Blender --background --python tools/create_first_assets.py -- <repo root>."""
import bpy
import math
import sys
from pathlib import Path

root = Path(sys.argv[sys.argv.index('--') + 1]).resolve()
out = root / 'game' / 'assets' / 'models'
out.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def material(name, color):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    m.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value = (*color, 1)
    return m

def cube(name, location, scale, mat):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    return obj

def cylinder(name, location, radius, depth, mat, vertices=12):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    return obj

def export(name, objects):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.gltf(filepath=str(out / (name + '.glb')), export_format='GLB', use_selection=True)

cream = material('cream', (1.0, .86, .65))
red = material('red', (.72, .22, .16))
green = material('green', (.22, .53, .36))
brown = material('brown', (.39, .25, .15))
grey = material('grey', (.42, .44, .43))
blue = material('blue', (.34, .66, .84))
# All geometry is generated locally. Z is up in Blender.
glass = material("lagoon_glass", (.085,.34,.41))
trim = material("ivory_trim", (.94,.83,.60))
wood = material("cedar", (.32,.14,.065))
leaf = material("leaf_light", (.38,.66,.18))
shade = material("leaf_deep", (.075,.32,.16))
stripe = material("lane_paint", (.96,.84,.54))
asphalt = material("slate", (.17,.21,.23))

def batch(name, objects):
    # Join pieces before export to keep each prop a single mesh instance.
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    export(name, [obj])
    return obj

def roof():
    mesh = bpy.data.meshes.new("gable")
    mesh.from_pydata([(x,y,z) for x in [-1.6,1.6] for y,z in [(-1.1,1.59),(1.1,1.59),(0,2.245)]],
                     [], [(0,2,1),(3,4,5),(0,1,4,3),(1,2,5,4),(2,0,3,5)])
    mesh.update()
    obj=bpy.data.objects.new("telhado",mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(red)
    return obj

house = [cube("stucco",(0,0,.80),(2.98,1.93,1.60),cream),roof(),
         cube("door",(.23,-.98,.48),(.52,.07,.96),wood),
         cube("step",(.23,-1.02,.07),(.73,.16,.14),trim),
         cube("chimney",(-.96,.38,1.91),(.28,.30,.59),wood)]
for x in [-.9,.96]:
    house += [cube("frame",(x,-.982,.91),(.62,.08,.64),trim),
              cube("glass",(x,-1.03,.91),(.50,.035,.49),glass),
              cube("mullion",(x,-1.054,.91),(.045,.025,.52),trim),
              cube("sill",(x,-1.03,.57),(.69,.13,.09),wood)]
house += [cube("side_frame",(1.499,0,.91),(.07,.83,.68),trim),
          cube("side_glass",(1.544,0,.91),(.025,.70,.53),glass),
          cube("side_mullion",(1.566,0,.91),(.02,.05,.54),trim)]
assets=[batch("house_basic",house)]
road=[cube("carriageway",(0,0,.035),(4,2,.07),asphalt)]
for y in [-.89,.89]:
    road.append(cube("curb",(0,y,.07),(4,.22,.06),grey))
for x in [-1,1]:
    road.append(cube("dash",(x,0,.078),(.64,.075,.014),stripe))
assets.append(batch("road_basic",road))

def foliage(name, loc, dims, mat):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=1, location=loc)
    obj=bpy.context.object
    obj.name=name
    obj.dimensions=dims
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    obj.data.materials.append(mat)
    return obj

assets.append(batch("tree_basic",[cylinder("bark",(0,0,.63),.16,1.26,brown,8),
    foliage("canopy",(0,0,1.61),(1.5,1.5,1.24),green),
    foliage("sunlit",(.10,.05,1.99),(1.04,.98,.82),leaf),
    foliage("lower",(-.25,-.12,1.41),(.93,.96,.79),shade)]))
assets.append(batch("waste_pet",[cylinder("bottle",(0,0,.24),.13,.48,blue),
    cylinder("label",(0,0,.26),.131,.12,trim),cylinder("shoulder",(0,0,.49),.10,.09,blue),
    cylinder("neck",(0,0,.55),.055,.10,blue),cylinder("cap",(0,0,.61),.067,.06,red)]))
assets.append(batch("bin_plastic",[cube("bin",(0,0,.50),(.58,.58,1),red),
    cube("lid",(0,0,1.015),(.68,.68,.13),wood),cube("slot",(0,-.001,1.077),(.40,.15,.006),asphalt),
    cube("sign",(0,-.296,.58),(.34,.018,.32),trim),cube("bottle_icon",(0,-.31,.57),(.10,.018,.17),red),
    cube("icon_neck",(0,-.31,.674),(.05,.018,.06),red)]))
for index,obj in enumerate(assets):
    obj.location.x=index*4.5
bpy.ops.wm.save_as_mainfile(filepath=str(root / 'art_source' / 'ecoville_presentation.blend'))
print('PRESENTATION_ASSETS_OK')