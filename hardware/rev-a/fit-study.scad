// BHARATI Rev A mechanical fit study. All dimensions are millimetres.
// Views: exploded, closed, or gasket (standalone fit coupon).
view = "exploded";
length = 50;
width = 34;
height = 15;
corner = 7;
wall = 2;
base = 2;
// Placeholder dimensions. Check the final window and clearance on the bench.
window_l = 12;
window_w = 8;
gasket_l = 18;
gasket_w = 14;
gasket_h = 1.2;
seat_depth = 0.6;
seat_clearance = 0.25;
gap = view == "exploded" ? 8 : 0;
$fn = 64;

module slab(l,w,h,r) {
  linear_extrude(h) offset(r=r)
    square([l-2*r,w-2*r],center=true);
}
module top_shell() {
  difference() {
    slab(length,width,height-base,corner);
    translate([0,0,-0.01])
      slab(length-2*wall,width-2*wall,height-base-wall+0.01,corner-wall);
  }
}
module skin_base() {
  difference() {
    slab(length,width,base,corner);
    translate([0,0,-0.01]) slab(window_l,window_w,base+0.02,2);
    translate([0,0,-0.01])
      slab(gasket_l+2*seat_clearance,gasket_w+2*seat_clearance,seat_depth+0.01,3.5);
  }
}
module optical_gasket() {
  difference() {
    slab(gasket_l,gasket_w,gasket_h,3.2);
    translate([0,0,-0.01]) slab(window_l,window_w,gasket_h+0.02,2);
  }
}
if (view == "gasket") optical_gasket();
else assembly();

module assembly() {
  color("#223343",0.45) translate([0,0,base+gap]) top_shell();
  color("#223343") translate([0,0,-gap]) skin_base();
  // Conductive surface envelopes only. Dimensions and routing await electrode selection.
  // Two underside EDA contacts flank the optical gasket.
  for (x=[-15,15]) color("silver") translate([x-3,-4,-gap-0.2]) cube([6,8,0.2]);
  // ECG wrist reference and opposite-finger top contact.
  color("silver") translate([-5,9,-gap-0.2]) cube([10,3,0.2]);
  color("silver") translate([-6,8,height+gap]) cube([12,4,0.2]);
  // Placeholder solids represent assembled space, including connectors where possible.
  color("#337d6b") translate([-20,-11,2.8]) cube([40,22,0.8]);
  color("#4264a1") translate([-19,-6.6,3.6]) cube([16.6,13.2,2.4]);
  color("#b3bdcb") translate([-1,-10,6.1]) cube([22,20,4]);
  color("#bd863e") translate([6,0,10.2]) cylinder(d=23,h=1);
  color("#d88050") translate([-5,-3,2]) cube([10,6,0.8]);
  color("#434b44") translate([0,0,seat_depth-gasket_h-2*gap]) optical_gasket();
}
