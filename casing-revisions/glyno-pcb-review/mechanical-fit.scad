// BHARATI curved wrist fit with flush magnetic charging puck. All dimensions in mm.
// Select "shell" or "base" for individual exports in print orientation.
view = "exploded"; // [exploded, closed, layout, shell, base, charger, charger_body, charger_lid, bridge_gauge, verify, seam_bead, optical_window, button_boot, light_bar, force_puck, wordmark]
wall = 1.4;
roof = 1.2;
shoulder = 3.2;
base_thickness = 1.2;
wrist_sag = 0.90;          // centre rise along the strap direction on the first fit sample
outer_radius = 9;
board = [40,22,0.8];       // bare PCB
board_top_parts = 2.6;     // installed height target, including solder
cell = [24,20,4.4];        // reserved size around DNK 402020 protected pack
protection_bay = [10,8,2.5]; // current cutoff/protection hardware allowance
thermal_land = [12,8,0.25]; // insulated graphite laminate and bonding allowance
graphite_sheet = [11,7,0.07]; // Panasonic EYG-S091207, trimmed from stock
source_size = [4,4,1.2];     // provisional hot package above PCB top
bridge_xy = 5;
jacket_xy = 5.4;
guide_opening = 6;
installed_pad_z = 0.45;      // each dielectric pad, installed thickness target
source_keepout = 7;
bay_center = [-14,5.5];
land_center = [-13.5,-5.5];
board_to_cell_min = 0.8;     // nominal separation only, check cell supplier requirements
sensor = [5.6,3.3,1.55];   // MAX30102 package, mounted on PCB underside
sensor_carrier = [14,10,1.2]; // mechanical allowance for an optical baffle
receiver = [15.9,15.9,1.05]; // 15.5 x 0.85 mm worst case plus fit and bond allowance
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
pin_center_z = 3.8;
lug_thickness = 4.4;
lug_radius = lug_thickness/2;
lug_height = 5.2;
lip_gap = 0.35;            // removable base to shell clearance per side
$fn = 64;
eps = 0.02;

board_z = base_thickness+sensor.z+sensor_to_board;
board_top = board_z+board.z+board_top_parts;
minimum_body_height = board_top+board_to_cell_min+cell.z+roof_pad+receiver.z+roof;
body = [50,31,14.85];
wrist_half_span = body.x/2;
wrist_radius = (wrist_half_span*wrist_half_span+wrist_sag*wrist_sag)/(2*wrist_sag);
function wrist_z(x) = abs(x) >= wrist_half_span ? 0 :
    sqrt(wrist_radius*wrist_radius-x*x)-(wrist_radius-wrist_sag);
assert(wrist_sag > 0 && wrist_sag <= 0.95, "Confirm optical window stack before increasing the curve.");
assert(board_z > base_thickness+wrist_sag, "Curved base intersects the PCB.");

assert(minimum_body_height <= body.z + 0.00001, "Internal stack exceeds the 14.85 mm body.");
inside = [body.x-2*wall,body.y-2*wall];
roof_z = body.z-roof;
receiver_z = roof_z-receiver.z;
laminate_z = roof_z-thermal_land.z;
source_z = board_z+board.z;
source_top = source_z+source_size.z;
bridge_z = source_top+installed_pad_z;
bridge_height = laminate_z-installed_pad_z-bridge_z;
guide_bottom = roof_z-3.2;
assert(bridge_height > 0 && jacket_xy < guide_opening && guide_opening < thermal_land.y);
cell_z = receiver_z-roof_pad-cell.z;
assert(cell_z-board_top >= board_to_cell_min-eps, "Insufficient board-to-cell separation.");
assert(bay_center.x+protection_bay.x/2 < cell_center_x-cell.x/2, "Protection bay overlaps cell.");
assert(land_center.x+thermal_land.x/2 < cell_center_x-cell.x/2, "Thermal land overlaps cell.");
assert(window.x < sensor_carrier.x && window.y < sensor_carrier.y, "Optical baffle needs a bearing surface around the window.");
assert(land_center.x+thermal_land.x/2 < receiver_x-receiver.x/2, "Graphite land overlaps receiver envelope.");
assert(sensor_carrier.x+2*(pocket_gap+1) < board.x-5 && sensor_carrier.y+2*(pocket_gap+1) < board.y-5, "Sensor pocket conflicts with board supports.");

