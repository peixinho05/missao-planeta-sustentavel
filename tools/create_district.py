"""Original EcoVille streetscape. Blender --background --python tools/create_district.py -- ."""
import bpy
import math
import sys
from pathlib import Path

root = Path(sys.argv[-1]).resolve()
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
verts, faces, colors = [], [], []
palette = {
    "brick":"B66C53","ochre":"DEAD68","teal":"508B88","cream":"F0DAB4","edge":"E6D5B6",
    "roof":"465969","glass":"35596A","sky":"76B3BC","stone":"ACAB98","walk":"CFC4AE",
    "street":"626C73","white":"FFF0CF","wood":"965F3F","iron":"384D50","cloth":"DC6350",
    "grass":"79A65E","hedge":"487E54","leaves":"639953","sun":"98AD52","water":"62ABB2",
    "flower":"E9A24A","rose":"D86676"
}

def solid(points, polygons, color):
    offset=len(verts)
    verts.extend((x,-z,y) for x,y,z in points)
    for poly in polygons:
        faces.append(tuple(offset+i for i in poly))
        colors.append(color)

def box(x,y,z,w,h,d,c):
    points=[(x+i*w/2,y+j*h/2,z+k*d/2) for j in (-1,1) for k in (-1,1) for i in (-1,1)]
    solid(points,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],c)

def ring(x,y,z,r,h,c,n=12,top=None):
    top=r if top is None else top
    pts=[(x+rad*math.cos(i*2*math.pi/n),yy,z+rad*math.sin(i*2*math.pi/n)) for yy,rad in [(y,r),(y+h,top)] for i in range(n)]
    solid(pts,[tuple(range(n)),tuple(reversed(range(n,n*2)))]+[(i,i+n,n+(i+1)%n,(i+1)%n) for i in range(n)],c)

def tree(x,z,scale=1):
    ring(x,.1,z,.12*scale,1.1*scale,"wood",7)
    for dx,dz,h,r,c in [(-.16,0,.75,.50,"hedge"),(.19,.04,.9,.44,"leaves"),(0,-.07,1.2,.44,"sun")]:
        ring(x+dx*scale,h*scale,z+dz*scale,r*scale,.48*scale,c,9,.25*scale)
        ring(x+dx*scale,(h-.25)*scale,z+dz*scale,.22*scale,.25*scale,c,9,r*scale)

def building(x,z,w,d,floors,wall,awning):
    h=1.12+floors*.80
    box(x,.085,z,w+.65,.17,d+.63,"walk")
    box(x,h/2+.12,z,w,h,d,wall)
    # Recessed flat roof with four raised parapets, cornice and roof lantern.
    box(x,h+.17,z,w+.13,.16,d+.13,"edge")
    box(x,h+.27,z,w-.13,.08,d-.13,"roof")
    for side in [-1,1]:
        box(x,h+.34,z+side*(d/2-.04),w,.22,.10,"cream")
        box(x+side*(w/2-.04),h+.34,z,.10,.22,d,"cream")
    box(x-w*.2,h+.48,z-.16,.69,.40,.49,"teal")
    box(x-w*.2,h+.71,z-.16,.77,.08,.59,"edge")
    for floor in range(floors):
        y=1.67+floor*.8
        for i in range(4):
            xx=x+w*((i+.5)/4-.5)
            box(xx,y,z+d/2+.018,.47,.54,.06,"cream")
            box(xx,y,z+d/2+.06,.37,.43,.03,"glass")
            box(xx,y-.23,z+d/2+.075,.52,.07,.13,"edge")
        for i in range(3):
            zz=z+d*((i+.5)/3-.5)
            box(x+w/2+.022,y,zz,.06,.55,.41,"cream")
            box(x+w/2+.065,y,zz,.035,.44,.32,"glass")
        box(x,y-.40,z,w+.06,.075,d+.06,"edge")
    for i in range(3):
        xx=x+w*((i+.5)/3-.5)
        box(xx,.66,z+d/2+.04,w*.25,.87,.08,"glass")
        box(xx,.65,z+d/2+.09,.05,.85,.04,"cream")
    for i in range(10):
        xx=x+w*((i+.5)/10-.5)
        box(xx,1.18,z+d/2+.19,w/10,.13,.49,awning if i%2==0 else "cream")
        box(xx,1.08,z+d/2+.41,w/10,.16,.07,awning if i%2==0 else "cream")

def lamp(x,z):
    ring(x,.12,z,.075,.96,"iron",8)
    ring(x,1.08,z,.10,.24,"cream",6,.14)
    ring(x,1.32,z,.16,.12,"iron",6,.035)

def bench(x,z):
    for dx in [-.36,.36]:
        box(x+dx,.19,z,.10,.32,.31,"iron")
    for dz in [-.10,.05]:
        box(x,.37,z+dz,1,.09,.12,"wood")
    box(x,.58,z-.18,1,.19,.08,"wood")

# Riverfront homes and an avenue of corner shops.
building(-12,-8,3.0,1.95,3,"brick","cloth")
building(-8,-8,2.65,1.88,2,"teal","teal")
building(0,-8,3.05,2,2,"ochre","cloth")
building(12,-8,2.75,1.9,3,"brick","teal")
building(-11,-3,3.35,1.95,2,"ochre","teal")
building(-8,8.15,2.65,1.78,1,"teal","cloth")
building(-12,8.15,3.10,1.78,2,"brick","teal")
# Continuous footways, cross streets and zebra crossings.
box(0,.025,-1.40,32,.05,.85,"walk")
box(0,.028,-6.42,32,.055,.68,"walk")
box(-8,.03,6,16,.06,1.65,"street")
box(-8,.063,6.99,16,.075,.36,"walk")
box(-8,.06,5.02,16,.07,.36,"walk")
box(-15.20,.04,3,1.5,.08,5.9,"street")
for x in range(-14,0,2): box(x,.076,6,.55,.02,.065,"white")
for x in [-13.6,-1,8.9]:
    for i in range(6): box(x,.114,-.71+i*.28,.55,.024,.13,"white")
