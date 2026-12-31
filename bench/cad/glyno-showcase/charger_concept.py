"""Slate-blue Glyno charger shape study. No electrical design is implied."""
from export_glyno import chassis, assembled_cover, box, loft, m, np, trimesh, OUTPUT

# The pack enters from the battery end and stops above the receiver centre.
outside = loft([(6.7,28.9,27.4,5.5),(7.4,29.4,27.9,5.7),
                (11.9,30,29.0,6.0),(14.9,30,29.4,6.0),
                (16.8,29.8,29.2,5.9),(17.7,29.3,28.8,5.8),
                (18.4,28.3,27.9,5.6),(18.8,26.9,26.7,5.3),
                (19.0,24.8,24.5,4.9)]).translate((-11,0,0))
opening = box((31,26.05,13.15),( -26.5,-13.025,0))
device_cavity = loft([(13.8,27,24,4.0),(17.5,27,24,4.0)]).translate((-11,0,0))
# An open-bottom saddle with an unsealed electronics volume in this study.
# Drop an access opening through the inner roof for the later pack subassembly.
service_cut = loft([(13.0,25,22,3.5),(14.0,25,22,3.5)]).translate((-11,0,0))
pack = outside - opening - device_cavity - service_cut
assert pack.status() == m.Error.NoError and len(pack.decompose()) == 1
housing = chassis + assembled_cover
assert all(((pack.translate((dx,0,0))) ^ housing).volume() < .001 for dx in np.linspace(-51,0,103))
mesh=pack.to_mesh()
model=trimesh.Trimesh(vertices=mesh.vert_properties[:,:3],faces=mesh.tri_verts)
assert model.is_watertight
model.apply_translation((0,0,-model.bounds[0,2]))
model.export(OUTPUT/'03_Glyno_Charger_Saddle_Fit.stl')
print('Charger shape clears housing along 103 sampled slide positions')
