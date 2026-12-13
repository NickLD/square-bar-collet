// Square bar collet for a 3-jaw lathe chuck — parametric.
// Remix of "Square bar collet set 2mm .. 12mm" by 3DTux
// https://www.printables.com/model/311597 (CC BY-NC 4.0)
// Defaults match the original STLs. Print flange-down, 100% infill, no supports.

/* [Bar] */
// Side of the square bar (mm)
bar_size = 6; // [2:0.5:12]
// Extra room added to the bore side (original uses 0)
clearance = 0; // [0:0.05:1]

/* [Body] */
// Flange diameter (sits against the jaw faces)
flange_d = 30; // [20:0.5:80]
flange_h = 2; // [1:0.5:8]
// Distance from the axis to each jaw flat
flat_r = 9.75; // [5:0.25:30]
// Radius the triangle corners are rounded off at
corner_r = 15; // [8:0.5:40]
prism_h = 20; // [5:1:60]
// Round nose on top
nose_d = 19.5; // [8:0.5:60]
nose_h = 14; // [1:1:60]
nose_chamfer = 0.5; // [0:0.1:3]

/* [Slots] */
// Number of slots (3 = one through each triangle corner)
slots = 3; // [2:1:6]
// Slot width, 0 = original rule: 0.5 up to 7 mm bar, then +0.1 per mm
slot_w = 0; // [0:0.1:3]
// How far out the slots reach; the solid ring beyond keeps the segments joined
slot_r = 13; // [5:0.5:40]

/* [Hidden] */
$fn = 96;
bore = bar_size + clearance;
w = slot_w > 0 ? slot_w : max(0.5, (bar_size - 2) / 10);
h = flange_h + prism_h + nose_h;

assert(bore * sqrt(2) + 1 <= min(nose_d, 2 * flat_r),
  "Bar too big: bore corners break through the nose or the jaw flats");
assert(slot_r > nose_d / 2 && slot_r < min(corner_r, flange_d / 2),
  "slot_r must be past the nose but inside the corners/flange, or the collet falls apart or won't flex");

difference() {
  union() {
    cylinder(d = flange_d, h = flange_h);
    // Triangle (flats for the jaws) with rounded-off corners
    linear_extrude(flange_h + prism_h)
      intersection() {
        rotate(90) circle(r = 2 * flat_r, $fn = 3);
        circle(r = corner_r);
      }
    cylinder(d = nose_d, h = h - nose_chamfer);
    translate([0, 0, h - nose_chamfer]) cylinder(d1 = nose_d, d2 = nose_d - 2 * nose_chamfer, h = nose_chamfer);
  }
  translate([0, 0, -1]) linear_extrude(h + 2) square(bore, center = true);
  // Round-ended slots through the triangle corners, full height
  for (i = [0 : slots - 1])
    rotate(90 + i * 360 / slots)
      translate([0, 0, -1]) linear_extrude(h + 2)
        hull() { circle(d = w, $fn = 24); translate([slot_r - w / 2, 0]) circle(d = w, $fn = 24); }
}
