// BHARATI hardware envelope study with inductive receiver and vapour chamber. All dimensions in mm.
// Select "shell" or "base" for individual exports in print orientation.
view = "exploded"; // [exploded, closed, layout, shell, base, charger, charger_body, charger_lid, verify, verify_entry]
wall = 1.4;
roof = 1.2;
shoulder = 3.2;
base_thickness = 1.2;
outer_radius = 9;
board = [40,22,0.8];       // bare PCB
board_top_parts = 2.4;     // conservative full-board component keepout
cell = [24,20,4.4];        // reserved size around DNK 402020 protected pack
protection_bay = [10,8,2.5]; // current cutoff/protection hardware allowance
thermal_land = [12,8,0.8];   // complete vapour chamber and dielectric stack, provisional
bay_center = [-14,5.5];
land_center = [-13.5,-5.5];
board_to_cell_min = 0.8;     // nominal separation only, check cell supplier requirements
sensor = [5.6,3.3,1.55];   // MAX30102 package, mounted on PCB underside
sensor_carrier = [14,10,1.2]; // mechanical allowance for an optical baffle
receiver = [21.2,21.2,1.2]; // assembly envelope for TDK WR202020-18M8-G
receiver_x = 5;
window = [12,8];
cell_center_x = 6;
pocket_gap = 0.5;          // each side of sensor and cell
roof_pad = 1.0;            // provisional thermistor, insulation and cell allowance
sensor_to_board = 0.25;    // cell-independent optical standoff to base
strap_width = 20;
strap_side_clearance = 0.10;
pin_socket_d = 1.10;       // provisional until measured on the supplied pin
pin_socket_depth = 1.30;  // measured from the inner lug face
pin_center_x = 29;
pin_center_z = 4.3;
lug_thickness = 4.4;
lug_radius = lug_thickness/2;
lug_height = 5.2;
lip_gap = 0.35;            // removable base to shell clearance per side
$fn = 64;
eps = 0.02;

board_z = base_thickness+sensor.z+sensor_to_board;
board_top = board_z+board.z+board_top_parts;
minimum_body_height = board_top+board_to_cell_min+cell.z+roof_pad+receiver.z+roof;
body = [50,31,ceil(minimum_body_height*2)/2];
inside = [body.x-2*wall,body.y-2*wall];
roof_z = body.z-roof;
receiver_z = roof_z-receiver.z;
cell_z = receiver_z-roof_pad-cell.z;
assert(cell_z-board_top >= board_to_cell_min-eps, "Insufficient board-to-cell separation.");
assert(bay_center.x+protection_bay.x/2 < cell_center_x-cell.x/2, "Protection bay overlaps cell.");
assert(land_center.x+thermal_land.x/2 < cell_center_x-cell.x/2, "Thermal land overlaps cell.");
assert(window.x < sensor_carrier.x && window.y < sensor_carrier.y, "Optical baffle needs a bearing surface around the window.");
assert(land_center.x+thermal_land.x/2 < receiver_x-receiver.x/2, "Vapour chamber overlaps receiver envelope.");
assert(sensor_carrier.x+2*(pocket_gap+1) < board.x-5 && sensor_carrier.y+2*(pocket_gap+1) < board.y-5, "Sensor pocket conflicts with board supports.");

