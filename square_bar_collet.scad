// Square bar collet for a 3-jaw lathe chuck — parametric.
// Remix of "Square bar collet set 2mm .. 12mm" by 3DTux
// https://www.printables.com/model/311597 (CC BY-NC 4.0)
// Defaults match the original STLs. Print flange-down, 100% infill, no supports.

/* [Bar] */
// Units for bar_size only (everything else is mm)
units = "mm"; // [mm:Millimetres, in:Inches]
// Side of the square bar, in the units above (e.g. 6 mm or 0.25 in)
bar_size = 6; // [0.125:0.0001:50]
// Extra room added to the bore side, mm (original uses 0)
clearance = 0; // [0:0.01:1]

/* [Body] */
// Leave the 0s for auto: the original's body up to a 12 mm bar, growing for bigger bars
// Flange diameter (sits against the jaw faces), 0 = auto
flange_d = 0; // [0:0.5:120]
flange_h = 2; // [1:0.5:8]
// Distance from the axis to each jaw flat, 0 = auto
flat_r = 0; // [0:0.25:60]
// Radius the triangle corners are rounded off at, 0 = auto
corner_r = 0; // [0:0.5:60]
prism_h = 20; // [5:1:60]
// Round nose on top, 0 = auto
nose_d = 0; // [0:0.5:120]
nose_h = 14; // [1:1:60]
nose_chamfer = 0.5; // [0:0.1:3]

/* [Slots] */
// Number of slots (3 = one through each triangle corner)
slots = 3; // [2:1:6]
// Slot width, 0 = original rule: 0.5 up to 7 mm bar, then +0.1 per mm
slot_w = 0; // [0:0.1:3]
// How far out the slots reach; the solid ring beyond keeps the segments joined. 0 = auto
slot_r = 0; // [0:0.5:60]

/* [Hidden] */
$fn = 96;
bar = bar_size * (units == "in" ? 25.4 : 1);
bore = bar + clearance;
// Auto body: original sizes, grown past a 12 mm bar to keep its 1.25 mm wall at the bore corners
auto_r = max(9.75, bore * sqrt(2) / 2 + 1.25);
nose_d_ = nose_d > 0 ? nose_d : 2 * auto_r;
flat_r_ = flat_r > 0 ? flat_r : auto_r;
corner_r_ = corner_r > 0 ? corner_r : auto_r + 5.25;
flange_d_ = flange_d > 0 ? flange_d : 2 * corner_r_;
slot_r_ = slot_r > 0 ? slot_r : corner_r_ - 2;
w = slot_w > 0 ? slot_w : max(0.5, (bar - 2) / 10);
h = flange_h + prism_h + nose_h;

assert(bore * sqrt(2) + 1 <= min(nose_d_, 2 * flat_r_),
  "Bar too big: bore corners break through the nose or the jaw flats");
assert(bore >= 1, "bar_size too small (check units)");
assert(slot_r_ > nose_d_ / 2 && slot_r_ < min(corner_r_, flange_d_ / 2),
  "slot_r must be past the nose but inside the corners/flange, or the collet falls apart or won't flex");

difference() {
  union() {
    cylinder(d = flange_d_, h = flange_h);
    // Triangle (flats for the jaws) with rounded-off corners
    linear_extrude(flange_h + prism_h)
      intersection() {
        rotate(90) circle(r = 2 * flat_r_, $fn = 3);
        circle(r = corner_r_);
      }
    cylinder(d = nose_d_, h = h - nose_chamfer);
    translate([0, 0, h - nose_chamfer]) cylinder(d1 = nose_d_, d2 = nose_d_ - 2 * nose_chamfer, h = nose_chamfer);
  }
  translate([0, 0, -1]) linear_extrude(h + 2) square(bore, center = true);
  // Round-ended slots through the triangle corners, full height
  for (i = [0 : slots - 1])
    rotate(90 + i * 360 / slots)
      translate([0, 0, -1]) linear_extrude(h + 2)
        hull() { circle(d = w, $fn = 24); translate([slot_r_ - w / 2, 0]) circle(d = w, $fn = 24); }
}
