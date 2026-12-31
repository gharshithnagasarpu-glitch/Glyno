"""Export BHARATI V2 fit-test solids, matching band-v2.scad, in millimetres."""
from pathlib import Path
import json
import re
import sys
import manifold3d as m
import trimesh

root = Path(__file__).parent
efficiency = '--efficiency-fit' in sys.argv
params = dict((k, float(v)) for k, v in re.findall(r'(\w+)=([\d.]+)', (root/'band-v2.scad').read_text()))
L, W, H, R, wall = (params[k] for k in ('L','W','H','R','wall'))
PL, PW, PH, PZ = (params[k] for k in ('pack_L','pack_W','pack_H','pack_z')) if 'pack_z' in params else (params['pack_L'],params['pack_W'],params['pack_H'],H+params['clearance'])
def rr(l,w,h,r):
    return m.CrossSection.square((l-2*r,w-2*r),True).offset(r,circular_segments=64).extrude(h)
def box(size,pos):
    return m.Manifold.cube(size).translate(pos)
def holes(d,h):
    result=m.Manifold()
    for x in (-1,1):
        for y in (-1,1):
            result += m.Manifold.cylinder(h,d/2,d/2,64).translate((x*(L/2-6),y*(W/2-5),0))
    return result

shell = rr(L,W,H,R)-rr(L-2*wall,W-2*wall,H-wall,R-wall).translate((0,0,-.01))
shell += holes(5.5,H-2)
for y in (-1,1):
    shell += box((35,2,2.0 if efficiency and y > 0 else 1.5),(-17.5,y*W/2-1,7))
for x in (-1,1):
    loop = rr(8,25,3,2)-rr(3,21,3.02,1).translate((0,0,-.01))
    shell += loop.translate((x*(L/2+2),0,1))
shell -= holes(1.7,6)
base = rr(L,W,2,R)-rr(14,10,2.02,3).translate((0,0,-.01))-holes(2.4,2.02)
pack=rr(PL,PW,PH,5)-rr(PL-4,PW-4,PH,3).translate((0,0,2))
for y in (-1,1):
    skirt=box((PL,2,7),(-PL/2,-1,0))-box((PL+.02,1.01,2.2 if efficiency and y < 0 else 2.7),(-PL/2-.01,-1.01 if y>0 else 0,.6))
    pack += skirt.translate((0,y*(W/2+params['clearance']+1),-6.4))
pack += box((1,PW-10,3.5),(PL/2-1,-PW/2+5,-3))
pack -= box((10,2.02,4),(-5,-PW/2-.01,3))
lid=rr(PL,PW,1.5,5)

if efficiency:
    # Positive-side bore aligns only at the seated position. Use a smooth
    # removable 0.8 mm test pin after checking the printed 1.2 mm bore.
    lock_bore = m.Manifold.cylinder(5, .6, .6, 48).rotate((-90,0,0)).translate((0,W/2-.3,8))
    shell -= lock_bore
    pack -= lock_bore.translate((0,0,-PZ))
    reversed_pack = pack.rotate((0,0,180)).translate((0,0,PZ))
    assert (shell ^ reversed_pack).volume() > 0.1

    # 0.8 mm shallow relief along the strap direction, keeping 1.2 mm
    # minimum nominal plate thickness. The three parts are independent prints.
    radius = 120
    recess = m.Manifold.cylinder(W+2,radius,radius,256).rotate((-90,0,0))
    curved = base - recess.translate((0,-W/2-1,.8-radius))
    gasket = rr(18,14,1,4)-rr(14,10,1.02,3).translate((0,0,-.01))


# Check the seated and sliding sleeve against housing and base.
band = shell + base.translate((0,0,-2))
for dx in range(60,-1,-1):
    collision = band ^ pack.translate((dx,0,PZ))
    assert collision.volume() < 1e-6, (dx, collision.volume())
output=root/('efficiency-fit' if efficiency else 'print-files')
output.mkdir(exist_ok=True)
report={}
parts={'01_band_housing':shell.rotate((180,0,0)),
       '02_sensor_base':base,
       '03_charging_sleeve':pack.rotate((180,0,0)),
       '04_charging_cover':lid}
if efficiency:
    parts.update({'05_sensor_base_curved':curved, '06_optical_gasket_TPU':gasket})
for name,solid in parts.items():
    assert solid.status() == m.Error.NoError
    mesh=solid.to_mesh()
    model=trimesh.Trimesh(vertices=mesh.vert_properties[:,:3],faces=mesh.tri_verts,process=True)
    model.apply_translation(-model.bounds[0])
    assert model.is_watertight and model.is_winding_consistent and model.volume>0
    assert len(solid.decompose())==1, name
    path=output/(name+'.stl')
    model.export(path)
    loaded=trimesh.load_mesh(path)
    assert loaded.is_watertight and loaded.is_winding_consistent
    report[name]={'dimensions_mm':model.extents.round(2).tolist(),'watertight':True,'single_connected_part':True}
(output/'mesh-checks.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