module plate(size,r,h) {
    linear_extrude(h) offset(r=r) square([size.x-2*r,size.y-2*r],center=true);
}
// Shared surface keeps the base and shell seam aligned through the curve.
module below_wrist_surface(offset) {
    rotate([90,0,0]) linear_extrude(height=80,center=true)
        polygon(concat([[-36,-3],[36,-3],[36,offset]],
            [for (i=[48:-1:0]) let(x=-wrist_half_span+i*body.x/48)
                [x,offset+wrist_z(x)]],
            [[-36,offset]]));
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
// Component placement envelopes generated from placement.csv.
part_U1 = [11.5,1.8,10.9,16,3.8,6.4];
part_U2 = [0,0,5.8,3.5,1.40,3.00];
part_U3 = [0,0,3.2,2.7,3.8,4.8];
part_U4 = [-12,0,5,4,1.70,2.90];
part_U5 = [-6,6.6,2.3,2.3,3.8,4.8];
part_SW1 = [0.8,-9,7.2,4.2,3.8,5.6];
part_FS1 = [14.18,-3.05,16.2,8.2,2.15,2.55];
part_M1 = [-13.5,5.5,6.3,6.3,7.4,10.15];
part_U6 = [-14.6,6.1,3.4,5.3,3.8,5.2];
part_U7 = [-13.5,-5.5,4,4,3.8,5.0];
part_U8 = [-7.3,-4.5,6.0,4.4,3.8,5.1];
part_U9 = [-4.8,1.6,3,3,3.8,5.0];
part_L1 = [-8.3,1.6,2.6,2.3,3.8,5.2];
part_U10 = [-6.6,-8.4,3.2,3.1,3.8,5.4];
part_U11 = [0.3,5.2,2.5,3.4,3.8,5.15];
part_U12 = [-2.4,-4.0,2.5,2.5,3.8,4.8];
part_U13 = [-2.4,7.8,1.8,1.8,3.8,4.8];
part_ANT1 = [22.8,0,0.45,15.8,5.1,11.7];
part_J1 = [-9,8.5,2.4,2.8,3.8,4.8];
part_J2 = [-7.6,-1.35,4.2,1.4,3.8,4.8];
part_J3 = [-14,9.9,4,1.4,3.8,4.8];
part_J4 = [-12,3.3,4.6,1.5,2.55,3.00];
part_J5 = [14.3,1.8,4.1,1.6,2.55,3.00];
part_U14 = [12,0,4,3,11.6,12.3];
part_J6 = [11.8,-8.4,10,3.8,3.8,3.9];
module placed(p, lift=0) {
    envelope([p[2],p[3],p[5]-p[4]],p[4]+lift,p[0],p[1]);
}
module motor_volume(lift=0) {
    translate([part_M1[0],part_M1[1],part_M1[4]+lift])
        cylinder(d=part_M1[2],h=part_M1[5]-part_M1[4]);
}
light_x = 19.05;
light_mid_y = -6.15;
light_spacing = 3.0;
light_pipe_d = 1.30;
light_base_z = 4.75;

module at_indicator() {
    for (side=[-1,1])
        translate([light_x,light_mid_y+side*light_spacing/2,0]) children();
}
// Both D1 and D2 feed a single bonded diffuser with two optical stems.
light_bar_width = 1.95;
light_opening_width = 2.20;
light_flange_width = 3.80;
light_flange_top = roof_z-0.10;
light_flange_depth = 0.45;
module indicator_capsule(diameter,z,height) {
    hull() at_indicator() translate([0,0,z])
        cylinder(d=diameter,h=height,$fn=40);
}
module light_bar() {
    union() {
        at_indicator() translate([0,0,light_base_z])
            cylinder(d=light_pipe_d,h=light_flange_top-light_base_z,$fn=40);
        indicator_capsule(light_flange_width,light_flange_top-light_flange_depth,light_flange_depth);
        indicator_capsule(light_bar_width,light_flange_top-eps,body.z-light_flange_top+eps);
    }
}

// Glyno wordmark, outlined from Snell Roundhand Bold for portable STL generation.
engraving_depth = 0.16;
module wordmark_outline() {
    offset(r=0.075,$fn=10) union() {
        polygon(points=[[-7.4323,5.3651],[-7.6051,5.2994],[-7.7561,5.1944],[-7.8852,5.05],[-8.0077,4.8235],[-8.0616,4.4613],[-8.0393,4.1997],[-7.9836,4.0164],[-7.1731,4.3637],[-6.2368,4.6131],[-5.4464,4.7124],[-4.6914,4.6726],[-4.3284,4.5843],[-4.1296,4.4988],[-3.9682,4.3899],[-3.8472,4.2557],[-3.7665,4.0963],[-3.7211,3.8097],[-3.7446,3.5937],[-3.8151,3.405],[-3.9327,3.2436],[-4.1403,3.0652],[-4.594,2.8412],[-5.1846,2.7067],[-5.8586,2.6703],[-6.5453,2.7596],[-7.0254,2.9242],[-7.4629,3.1984],[-7.8655,3.5931],[-8.3402,3.172],[-8.7354,2.7325],[-9.0805,2.2434],[-9.3503,1.7148],[-9.5229,1.1598],[-9.5685,0.6989],[-9.5136,0.2265],[-9.4367,0.0257],[-9.3468,-0.1108],[-9.1988,-0.2494],[-9.0519,-0.3336],[-8.7265,-0.4025],[-8.3273,-0.35],[-7.8983,-0.1706],[-7.5455,0.0593],[-7.2458,0.3322],[-7.0926,0.5373],[-6.6833,1.2879],[-6.51,1.4678],[-6.2893,1.5916],[-5.9448,1.6528],[-5.7173,1.6418],[-5.6155,1.6057],[-5.5816,1.5455],[-5.6001,1.423],[-5.7402,1.1299],[-6.2042,0.4392],[-6.5828,-0.3042],[-6.9795,-0.8564],[-7.5751,-1.4766],[-8.2333,-1.9647],[-8.6038,-2.1657],[-9.0034,-2.332],[-9.4319,-2.4603],[-9.7713,-2.5205],[-10.2477,-2.5496],[-10.582,-2.5299],[-10.9949,-2.4531],[-11.3094,-2.3355],[-11.5313,-2.2037],[-11.7194,-2.0355],[-11.8717,-1.8303],[-11.9679,-1.5853],[-12.0,-1.2994],[-11.9559,-0.9707],[-11.8573,-0.7383],[-11.6925,-0.5682],[-11.4518,-0.4952],[-11.2194,-0.5136],[-11.0022,-0.6266],[-10.9089,-0.7725],[-10.8778,-0.9844],[-10.9171,-1.1682],[-11.0353,-1.2994],[-11.2322,-1.3782],[-11.267,-1.5792],[-11.23,-1.959],[-11.0822,-2.1932],[-10.8914,-2.3204],[-10.612,-2.4008],[-10.1493,-2.4315],[-9.8059,-2.4014],[-9.4843,-2.3112],[-9.1846,-2.1608],[-8.8151,-1.8939],[-8.5584,-1.6593],[-7.953,-0.9221],[-7.2158,0.2166],[-7.2354,0.2363],[-7.8732,-0.2307],[-8.373,-0.4703],[-8.9701,-0.6253],[-9.4883,-0.6204],[-9.7333,-0.5621],[-9.9491,-0.4649],[-10.2182,-0.2461],[-10.3582,-0.0594],[-10.4632,0.1506],[-10.5682,0.6406],[-10.5617,1.0191],[-10.4742,1.4799],[-10.3002,1.9115],[-10.064,2.3126],[-9.6954,2.7702],[-9.2655,3.1813],[-8.6902,3.6139],[-8.1017,3.977],[-8.1805,4.4299],[-8.1581,4.6678],[-8.0908,4.8827],[-7.9787,5.0747],[-7.7711,5.2813],[-7.4323,5.4438],[-4.3511,3.9573],[-4.4164,4.2475],[-4.6143,4.4611],[-4.7449,4.5206],[-5.009,4.5781],[-5.5455,4.5885],[-6.1145,4.4808],[-6.7149,4.2768],[-7.2797,4.0016],[-7.7867,3.6522],[-7.3841,3.2596],[-6.9411,3.0005],[-6.4255,2.8668],[-5.8365,2.8548],[-5.2587,2.9761],[-4.798,3.2092],[-4.5835,3.4001],[-4.4561,3.5743],[-4.3774,3.7609]],
                paths=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121],[122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140]]);
        polygon(points=[[-1.4077,4.4889],[-4.9515,-1.1911],[-5.2416,-1.7899],[-5.2863,-2.0476],[-5.2435,-2.2313],[-5.1152,-2.3101],[-4.8568,-2.2686],[-4.5086,-2.087],[-4.1839,-1.8507],[-3.7506,-1.4569],[-3.2562,-0.9363],[-2.3035,0.2166],[-2.2149,0.187],[-2.7686,-0.5213],[-3.3727,-1.2234],[-3.9661,-1.7967],[-4.3949,-2.138],[-4.7897,-2.3637],[-5.1961,-2.4765],[-5.5449,-2.4833],[-5.8672,-2.3739],[-5.9995,-2.2281],[-6.0738,-1.8999],[-6.0115,-1.5496],[-5.8244,-1.1093],[-5.2469,-0.0788],[-2.5004,4.4299]],
                paths=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26]]);
        polygon(points=[[-5.1386,-3.1698],[-5.4075,-3.1637],[-5.5767,-3.1939],[-5.7949,-3.2956],[-5.9167,-3.4011],[-6.019,-3.5347],[-6.1304,-3.7636],[-6.2018,-4.2133],[-6.1386,-4.6323],[-5.949,-4.9619],[-5.6516,-5.1944],[-5.3875,-5.2929],[-5.1925,-5.322],[-4.7613,-5.3022],[-4.4463,-5.2316],[-4.1444,-5.114],[-3.7623,-4.8987],[-3.4035,-4.6289],[-3.0664,-4.309],[-2.7471,-3.9497],[-2.373,-3.4542],[-1.8365,-2.6261],[-0.945,-1.0927],[-0.9647,-1.073],[-1.435,-1.5976],[-1.8926,-2.0025],[-2.3444,-2.2973],[-2.685,-2.442],[-3.1019,-2.4883],[-3.3842,-2.4074],[-3.4996,-2.3035],[-3.5789,-2.1712],[-3.6265,-2.0235],[-3.6406,-1.805],[-3.559,-1.436],[-3.2879,-0.851],[-2.146,1.073],[-1.1025,1.1124],[-2.3921,-0.9253],[-2.712,-1.5048],[-2.832,-1.8271],[-2.8539,-2.0142],[-2.7965,-2.1635],[-2.6453,-2.2507],[-2.3716,-2.1981],[-2.0218,-1.9852],[-1.6288,-1.6512],[-1.2142,-1.217],[-0.7981,-0.7026],[-0.4809,-0.246],[0.0197,0.5906],[0.2658,1.073],[1.2305,1.1124],[-0.8368,-2.5201],[-0.5228,-2.4113],[-0.1077,-2.2134],[0.3024,-1.9582],[0.7,-1.6631],[1.1767,-1.2445],[1.6197,-0.7906],[2.4512,0.2461],[2.5299,0.1772],[1.7916,-0.7629],[1.0391,-1.5145],[0.5371,-1.9161],[0.0197,-2.2543],[-0.5053,-2.512],[-0.9253,-2.6481],[-1.4372,-3.4094],[-2.0279,-4.0864],[-2.6973,-4.6464],[-3.0615,-4.8778],[-3.4454,-5.073],[-3.988,-5.2766],[-4.4178,-5.3785],[-4.8674,-5.4334],[-5.3345,-5.4406],[-5.8671,-5.3798],[-6.2147,-5.2814],[-6.5134,-5.1281],[-6.7553,-4.9161],[-6.9587,-4.5797],[-7.0287,-4.1444],[-6.974,-3.79],[-6.7807,-3.4732],[-6.6247,-3.3332],[-6.4397,-3.2218],[-6.0015,-3.0805],[-5.6427,-3.0426],[-5.2879,-3.0565],[-5.1386,-3.0812]],
                paths=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90]]);
        polygon(points=[[2.5103,-0.6989],[3.0285,-0.053],[3.3594,0.3025],[3.8117,0.7074],[4.2231,0.9943],[4.5644,1.1576],[4.8203,1.2188],[5.1276,1.2215],[5.401,1.1203],[5.5183,1.0069],[5.6175,0.8202],[5.6505,0.6005],[5.627,0.3757],[5.5565,0.1477],[5.4389,-0.0837],[4.5037,-1.452],[4.3574,-1.7276],[4.2947,-1.9858],[4.3103,-2.1652],[4.3992,-2.2806],[4.5809,-2.3108],[4.7573,-2.248],[5.0057,-2.1017],[5.4296,-1.7557],[6.2298,-0.9215],[7.1764,0.2067],[7.2748,0.1575],[6.1241,-1.1999],[5.6274,-1.7214],[5.2327,-2.0782],[4.8961,-2.3117],[4.5694,-2.4458],[4.233,-2.4906],[3.9394,-2.4497],[3.7235,-2.3272],[3.5833,-2.1395],[3.5133,-1.9265],[3.515,-1.6616],[3.5698,-1.4334],[3.7162,-1.1222],[4.6514,0.2166],[4.8212,0.5313],[4.8622,0.7717],[4.7941,0.9253],[4.6171,0.9934],[4.3987,0.9583],[4.1247,0.8121],[3.8203,0.5764],[3.0982,-0.1598],[2.2127,-1.3016],[1.5554,-2.3626],[0.5611,-2.3921],[2.6481,1.073],[3.7703,1.1124],[2.4906,-0.6792]],
                paths=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54]]);
        polygon(points=[[12.0,0.1575],[11.7585,-0.1117],[11.5324,-0.3052],[11.2811,-0.4481],[11.0785,-0.5017],[10.8391,-0.507],[10.6204,-0.4523],[10.4348,-0.3391],[10.2379,-0.1378],[10.1422,-0.4599],[9.9618,-0.8707],[9.7875,-1.1641],[9.5133,-1.5214],[9.1944,-1.8359],[8.9286,-2.0405],[8.5436,-2.2655],[8.2325,-2.398],[7.9102,-2.4904],[7.5791,-2.5402],[7.2359,-2.5458],[6.9151,-2.4884],[6.6424,-2.362],[6.4873,-2.2395],[6.3068,-2.0071],[6.2266,-1.8236],[6.1624,-1.388],[6.2149,-0.933],[6.3724,-0.4955],[6.6229,-0.0837],[6.937,0.2824],[7.3098,0.6003],[7.8294,0.9175],[8.279,1.1025],[8.7263,1.207],[9.0566,1.2305],[9.3858,1.1988],[9.7465,1.0578],[9.9583,0.8801],[10.1179,0.6679],[10.2251,0.4295],[10.3139,0.0722],[10.4184,-0.132],[10.5706,-0.2866],[10.7646,-0.3741],[10.9955,-0.3918],[11.2781,-0.3238],[11.5997,-0.1138],[11.9409,0.2363],[7.4225,-2.4315],[7.5865,-2.4129],[7.8053,-2.3303],[8.1821,-2.0478],[8.5817,-1.5811],[8.9665,-0.933],[9.2545,-0.2694],[9.425,0.3874],[9.4392,0.644],[9.4086,0.8307],[9.3372,0.9746],[9.221,1.0699],[9.0074,1.1124],[8.7886,1.0793],[8.5699,0.9802],[8.3533,0.8225],[7.8955,0.327],[7.4634,-0.3861],[7.1277,-1.1911],[7.0243,-1.5904],[6.9893,-1.9098],[7.0212,-2.1498],[7.0927,-2.2937],[7.2089,-2.389]],
                paths=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47],[48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71]]);
    }
}
module wordmark_recess() {
    translate([0,0,body.z-engraving_depth])
        linear_extrude(engraving_depth+eps) wordmark_outline();
}

