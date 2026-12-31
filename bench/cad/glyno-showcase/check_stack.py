"""Glyno component envelope study. Run with the same dependencies as export_glyno."""
from itertools import combinations
from pathlib import Path
import json

from export_glyno import assembled_cover, box, chassis, m, np, outline, trimesh

OUT = Path(__file__).parent
# x points toward the radio end, z is measured up from the wrist-facing face.
pcb_points = [(1.9,-8.5),(18.7,-8.5),(21.9,-5.7),(21.9,5.7),(18.7,8.5),(1.9,8.5)]
pcb = m.CrossSection(pcb_points).extrude(.8).translate((0,0,5.25))
parts = {
    'PCB outline': pcb,
    'ESP32-C3-MINI-1 maximum envelope': box((16.75,13.35,2.55),(4.1,-6.675,2.70)),
    'Upper-side power and motion component envelope': box((13,12,1.1),(2.4,-6,6.05)),
    'Protected battery body maximum': box((22.5,15.5,3.2),(-20.9,-7.75,2.50)),
    'RX coil maximum': m.Manifold.cylinder(.85,7.75,7.75,96).translate((-11.0,0,6.20)),
    'Backing and mount allowance': m.Manifold.cylinder(.35,8.25,8.25,96).translate((-11.0,0,5.85)),
    'Recessed optical package and daughterboard': box((7.5,6.5,1.7),(-3.75,-3.25,.60)),
    'Coil lead corridor allowance': box((5.55,1.4,.55),(-3.25,-.7,6.45)),
    'Battery lead turn allowance': box((.85,5.5,2.25),(1.60,-2.75,3.00)),
    'Optical flex corridor allowance': box((5.5,3,.12),(-1.5,-8.7,2.34)),
    'Optical flex rise allowance': box((1.35,1.4,2.91),(2.65,-8.7,2.34)),

}
# The leads and component area are reservations. They can intentionally reach
# their pad zones, while rigid components must not collide with each other.
rigid = list(parts)[:7]
housing = chassis + assembled_cover
report = {}
for name, part in parts.items():
    collision = (part ^ housing).volume()
    report[name] = {'housing_intersection_mm3': round(collision,6)}
    assert collision < .001, (name, collision)
for a,b in combinations(rigid,2):
    collision=(parts[a]^parts[b]).volume()
    assert collision < .001, (a,b,collision)

def to_mesh(solid):
    mesh=solid.to_mesh()
    return trimesh.Trimesh(vertices=mesh.vert_properties[:,:3],faces=mesh.tri_verts)

scene=trimesh.Scene()
colors=[(37,115,96,255),(88,114,133,255),(139,124,85,255),(195,176,118,255),
        (203,114,55,255),(104,106,103,255),(77,159,198,255),
        (230,134,79,255),(218,192,88,255),(102,171,196,255),(102,171,196,255)]
for (name,part),color in zip(parts.items(),colors):
    mesh=to_mesh(part)
    mesh.visual.vertex_colors=np.tile(color,(len(mesh.vertices),1))
    scene.add_geometry(mesh,node_name=name)
for name,solid,offset,color in [
    ('Chassis',chassis,(0,0,-4),(65,73,87,255)),
    ('Domed cover',assembled_cover,(0,0,8),(99,110,125,255)),
]:
    mesh=to_mesh(solid.translate(offset))
    mesh.visual.vertex_colors=np.tile(color,(len(mesh.vertices),1))
    scene.add_geometry(mesh,node_name=name)
scene.export(OUT/'Glyno-Exploded-Fit.glb')
(OUT/'Glyno-fit-check.json').write_text(json.dumps(report,indent=2)+'\n')
print('Verified housing clearance and rigid component pairs')
