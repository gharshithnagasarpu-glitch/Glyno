// BHARATI removable-base fit study. All dimensions in mm.
// Select "shell" or "base" for individual exports in print orientation.
view = "exploded"; // [exploded, closed, shell, base, layout]
body = [50,31,12];
wall = 1.4;
roof = 1.2;
shoulder = 3.2;
base_thickness = 1.2;
outer_radius = 9;
board = [40,22,0.8];       // bare PCB
board_top_parts = 2.4;     // conservative full-board component keepout
cell = [22,20,4];          // placeholder including protection PCB
sensor = [14,10,1.2];      // placeholder including its carrier
window = [12,8];
cell_center_x = 4;
pocket_gap = 0.5;          // each side of sensor and cell
roof_pad = 0.5;            // allowance above cell
sensor_to_board = 0.4;
lip_gap = 0.35;            // removable base to shell clearance per side
$fn = 64;
eps = 0.02;

inside = [body.x-2*wall,body.y-2*wall];
roof_z = body.z-roof;
board_z = base_thickness+sensor.z+sensor_to_board;
board_top = board_z+board.z+board_top_parts;
cell_z = roof_z-roof_pad-cell.z;
assert(cell_z > board_top, "Battery and populated PCB envelopes overlap.");
assert(window.x < sensor.x && window.y < sensor.y, "Sensor needs a bearing surface around the window.");
assert(sensor.x+2*(pocket_gap+1) < board.x-5 && sensor.y+2*(pocket_gap+1) < board.y-5, "Sensor pocket conflicts with board supports.");

module plate(size,r,h) {
    linear_extrude(h) offset(r=r) square([size.x-2*r,size.y-2*r],center=true);
}
module envelope(size,z,x=0) {
    translate([x-size.x/2,-size.y/2,z]) cube(size);
}
// Short side fences leave both ends open for lead exits and inspection.
module fences(size,z,h,x=0) {
    for (side=[-1,1])
        translate([x,side*(size.y/2+pocket_gap+0.5),z+h/2])
            cube([size.x-2,1,h],center=true);
}
// Quarter-round shoulder with a flat central land. The inner shoulder follows
// the outside contour to retain material around the perimeter.
module ring_slice(size,r,z,inset) {
    translate([0,0,z]) plate([size.x-2*inset,size.y-2*inset],r-inset,eps);
}
module softened_body(size,r,start,top,bend) {
    transition = top-bend;
    translate([0,0,start]) plate(size,r,transition-start);
    for(i=[0:7]) hull() {
        for(j=[i,i+1]) let(a=90*j/8)
            ring_slice(size,r,transition+(bend-eps)*sin(a),bend*(1-cos(a)));
    }
}
module cover() {
    difference() {
        softened_body(body,outer_radius,base_thickness,body.z,shoulder);
        softened_body(inside,outer_radius-wall,base_thickness-eps,roof_z,shoulder-wall);
    }
    fences(cell,roof_z-2,2+eps,cell_center_x);
}
module bottom() {
    difference() {
        union() {
            plate(body,outer_radius,base_thickness);
            // A clearance-fit lip locates the cap for unpowered dry fitting.
            translate([0,0,base_thickness-eps]) difference() {
                plate([inside.x-2*lip_gap,inside.y-2*lip_gap],outer_radius-wall-lip_gap,1+eps);
                translate([0,0,-eps]) plate([inside.x-2*lip_gap-2,inside.y-2*lip_gap-2],outer_radius-wall-lip_gap-1,1+4*eps);
            }
            for (x=[-1,1],y=[-1,1])
                translate([x*(board.x/2-2),y*(board.y/2-2),base_thickness-eps])
                    cylinder(d=3,h=board_z-base_thickness+eps);
            fences(sensor,base_thickness-eps,sensor.z+eps);
        }
        translate([0,0,-eps]) plate(window,1,base_thickness+2*eps);
    }
}
module preview_components(lift=0) {
    color("Goldenrod") envelope(sensor,base_thickness+lift);
    color("SeaGreen") envelope(board,board_z+2*lift);
    color([0.22,0.47,0.42,0.25]) envelope([board.x,board.y,board_top_parts],board_z+board.z+2*lift);
    color("Silver") envelope(cell,cell_z+3*lift,cell_center_x);
}
if (view=="base") bottom();
else if (view=="shell") translate([0,0,body.z]) rotate([180,0,0]) cover();
else {
    exploded = view=="exploded" ? 5 : 0;
    color("DimGray") bottom();
    preview_components(exploded);
    if(view!="layout") color([0.18,0.2,0.2,view=="closed"?0.22:0.75])
        translate([0,0,4*exploded]) cover();
}
