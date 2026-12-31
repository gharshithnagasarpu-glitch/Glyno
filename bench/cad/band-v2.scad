// BHARATI V2 concept, millimetres. Electronics fit and thermal testing pending.
// Select a part for export. Assembly includes a visual fabric strap.
part = "assembly"; // assembly, exploded, shell, base, pack, pack_lid
L=46; W=29; H=12; R=6; wall=2; clearance=0.4;
pack_L=50; pack_W=35; pack_H=9; pack_z=H+clearance;
$fn=64;
module rounded(l,w,h,r) {
  linear_extrude(h) offset(r=r) square([l-2*r,w-2*r],center=true);
}
module screws(d,h) {
  for(x=[-1,1],y=[-1,1]) translate([x*(L/2-6),y*(W/2-5),0]) cylinder(d=d,h=h);
}
module shell() {
  difference() {
    union() {
      difference() {
        rounded(L,W,H,R);
        translate([0,0,-0.01]) rounded(L-2*wall,W-2*wall,H-wall,R-wall);
      }
      screws(5.5,H-2);
      // Rails along both sides guide the charging sleeve.
      for(y=[-1,1]) translate([-17.5,y*(W/2)-1,7])
        cube([35,2,1.5]);
      // Fabric loops at the two ends.
      for(x=[-1,1]) translate([x*(L/2+2),0,1])
        difference() {
          rounded(8,25,3,2);
          translate([0,0,-0.01]) rounded(3,21,3.02,1);
        }
    }
    screws(1.7,6);
  }
}
module base() {
  difference() {
    rounded(L,W,2,R);
    translate([0,0,-0.01]) rounded(14,10,2.02,3);
    screws(2.4,2.02);
  }
}
module pack() {
  difference() {
    union() {
      // Battery compartment floor, walls and an open top.
      difference() {
        rounded(pack_L,pack_W,pack_H,5);
        translate([0,0,2]) rounded(pack_L-4,pack_W-4,pack_H,3);
      }
      // Open-ended sleeve slides over the device along its length.
      for(y=[-1,1]) translate([0,y*(W/2+clearance+1),-6.4])
        difference() {
          translate([-pack_L/2,-1,0]) cube([pack_L,2,7]);
          translate([-pack_L/2-0.01,y>0 ? -1.01 : 0,0.6]) cube([pack_L+0.02,1.01,2.7]);
        }
      // A closed stop at one end limits travel.
      translate([pack_L/2-1,-pack_W/2+5,-3])
        cube([1,pack_W-10,3.5]);
    }
    // Provisional USB-C connector opening on the pack.
    translate([-5,-pack_W/2-0.01,3]) cube([10,2.02,4]);
  }
}
module pack_lid() { rounded(pack_L,pack_W,1.5,5); }
module strap() {
  // Display-only strap extending from the loop fittings.
  for(x=[-1,1]) translate([x*(L/2+28),0,1])
    color([0.13,0.2,0.23]) rounded(49,21,1.8,2);
}
module assembly(explode=0) {
  color([0.18,0.26,0.31]) shell();
  color([0.3,0.4,0.44]) translate([0,0,-2-explode/2]) base();
  strap();
  color([0.55,0.78,0.70]) translate([0,0,pack_z+explode]) pack();
  color([0.67,0.88,0.79]) translate([0,0,pack_z+pack_H+explode*1.6]) pack_lid();
}
if(part=="assembly") assembly();
else if(part=="exploded") assembly(16);
else if(part=="shell") shell();
else if(part=="base") base();
else if(part=="pack") translate([0,0,6.4]) pack();
else if(part=="pack_lid") pack_lid();
