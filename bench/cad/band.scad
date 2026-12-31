// Dimensions in millimetres. Defaults are placeholders for fit checks.
part = "layout"; // layout, tray, lid, blank, fixture
body_l = 58;
body_w = 38;
body_h = 16;
corner = 5;
wall = 2.4;
floor_h = 3;
lid_h = 2.4;
strap_w = 20;
strap_gap = 3.4;
ear_l = 8;
fit = 0.3; // Clearance per side.
usb_w = 12;
usb_h = 7;
usb_x = 0; // Side opening along the length.
usb_z = 4;
window_l = 14;
window_w = 10;
seat_l = 20;
seat_w = 16;
seat_depth = 1.5;
pilot_d = 1.7; // Starting point for M2; test with the actual screw and print.
clearance_d = 2.4;
boss_d = 6.4;
fixture_l = 80;
fixture_w = 50;
sample_l = 32;
sample_w = 22;
sample_h = 9;
$fn = 48;
eps = 0.02;

assert(corner > wall && body_l > 2*corner && body_w > 2*corner);
assert(floor_h > seat_depth && usb_z > floor_h && usb_z + usb_h < body_h);
assert(seat_l > window_l + 2*fit && seat_w > window_w + 2*fit);
assert(seat_l < body_l - 2*wall && seat_w < body_w - 2*wall);
assert(strap_w + 2*wall <= body_w && ear_l > strap_gap + 2*wall);
assert(abs(usb_x) + usb_w/2 < body_l/2 - 12);
assert(sample_l + 2*wall < fixture_l && sample_w + 2*wall < fixture_w);

module rounded(l, w, h, r) {
  linear_extrude(h)
    offset(r)
      square([l - 2*r, w - 2*r], center=true);
}

module fastener_positions() {
  for (x = [-1, 1], y = [-1, 1])
    translate([x*(body_l/2-8), y*(body_w/2-7), 0]) children();
}

module tray() {
  difference() {
    union() {
      difference() {
        rounded(body_l, body_w, body_h, corner);
        translate([0,0,floor_h])
          rounded(body_l-2*wall, body_w-2*wall, body_h-floor_h+eps, corner-wall);
      }
      fastener_positions() cylinder(d=boss_d, h=body_h);
      for (side = [-1,1])
        translate([side*(body_l/2+ear_l/2-0.6),0,0])
          rounded(ear_l+1.2, strap_w+2*wall, floor_h+1, 1.5);
    }
    fastener_positions()
      translate([0,0,body_h-5]) cylinder(d=pilot_d, h=5+eps);
    translate([usb_x-usb_w/2, -body_w/2-eps, usb_z])
      cube([usb_w, wall+2*eps, usb_h]);
    translate([-window_l/2,-window_w/2,-eps])
      cube([window_l,window_w,floor_h+2*eps]);
    translate([-seat_l/2,-seat_w/2,floor_h-seat_depth])
      cube([seat_l,seat_w,seat_depth+eps]);
    for (side = [-1,1])
      translate([side*(body_l/2+ear_l/2)-strap_gap/2,-strap_w/2,-eps])
        cube([strap_gap,strap_w,floor_h+1+2*eps]);
  }
}

module lid() {
  difference() {
    rounded(body_l, body_w, lid_h, corner);
    fastener_positions()
      translate([0,0,-eps]) cylinder(d=clearance_d, h=lid_h+2*eps);
  }
}

module blank() {
  translate([-seat_l/2+fit,-seat_w/2+fit,0])
    cube([seat_l-2*fit,seat_w-2*fit,seat_depth]);
}

module fixture() {
  fixture_h = sample_h + 3;
  difference() {
    rounded(fixture_l, fixture_w, fixture_h, 4);
    translate([-sample_l/2-fit,-sample_w/2-fit,3])
      cube([sample_l+2*fit,sample_w+2*fit,sample_h+eps]);
    // Finger relief beside the recess for lifting a sealed sample holder.
    translate([sample_l/2+fit,0,3])
      cylinder(d=14,h=sample_h+eps);
  }
}

if (part == "tray") tray();
else if (part == "lid") lid();
else if (part == "blank") blank();
else if (part == "fixture") fixture();
else if (part == "layout") {
  tray();
  translate([0, body_w+8, 0]) lid();
  translate([0, -body_w/2-fixture_w/2-8, 0]) fixture();
  translate([body_l/2+ear_l+seat_l/2+8, 0, 0]) blank();
}
