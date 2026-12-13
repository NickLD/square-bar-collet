# Customizable Square Bar Collet
[![Open in OpenSCAD Customizer](https://img.shields.io/badge/Open%20in-OpenSCAD%20Customizer-f9d72c)](https://openscad.app/#/gh/NickLD/square-bar-collet/square_bar_collet.scad)

A 3-jaw chuck can't hold a square bar on centre. This collet can. Push the bar into the square hole, then clamp the collet's three flats in the chuck jaws. Three slots let it close down on the bar.

Remix of [Square bar collet set 2mm .. 12mm](https://www.printables.com/model/311597-square-bar-collet-set-2mm-12mm) by **3DTux** (CC BY-NC 4.0), rebuilt in OpenSCAD so every dimension can be changed, with a few improvements on top (below). Turn the improvements off and it matches the original STLs.

![Square bar collet](showcase/img/hero.png)

## Using the Customizer

1. Pick **units** (mm or inches). It only applies to bar_size; everything else is in mm.
2. Set **bar_size** to the side of your square bar, e.g. 6 mm or 0.25 in. Any size up to 50 (mm or in), to 4 decimal places, so 6.35 mm or 0.1875 in both work. Type it in the box for an exact value.
3. Leave the body settings at **0** to auto-size. Small bars get the original body size; from about 11 mm up the body grows to keep the same wall thickness, and from 18 mm up it also gets taller (see grip_ratio). Enter your own values to fit your chuck.

Useful extras:
- **clearance:** extra room in the square hole. The original uses 0. Try 0.1-0.3 mm if the bar won't go in.
- **slot_w:** 0 follows the original (0.5 mm up to a 7 mm bar, then 0.1 mm wider per mm). Set a value to override it.
- **slot_r:** how far out the slots reach. The solid ring left beyond them holds the three segments together.

## Improvements over the original

All on by default. Set any of them to 0 (or untick the label) to turn it off.

- **corner_relief_d:** round cut-outs at the corners of the square hole. Printers round off inside corners, so a sharp-edged bar would rest on those corners instead of its flats. With the reliefs it seats flat on all four faces and sits on centre.
- **slot_end_d:** each slot ends in a round hole. That spreads the stress in the thin wall past the slot end, which is where a collet cracks if the chuck is over-tightened.
- **bore_chamfer:** a chamfer at both ends of the hole. It gives the bar a lead-in and cancels elephant's foot, which otherwise narrows the hole at the flange end.
- **grip_ratio:** the auto height grows so the collet is at least this many times as tall as the bar (2× by default). Up to an 18 mm bar this is the original 36 mm height; a 25 mm bar gets a 50 mm collet, so it is held over a longer length and runs truer.
- **size_label:** the bar size (e.g. `6mm` or `3/16"`) is engraved into the flange's bottom face, the face you see with the collet in the chuck.

The preview shows an error instead of a model if a setting won't work, for example a bar too big for the walls.

## Printing

- Print flange-down. No supports needed.
- 100% infill (the original's advice). About 15 g of PLA per collet.

## License

CC BY-NC 4.0. Based on the design by 3DTux. Credit both if you remix it, and no commercial use.

## Customize it in your browser

[![Open in OpenSCAD Customizer](https://img.shields.io/badge/Open%20in-OpenSCAD%20Customizer-f9d72c)](https://openscad.app/#/gh/NickLD/square-bar-collet)