module curved_layer(lo,hi) {
    intersection() {
        children();
        difference() { below_wrist_surface(hi); below_wrist_surface(lo); }
    }
}
module seam_band() {
    difference() {
        plate([body.x-0.64,body.y-0.64],outer_radius-0.32,3);
        plate([body.x-2.24,body.y-2.24],outer_radius-1.12,3);
    }
}
module seam_bead() {
    curved_layer(base_thickness-0.30,base_thickness) seam_band();
}
module optical_window() {
    union() {
        curved_layer(0,0.32) plate([11.70,7.70],0.85,3);
        curved_layer(0.30,0.36) plate([9.80,5.80],0.80,3);
    }
}
module force_puck() {
    translate([10.2,-3.05,1.17]) cylinder(d=4,h=0.90);
}
button_z = 4.73;
button_membrane = 0.32;
button_seat_depth = 0.55;
shell_graphite = "#47525e";
module button_face(size, radius, start_y, depth) {
    translate([part_SW1.x,start_y,button_z])
        rotate([-90,0,0]) plate(size,radius,depth);
}
module button_boot() {
    union() {
        // The visible face meets the straight shell wall at y = -15.50.
        button_face([6.00,2.80],0.40,-body.y/2,button_membrane);
        translate([part_SW1.x-0.85,-body.y/2+button_membrane-eps,button_z-0.40])
            cube([1.7,3.85,0.80]);
    }
}
module dock_indicator_aperture() {
    hull() at_indicator() translate([0,0,-eps])
        cylinder(d=3.60,h=dock_top+dock_lid_thickness+2*eps);
}
module electronics(lift=0) {
    color("Goldenrod") placed(part_U2,lift);
    color("Teal") for (p=[part_U1,part_U3,part_U4,part_U5,part_U6,part_U8,part_U9,part_L1,
        part_U10,part_U11,part_U12,part_U13,part_SW1,part_J1,part_J2,part_J3,part_J4,part_J5,part_J6])
        placed(p,lift);
    color("SlateGray") placed(part_FS1,lift/2);
    color("Silver") motor_volume(2*lift);
    color("Orange") placed(part_ANT1,2*lift);
    color("Orange") placed(part_U14,2*lift);
    color("Orange") envelope([1.1,1.8,0.95],source_z+lift,light_x,light_mid_y+light_spacing/2);
    color("LimeGreen") envelope([1.1,1.8,0.95],source_z+lift,light_x,light_mid_y-light_spacing/2);
    for (r=[[18.75,-1.90],[17.45,-7.65]])
        color("SlateGray") envelope([1.5,1,0.6],source_z+lift,r.x,r.y);
    color([0.62,0.86,0.91,0.60]) translate([0,0,2*lift]) light_bar();
}
module cover() {
    difference() {
        union() {
            softened_body(body,outer_radius,base_thickness,body.z,shoulder);
            strap_lugs();
        }
        softened_body(inside,outer_radius-wall,base_thickness-eps,roof_z,shoulder-wall);
        below_wrist_surface(base_thickness);
        pin_sockets();
        keeper_pockets();
        // Interior-installed diffuser. Its inner flange bonds continuously to the roof.
        indicator_capsule(light_opening_width,roof_z-eps,roof+2*eps);
        wordmark_recess();
        button_face([6.20,3.00],0.50,-body.y/2-eps,button_seat_depth+eps);
        // Slot under the bonded flexible button membrane.
        translate([part_SW1[0]-2.2,-body.y/2-eps,4.03])
            cube([4.4,2.1,1.4]);
    }
    coil_guides(receiver[0]/2, receiver_x, roof_z-0.95, 0.95+eps, 1.1);
    thermal_bridge_guides();
    // Cantilever for the motor. Its left support avoids the PCB and cell.
    translate([-20.1,2.5,6.7]) cube([9.9,5.2,0.7]);
    translate([-20.1,2.5,6.7]) cube([2.2,5.2,roof_z-6.7+eps]);
}
// Guide arms start outside the graphite landing and locate the insulated bridge.
module thermal_bridge_guides() {
    for (side=[-1,1])
        translate([land_center.x,land_center.y,guide_bottom])
        scale([1,side,1])
        union() {
            translate([-3.5,4.15,0]) cube([7,1.2,roof_z-guide_bottom+eps]);
            translate([-3.5,guide_opening/2,0]) cube([7,2.35,1.55]);
        }
}
module thermal_at_center(size,z) {
    envelope(size,z,land_center.x,land_center.y);
}
module thermal_stack(lift=0) {
    color("#d38839") thermal_at_center(source_size,source_z+lift);
    color("#c4e0ea") thermal_at_center([jacket_xy,jacket_xy,installed_pad_z],source_top+2*lift);
    color("#cb8152") thermal_at_center([bridge_xy,bridge_xy,bridge_height],bridge_z+2*lift);
    color([0.82,0.86,0.89,0.38]) difference() {
        thermal_at_center([jacket_xy,jacket_xy,bridge_height],bridge_z+2*lift);
        thermal_at_center([bridge_xy,bridge_xy,bridge_height+2*eps],bridge_z+2*lift-eps);
    }
    color("#c4e0ea") thermal_at_center([jacket_xy,jacket_xy,installed_pad_z],laminate_z-installed_pad_z+2*lift);
    color("#8c9297") thermal_at_center(thermal_land,laminate_z+3*lift);
    if (lift>0)
        color("#292c2f") thermal_at_center(graphite_sheet,laminate_z+3*lift-eps);
}
module bottom() {
    difference() {
        union() {
            intersection() {
                plate(body,outer_radius,base_thickness+wrist_sag+eps);
                below_wrist_surface(base_thickness);
            }
            difference() {
                intersection() {
                    plate([inside.x-2*lip_gap,inside.y-2*lip_gap],outer_radius-wall-lip_gap,base_thickness+wrist_sag+1+eps);
                    below_wrist_surface(base_thickness+1);
                }
                translate([0,0,-eps])
                    plate([inside.x-2*lip_gap-2,inside.y-2*lip_gap-2],outer_radius-wall-lip_gap-1,base_thickness+wrist_sag+1+3*eps);
            }
            for (x=[-1,1],y=[-1,1])
                translate([x*(board.x/2-2),y*(board.y/2-2),base_thickness-eps])
                    cylinder(d=3,h=board_z-base_thickness+eps);
            fences(sensor_carrier,base_thickness-eps,sensor_carrier.z+eps);
        }
        below_wrist_surface(0);
        // Interior recess retains a closed skin-contact wall beneath the thermal island.
        translate([-14.9,-2.4,1.58]) cube([5.8,4.8,1.55]);
        // Blind force-sensor pocket leaves a continuous curved wrist-side wall.
        translate([10.2,-3.05,1.17]) cylinder(d=4.3,h=1.10);
        // Recess in the curved mating face for a continuous bonded seam.
        curved_layer(base_thickness-0.30,base_thickness+eps) seam_band();
        // Wrist-side counterseat for the bonded, shouldered optical window.
        curved_layer(-eps,0.48) plate(window,1,3);
        // Clear the extreme end of the force strip without cutting the outer side wall.
        translate([21.9,-7.35,2.10]) cube([0.58,8.55,0.58]);
        translate([0,0,-eps]) plate([10,6],0.90,base_thickness+wrist_sag+2*eps);
    }
}
module hardware(lift=0) {
    color("SeaGreen") envelope(board,board_z+lift);
    electronics(lift);
    color("Silver") envelope(cell,cell_z+2*lift,cell_center_x);
    thermal_stack(lift);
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

// Band steel keepers sit in blind recesses accessed from the inside.
magnet_x = -17.5;
magnet_spacing = 14;
insert_diameter = 4.2;
keeper_depth = 0.50;
keeper_roof_skin = roof-keeper_depth;
keeper_disc_z = roof_z+0.06;
keeper_disc_thickness = 0.40;
magnet_floor = 0.90;
magnet_depth = 1.55;
magnet_pedestal_top = 4.05;
assert(keeper_roof_skin >= 0.70-eps);
assert(keeper_disc_z+keeper_disc_thickness < roof_z+keeper_depth);
assert(magnet_floor + magnet_depth < magnet_pedestal_top);
module at_magnets() {
    for (y=[-magnet_spacing/2,magnet_spacing/2])
        translate([magnet_x,y,0]) children();
}
module keeper_pockets() {
    at_magnets() translate([0,0,roof_z-eps])
        cylinder(d=insert_diameter,h=keeper_depth+eps);
}
module internal_keepers() {
    at_magnets() translate([0,0,keeper_disc_z])
        cylinder(d=4,h=keeper_disc_thickness);
}

// The flat deck sits against the outer face of the band.
dock_size = [54.4,35.4];
dock_radius = 10.7;
dock_inner = [51.4,32.4];
dock_depth = 0;
dock_floor = 1.2;
dock_top = 9;
dock_lid_thickness = 1.5;
tx_diameter = 20.5; // Würth 760308101104 per ST TN1442
tx_height = 2.8;
tx_spacer = 0.60;
puck_board_z = 4.4;
puck_board_size = [19.6,16.6,0.8];
puck_board_x = -15.6;
puck_port_x = -dock_size.x/2;
assert(puck_board_z > magnet_pedestal_top);
assert(puck_board_x+puck_board_size.x/2 < receiver_x-tx_diameter/2);
module transmitter_coil() {
    translate([receiver_x,0,dock_floor+tx_spacer])
        cylinder(d=tx_diameter,h=tx_height);
}
module puck_electronics() {
    // The polygon is extracted from draft KiCad Edge.Cuts.
    color("SeaGreen") translate([0,0,puck_board_z])
        linear_extrude(puck_board_size.z) polygon([[-25.4, 8.3], [-5.8, 8.3], [-5.8, -8.3], [-25.4, -8.3], [-25.4, -4.55], [-20.42, -4.55], [-20.42, 4.55], [-25.4, 4.55]]);
    color("SteelBlue") envelope([11,16,2.45],puck_board_z+puck_board_size.z,-13.8,0);
    color("Silver") translate([puck_port_x,-4.49,3.35]) cube([6.55,8.98,3.16]);
}
module dock_body() {
    difference() {
        union() {
            difference() {
                plate(dock_size,dock_radius,dock_top);
                translate([0,0,dock_floor])
                    plate(dock_inner,dock_radius-1.5,dock_top-dock_floor+eps);
            }
            // Nonmetallic locator under the captive coil, plus four assembly guides.
            translate([receiver_x,0,dock_floor-eps])
                cylinder(d=tx_diameter-0.10,h=tx_spacer+eps);
            coil_guides(tx_diameter/2+0.35,receiver_x,dock_floor-eps,2.0,1.6);
            // Two short ledges reach the left side wall and support the top-side board.
            for (y=[-8.3,7.0])
                translate([-26,y,puck_board_z-0.60]) cube([4.6,1.3,0.60]);
            at_magnets() cylinder(d=8.4,h=magnet_pedestal_top);
        }
        // Open pockets on the inside of the puck. The floor facing the band is flat.
        at_magnets() translate([0,0,magnet_floor])
            cylinder(d=insert_diameter,h=magnet_pedestal_top-magnet_floor+eps);
        // Clear the rear of the receptacle where it passes the outside edges of the magnet pedestals.
        // The relief stops to the left of both magnet pockets.
        translate([-21.05,-4.75,3.25]) cube([0.65,9.5,1.15]);
        dock_indicator_aperture();
        // USB-C opening.
        translate([-dock_size.x/2-eps,-5.2,2]) cube([3.2,10.4,4.6]);
    }
}
module dock_lid() {
    difference() {
      union() {
        translate([0,0,dock_top]) plate(dock_size,dock_radius,dock_lid_thickness);
        translate([0,0,dock_top-0.8]) difference() {
            plate([dock_inner.x-0.6,dock_inner.y-0.6],dock_radius-1.8,0.8+eps);
            translate([0,0,-eps])
                plate([dock_inner.x-2.8,dock_inner.y-2.8],dock_radius-2.9,0.8+3*eps);
        }
    }
      dock_indicator_aperture();
    }
}
module dock_preview() {
    color("#7f8d79") translate([0,0,body.z]) dock_body();
    color("DarkGoldenrod") translate([0,0,body.z]) transmitter_coil();
    translate([0,0,body.z]) puck_electronics();
    color("LightSteelBlue") at_magnets() translate([0,0,body.z+magnet_floor+magnet_depth-1.5])
        cylinder(d=4,h=1.5);
    color([0.38,0.51,0.39,0.55]) translate([0,0,body.z+4]) dock_lid();
}
echo(body=body, wrist_sag=wrist_sag, center_depth=body.z-wrist_sag, source_top=source_top, bridge_height=bridge_height, roof_inside=roof_z);
if(view=="verify") {
    // A witness cube makes an empty interference check exportable.
    translate([80,0,0]) cube(1);
    intersection() {
        hardware();
        union() { cover(); bottom(); optical_window(); button_boot(); seam_bead(); force_puck(); }
    }
    translate([0,250,0]) intersection() {
        union() { optical_window(); button_boot(); seam_bead(); light_bar(); force_puck(); internal_keepers(); }
        union() { cover(); bottom(); }
    }
    translate([0,300,0]) intersection() {
        internal_keepers();
        union() { hardware(); light_bar(); }
    }
    translate([0,50,0]) intersection() {
        union() { cover(); bottom(); }
        translate([0,0,body.z]) dock_body();
    }
    translate([0,100,0]) intersection() {
        dock_body();
        dock_lid();
    }
    translate([0,150,0]) intersection() {
        cover();
        bottom();
    }
    translate([0,200,0]) intersection() {
        union() { transmitter_coil(); puck_electronics(); }
        union() { dock_body(); dock_lid(); }
    }
} else if(view=="seam_bead") {
    seam_bead();
} else if(view=="optical_window") {
    optical_window();
} else if(view=="button_boot") {
    button_boot();
} else if(view=="force_puck") {
    force_puck();
} else if(view=="light_bar") {
    translate([0,0,-light_base_z]) light_bar();
} else if(view=="wordmark") {
    wordmark_recess();
} else if(view=="shell") {
    translate([0,0,body.z]) rotate([180,0,0]) cover();
} else if(view=="base") {
    bottom();
} else if(view=="charger_body") {
    translate([0,0,dock_depth]) dock_body();
} else if(view=="bridge_gauge") {
    cube([jacket_xy,jacket_xy,bridge_height]);
} else if(view=="charger_lid") {
    translate([0,0,dock_top+dock_lid_thickness]) rotate([180,0,0]) dock_lid();
} else {
    gap = view=="exploded" ? 5 : 0;
    color("DimGray") bottom();
    color("#4a9a88") translate([0,0,gap*0.55]) seam_bead();
    color("#94c5d1") translate([0,0,-gap*0.55]) optical_window();
    color(shell_graphite) translate([0,-gap,4*gap]) button_boot();
    color("#777f85") translate([0,0,gap*0.6]) force_puck();
    hardware(gap);
    if(view=="charger") dock_preview();
    color("LightSteelBlue") translate([0,0,3.6*gap]) internal_keepers();
    if(view!="layout") color(shell_graphite,view=="closed"?1:0.82)
        translate([0,0,4*gap]) cover();
}
