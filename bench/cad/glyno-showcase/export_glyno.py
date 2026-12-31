"""Build the Glyno showcase enclosure fit mockup. Dimensions in millimetres."""
from pathlib import Path
import json

import manifold3d as m
import numpy as np
import trimesh

OUTPUT = Path(__file__).parent
LENGTH = 50.0
WIDTH = LENGTH * .78 / 1.54
CORNER = LENGTH * .34 / 1.54
CHASSIS_HEIGHT = 8.2
CLEARANCE = .3


def outline(length, width, radius, count=24):
    """Sample the showcase's four quadratic corners and straight sides."""
    x, y = length / 2, width / 2
    radius = min(radius, x * .95, y * .95)
    corners = [
        ((x-radius, -y), (x, -y), (x, -y+radius)),
        ((x, y-radius), (x, y), (x-radius, y)),
        ((-x+radius, y), (-x, y), (-x, y-radius)),
        ((-x, -y+radius), (-x, -y), (-x+radius, -y)),
    ]
    t = np.linspace(0, 1, count)[:, None]
    return np.vstack([(1-t)**2 * np.array(a) + 2*t*(1-t) * np.array(b) +
                      t**2 * np.array(c) for a, b, c in corners])


def loft(profile):
    """Close a stack of concentric rounded outlines into a solid."""
    rings = [np.column_stack((outline(l, w, r), np.full(96, z)))
             for z, l, w, r in profile]
    vertices = np.vstack([*rings, [0, 0, profile[0][0]], [0, 0, profile[-1][0]]])
    n = 96
    faces = []
    for layer in range(len(rings)-1):
        for i in range(n):
            a = layer*n + i
            b = layer*n + (i+1)%n
            faces.extend([(a,b,b+n),(a,b+n,a+n)])
    bottom = len(rings)*n
    for i in range(n):
        j = (i+1)%n
        faces.extend([(bottom,j,i),(bottom+1,bottom-n+i,bottom-n+j)])
    solid = m.Manifold(m.Mesh(vertices.astype('float32'), np.array(faces, dtype='uint32')))
    assert solid.status() == m.Error.NoError
    return solid


def profile(rows):
    return [(z, LENGTH-2*inset, WIDTH-2*inset, max(1,CORNER-inset)) for z,inset in rows]


def box(size, location):
    return m.Manifold.cube(size).translate(location)


chassis = loft(profile([(0,2.0),(.4,.95),(1.2,.45),(2.2,.15),(3.5,0),(7.2,0),(8.2,.28)]))
cavity = loft(profile([(2.2,2.1),(7.4,2.1),(7.8,1.6),(9,1.6)]))
chassis -= cavity
sensor_opening = loft([(z,14,9,4) for z in (-1,3)])
chassis -= sensor_opening
for side in (-1,1):
    # End recess allows mock strap tabs to enter within the outer silhouette.
    x = 21.8 if side > 0 else -27.8
    chassis -= box((6,21.6,2.6),(x,-10.8,5))
cover_height = 4.5
# The published model shrinks rounded outlines toward the centre and applies
# a 0.72-power falloff to the crown. Scale and soften that profile for FDM.
cover_profile = profile([(0,.30),(.38,.18),(.75,.48),(1.05,1.0)])
for step in range(1,24):
    radial = 1 - step/24
    z = 1.05 + (cover_height-1.05) * (1-radial**2)**.72
    cover_profile.append((z, LENGTH*.96*radial, WIDTH*.96*radial, CORNER*.96*radial))
cover_profile.sort()
cover = loft(cover_profile)
lip = loft(profile([(-.8,2.1+CLEARANCE),(0.04,2.1+CLEARANCE)]))
cover += lip
assembled_cover = cover.translate((0,0,CHASSIS_HEIGHT))
assert (chassis ^ assembled_cover).volume() < .001, 'Cover intersects chassis'

if __name__ == "__main__":
    report = {}
    for name,solid in [('01_Glyno_Chassis',chassis),('02_Glyno_Domed_Cover',cover)]:
        assert solid.status() == m.Error.NoError and len(solid.decompose()) == 1
        mesh = solid.to_mesh()
        model = trimesh.Trimesh(vertices=mesh.vert_properties[:,:3],faces=mesh.tri_verts)
        model.apply_translation((0,0,-model.bounds[0,2]))
        path = OUTPUT / (name + '.stl')
        model.export(path)
        reloaded = trimesh.load_mesh(path)
        assert reloaded.is_watertight and reloaded.is_winding_consistent and reloaded.volume > 0
        report[name] = {'size_mm':reloaded.extents.round(2).tolist(),'one_closed_solid':True}
    report['assembled_height_mm'] = round(CHASSIS_HEIGHT + cover_profile[-1][0],2)
    report['cover_interference_mm3'] = round((chassis ^ assembled_cover).volume(),6)
    (OUTPUT/'mesh-checks.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))