module plate(size,r,h) {
    linear_extrude(h) offset(r=r) square([size.x-2*r,size.y-2*r],center=true);
}
module envelope(size,z,x=0,y=0) {
    translate([x-size.x/2,y-size.y/2,z]) cube(size);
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
lug_face_y = strap_width/2+strap_side_clearance;
assert(pin_socket_depth+1 < lug_thickness);
assert(pin_socket_d < lug_height-2);

module strap_lugs() {
    for (end=[-1,1],side=[-1,1])
        scale([end,side,1])
        translate([0,lug_face_y,pin_center_z-lug_height/2])
        intersection() {
            // A wide rounded root merges with the short-end shell wall.
            hull() {
                for(x=[body.x/2-2.5,pin_center_x])
                    translate([x,lug_thickness/2,0]) cylinder(r=lug_radius,h=lug_height);
            }
            translate([body.x/2-6,0,-eps]) cube([16,lug_thickness,lug_height+2*eps]);
        }
}
module pin_sockets() {
    for (x=[-pin_center_x,pin_center_x],side=[-1,1])
        translate([x,side*(lug_face_y-eps),pin_center_z])
            rotate([-side*90,0,0])
                cylinder(d=pin_socket_d,h=pin_socket_depth+eps);
}
module cover() {
    difference() {
        union() {
            softened_body(body,outer_radius,base_thickness,body.z,shoulder);
            strap_lugs();
            band_rails();
        }
        softened_body(inside,outer_radius-wall,base_thickness-eps,roof_z,shoulder-wall);
        pin_sockets();
        keeper_seat();
    }
    coil_guides(receiver[0]/2, receiver_x, roof_z-0.95, 0.95+eps, 1.1);
    // Low guide ribs mark the insulated spreader footprint inside the roof.
    translate([land_center.x,land_center.y,0])
        fences(thermal_land,roof_z-0.55,0.55+eps);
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
            fences(sensor_carrier,base_thickness-eps,sensor_carrier.z+eps);
        }
        translate([0,0,-eps]) plate(window,1,base_thickness+2*eps);
    }
}
module hardware(lift=0) {
    color("Goldenrod") envelope(sensor,board_z-sensor.z+lift);
    color("SeaGreen") envelope(board,board_z+lift);
    color([0.22,0.47,0.42,0.25]) envelope([board.x,board.y,board_top_parts],board_z+board.z+lift);
    color("Silver") envelope(cell,cell_z+2*lift,cell_center_x);
    color("SteelBlue") envelope(protection_bay,board_top+0.5+2*lift,bay_center.x,bay_center.y);
    color("#b87333") envelope(thermal_land,roof_z-thermal_land.z+3*lift,land_center.x,land_center.y);
    color("DarkGoldenrod") translate([receiver_x,0,receiver_z+3*lift])
        cylinder(d=receiver.x,h=receiver.z);
}
// Four indexed posts leave open side channels for both coil leads.
module coil_guides(inner_radius, x, z, h, post_d) {
    for(angle=[45,135,225,315])
        translate([x+(inner_radius+post_d/2)*cos(angle),
            (inner_radius+post_d/2)*sin(angle),z])
            cylinder(d=post_d,h=h);
}

