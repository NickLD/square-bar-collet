// Square bar collet for a 3-jaw lathe chuck — parametric.
// Remix of "Square bar collet set 2mm .. 12mm" by 3DTux
// https://www.printables.com/model/311597 (CC BY-NC 4.0)
// Print flange-down, 100% infill, no supports.
// For the original's exact shape: set every [Improvements] value to 0 / off.

/* [Bar] */
// Units for bar_size only (everything else is mm)
units = "mm"; // [mm:Millimetres, in:Inches]
// Side of the square bar, in the units above (e.g. 6 mm or 0.25 in)
bar_size = 6; // [0.125:0.0001:50]
// Extra room added to the bore side, mm (original uses 0)
clearance = 0; // [0:0.01:1]

/* [Improvements] */
// Round cut-outs at the bore corners so the bar seats on its flats, not on the printer-rounded corners. 0 = off
corner_relief_d = 1; // [0:0.1:3]
// Round hole at each slot end to spread the stress that cracks the thin wall there. 0 = off
slot_end_d = 1.5; // [0:0.1:4]
// Chamfer at both ends of the bore: lead-in for the bar, cancels elephant's foot at the bed. 0 = off
bore_chamfer = 0.5; // [0:0.1:2]
// Auto grip length is at least this many times the bar size (bigger bars get a taller collet). 0 = original height
grip_ratio = 2; // [0:0.1:4]
// Engrave the bar size into the flange's bottom face (the face you see in the chuck)
size_label = true;
label_depth = 0.4; // [0.2:0.1:1]

/* [Body] */
// Leave the 0s for auto: the original's body for small bars, growing for bigger bars
// Flange diameter (sits against the jaw faces), 0 = auto
flange_d = 0; // [0:0.5:120]
flange_h = 2; // [1:0.5:8]
// Distance from the axis to each jaw flat, 0 = auto
flat_r = 0; // [0:0.25:60]
// Radius the triangle corners are rounded off at, 0 = auto
corner_r = 0; // [0:0.5:60]
// Height of the triangle section, 0 = auto
prism_h = 0; // [0:1:150]
// Round nose on top, 0 = auto
nose_d = 0; // [0:0.5:120]
// Height of the nose, 0 = auto
nose_h = 0; // [0:1:150]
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
relief = min(corner_relief_d, bore / 4); // capped so small bores keep most of each flat
// Auto body: original sizes, grown for big bars to keep its 1.25 mm wall outside the bore corners
auto_r = max(9.75, bore * sqrt(2) / 2 + relief / 2 + 1.25);
nose_d_ = nose_d > 0 ? nose_d : 2 * auto_r;
flat_r_ = flat_r > 0 ? flat_r : auto_r;
corner_r_ = corner_r > 0 ? corner_r : auto_r + 5.25;
flange_d_ = flange_d > 0 ? flange_d : 2 * corner_r_;
slot_r_ = slot_r > 0 ? slot_r : corner_r_ - 2;
// Auto heights: the original's 2 + 20 + 14 mm, stretched so the total is at least grip_ratio * bore
grow = max(1, (grip_ratio * bore - flange_h) / 34);
prism_h_ = prism_h > 0 ? prism_h : 20 * grow;
nose_h_ = nose_h > 0 ? nose_h : 14 * grow;
w = slot_w > 0 ? slot_w : max(0.5, (bar - 2) / 10);
end_d = slot_end_d > 0 ? max(slot_end_d, w) : w;
h = flange_h + prism_h_ + nose_h_;

// "1-1/4" for 1.25 etc. (denominators up to 64), else the decimal
function frac(x) =
  let(d = [for (d = [1, 2, 4, 8, 16, 32, 64]) if (abs(x * d - round(x * d)) < 1e-6) d][0],
      whole = floor(x + 1e-9), n = d == undef ? 0 : round(x * d) - whole * d)
  d == undef ? str(x) : str(whole > 0 ? str(whole) : "", whole > 0 && n > 0 ? "-" : "", n > 0 ? str(n, "/", d) : "");
label = units == "in" ? str(frac(bar_size), "\"") : str(bar_size, "mm");

assert(bore >= 1, "bar_size too small (check units)");
assert(bore * sqrt(2) + relief + 1 <= min(nose_d_, 2 * flat_r_),
  "Bar too big: bore corners break through the nose or the jaw flats");
assert(slot_r_ > nose_d_ / 2 && slot_r_ < min(corner_r_, flange_d_ / 2),
  "slot_r must be past the nose but inside the corners/flange, or the collet falls apart or won't flex");

difference() {
  union() {
    cylinder(d = flange_d_, h = flange_h);
    // Triangle (flats for the jaws) with rounded-off corners
    linear_extrude(flange_h + prism_h_)
      intersection() {
        rotate(90) circle(r = 2 * flat_r_, $fn = 3);
        circle(r = corner_r_);
      }
    cylinder(d = nose_d_, h = h - nose_chamfer);
    translate([0, 0, h - nose_chamfer]) cylinder(d1 = nose_d_, d2 = nose_d_ - 2 * nose_chamfer, h = nose_chamfer);
  }
  // Square bore with corner reliefs
  translate([0, 0, -1]) linear_extrude(h + 2) {
    square(bore, center = true);
    if (relief > 0)
      for (x = [-1, 1], y = [-1, 1]) translate([x, y] * bore / 2) circle(d = relief, $fn = 24);
  }
  // Bore chamfers, bottom and top
  if (bore_chamfer > 0)
    for (z = [0, h]) translate([0, 0, z]) mirror([0, 0, z > 0 ? 1 : 0]) translate([0, 0, -0.01])
      linear_extrude(bore_chamfer + 0.01, scale = bore / (bore + 2 * bore_chamfer))
        square(bore + 2 * bore_chamfer, center = true);
  // Slots through the triangle corners, full height, ending in a stress-relief hole
  for (i = [0 : slots - 1])
    rotate(90 + i * 360 / slots)
      translate([0, 0, -1]) linear_extrude(h + 2) {
        hull() { circle(d = w, $fn = 24); translate([slot_r_ - w / 2, 0]) circle(d = w, $fn = 24); }
        translate([slot_r_ - end_d / 2, 0]) circle(d = end_d, $fn = 32);
      }
  // Size label on the bottom face, between the slots; mirrored so it reads from below
  if (size_label) {
    inner = bore * sqrt(2) / 2 + relief / 2 + bore_chamfer;
    band = flange_d_ / 2 - inner;
    ts = min(5, band * 0.5, 1.1 * flange_d_ / 2 / (0.75 * len(label)));
    translate([0, -(inner + flange_d_ / 2) / 2, -0.01]) linear_extrude(label_depth + 0.01)
      mirror([1, 0]) text(label, size = ts, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
  }
}