for x in [-13,-6,2,9,14]: lamp(x,-1.46)
for x in [-13,-6,-1]: lamp(x,5.06)
# Match the existing plaza interaction point to a small public garden.
box(6,.045,7.1,5.3,.09,3.3,"walk")
for dx in [-1.99,1.99]:
    box(6+dx,.14,7.1,.66,.20,2.7,"edge")
    box(6+dx,.29,7.1,.52,.21,2.56,"hedge")
    for i in range(6):
        ring(6+dx,.4,6.08+i*.41,.11,.10,"rose" if i%2 else "flower",7)
ring(6,.11,7,.94,.22,"stone",24)
ring(6,.33,7,.79,.04,"water",24)
ring(6,.36,7,.19,.58,"cream")
ring(6,.9,7,.18,.15,"stone",16,.47)
ring(6,1.05,7,.40,.03,"water",16)
bench(4.96,8.18)
bench(7.04,8.18)
lamp(4.35,5.71)
lamp(7.65,5.71)
for x in [-13.9,-9.9,-5.9,2,10.1,14.2]: tree(x,-6.48,.83)
for x in [-10.1,-6.1]: tree(x,7.49,.74)
for x in [-11,-9,-7]:
    box(x,.11,-1.45,.85,.17,.36,"stone")
    box(x,.28,-1.45,.73,.23,.30,"hedge")

# Civic clock tower at the end of the promenade.
x,z=-4.35,-8.18
box(x,.12,z,1.75,.24,1.55,"walk")
box(x,1.83,z,1.20,3.45,1.08,"brick")
for y in [.35,1.12,2.65,3.48]:
    box(x,y,z,1.34,.13,1.21,"cream")
for dx in [-.48,.48]:
    box(x+dx,1.86,z+.56,.09,2.82,.07,"ochre")
for y in [1.48,2.07]:
    box(x,y,z+.57,.29,.39,.065,"glass")
# Circular dial on the visible facade.
def dial(x,y,z,r):
    coords=[(x+r*math.cos(i*math.tau/20),y+r*math.sin(i*math.tau/20),z) for i in range(20)]
    solid(coords,[tuple(range(20))],"cream")
    box(x,y+.09,z+.025,.038,.19,.035,"iron")
    box(x+.087,y,z+.03,.18,.035,.035,"iron")
dial(x,3.06,z+.56,.29)
ring(x,3.56,z,.92,.74,"teal",4,.10)
ring(x,4.30,z,.045,.22,"ochre")
# Glasshouse with exterior ribs and planting tables.
x,z=11.9,7.55
box(x,.09,z,3.45,.18,2.02,"walk")
box(x,.55,z,2.95,.89,1.56,"teal")
for i in range(6):
    xx=x-1.20+i*.48
    box(xx,.65,z+.80,.40,.55,.045,"sky")
    box(xx,.64,z+.83,.035,.55,.025,"cream")
for dx in [-1.50,1.50]:
    for dz in [-.79,.79]: box(x+dx,.58,z+dz,.08,.93,.08,"cream")
for i in range(6):
    xx=x-1.51+i*.60
    for side in [-1,1]:
        solid([(xx,1,z+.85*side),(xx+.59,1,z+.85*side),(xx+.59,1.52,z),(xx,1.52,z)],
              [(0,1,2,3) if side==1 else (3,2,1,0)],"sky" if i%2 else "teal")
box(x,1.53,z,3.16,.095,.08,"cream")
box(x,.12,6.18,2.85,.18,.46,"wood")
for i in range(9): ring(x-1.17+i*.29,.2,6.18,.12,.18,"leaves" if i%2 else "sun",8)
# Pedestrian connection between the shopping street and the fountain.
box(2,.055,6,4,.075,.70,"walk")
for i in range(4): box(.45+i,.099,6,.026,.012,.66,"stone")
for x in range(-15,16,2): box(x,.061,-1.41,.022,.011,.77,"stone")

mesh=bpy.data.meshes.new("Bairro da Ribeira")
mesh.from_pydata(verts,[],faces)
mesh.update()
obj=bpy.data.objects.new("Bairro da Ribeira",mesh)
bpy.context.collection.objects.link(obj)
for name,hexcode in palette.items():
    mat=bpy.data.materials.new(name)
    srgb=[int(hexcode[i:i+2],16)/255 for i in (0,2,4)]
    col=tuple(((v+.055)/1.055)**2.4 if v>.04045 else v/12.92 for v in srgb)+(1,)
    mat.diffuse_color=col
    mat.use_nodes=True
    mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=col
    mesh.materials.append(mat)
indices={name:i for i,name in enumerate(palette)}
for polygon,color in zip(mesh.polygons,colors): polygon.material_index=indices[color]
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
bpy.ops.export_scene.gltf(filepath=str(root/"game/assets/models/riverside.glb"),use_selection=True,export_format="GLB")
bpy.ops.wm.save_as_mainfile(filepath=str(root/"art_source/riverside.blend"))