// Rails are outside the sealed electronics cavity. The wide rail keys the clip.
rail_start = -16;
rail_end = 16;
rail_bottom = 8.3;
rail_height = 2.5;
rail_inner = 15.1;
rail_edges = [17.5,19.4]; // negative and positive sides
slide_clearance = 0.35;
seat_diameter = 3.2;
seat_depth = 1.6;
seat_y = 17.4;
seat_z = 9.55;
stop_face = rail_start-slide_clearance;
module band_rails() {
    for(side=[-1,1])
        let(edge=rail_edges[side<0?0:1])
        scale([1,side,1])
        translate([rail_start,rail_inner,rail_bottom])
            cube([rail_end-rail_start,edge-rail_inner,rail_height]);
}
module keeper_seat() {
    translate([rail_start-eps,seat_y,seat_z])
        scale([1,1,0.40]) rotate([0,90,0])
        cylinder(d=seat_diameter,h=seat_depth+eps);
}
module clip_tracks() {
    for(side=[-1,1])
        let(edge=rail_edges[side<0?0:1])
        scale([1,side,1]) {
            // Outside wall and return lip form an open-ended C channel.
            translate([-20,edge+slide_clearance,rail_bottom-body.z-1.4])
                cube([40,1.45,body.z-rail_bottom+2.1]);
            translate([-20,15.85,rail_bottom-body.z-1.4])
                cube([40,edge+slide_clearance+1.45-15.85,1.05]);
            translate([-19,15.4,-eps])
                cube([38,edge+slide_clearance+1.45-15.4,0.9]);
        }
    // The keyed side stops longitudinal travel and houses the magnet envelope.
    translate([-20,15.85,rail_bottom-body.z-1.4])
        cube([stop_face+20,19.4+slide_clearance+1.45-15.85,4.15]);
}
module clip_magnet_seat() {
    translate([stop_face+eps,seat_y,seat_z-body.z])
        scale([1,1,0.40]) rotate([0,-90,0])
        cylinder(d=seat_diameter,h=seat_depth+eps);
}
// The clip deck rests at Z=0 in clip coordinates.
dock_size = [54.4,35.4];
dock_radius = 10.7;
dock_inner = [51.4,32.4];
dock_depth = body.z-rail_bottom+1.4;
dock_floor = 1.2;
dock_top = 9;
dock_lid_thickness = 1.5;
tx_diameter = 20.5; // Würth 760308101105 maximum drawing OD
tx_height = 2.8;
module dock_body() {
    difference() {
        union() {
            difference() {
                plate(dock_size,dock_radius,dock_top);
                translate([0,0,dock_floor])
                    plate(dock_inner,dock_radius-1.5,dock_top-dock_floor+eps);
            }
            coil_guides(tx_diameter/2+0.35,receiver_x,dock_floor-eps,1.3,1.6);
            clip_tracks();
        }
        clip_magnet_seat();
        // Provisional USB-C opening. Confirm the selected connector and board.
        translate([-dock_size.x/2-eps,-5.2,2]) cube([3.2,10.4,4.6]);
    }
}
module dock_lid() {
    union() {
        translate([0,0,dock_top]) plate(dock_size,dock_radius,dock_lid_thickness);
        translate([0,0,dock_top-0.8]) difference() {
            plate([dock_inner.x-0.6,dock_inner.y-0.6],dock_radius-1.8,0.8+eps);
            translate([0,0,-eps])
                plate([dock_inner.x-2.8,dock_inner.y-2.8],dock_radius-2.9,0.8+3*eps);
        }
    }
}
module dock_preview() {
    color("#7f8d79") translate([0,0,body.z]) dock_body();
    color("DarkGoldenrod") translate([receiver_x,0,body.z+dock_floor])
        cylinder(d=tx_diameter,h=tx_height);
    color([0.38,0.51,0.39,0.55]) translate([0,0,body.z+4]) dock_lid();
}
echo(body=body, minimum_body_height=minimum_body_height, cell_to_board=cell_z-board_top);
if(view=="verify_entry") {
    translate([80,0,0]) cube(1);
    for(offset=[-36,-24,-12,-4,0])
        translate([0,-2*offset,0]) intersection() {
            cover();
            translate([offset,0,body.z]) dock_body();
        }
} else if(view=="verify") {
    // A witness cube makes an empty interference check exportable.
    translate([80,0,0]) cube(1);
    intersection() {
        hardware();
        union() { cover(); bottom(); }
    }
    translate([0,50,0]) intersection() {
        union() { cover(); bottom(); }
        translate([0,0,body.z]) dock_body();
    }
    translate([0,100,0]) intersection() {
        dock_body();
        dock_lid();
    }
} else if(view=="shell") {
    translate([0,0,body.z]) rotate([180,0,0]) cover();
} else if(view=="base") {
    bottom();
} else if(view=="charger_body") {
    translate([0,0,dock_depth]) dock_body();
} else if(view=="charger_lid") {
    translate([0,0,dock_top+dock_lid_thickness]) rotate([180,0,0]) dock_lid();
} else {
    gap = view=="exploded" ? 5 : 0;
    color("DimGray") bottom();
    hardware(gap);
    if(view=="charger") dock_preview();
    if(view!="layout") color([0.18,0.2,0.2,view=="closed"?0.22:0.75])
        translate([0,0,4*gap]) cover();
}
