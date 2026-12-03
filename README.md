# Cover for the Wingspan spinning token storage

A 3D-printable lid for the [Spinning Token Storage for Wingspan](https://makerworld.com/en/models/1409358-spinning-token-storage-for-wingspan) on MakerWorld. It slides over the top half of the spinner so the tokens stay in their pockets when the game goes back in the box.

**[Open the 3D viewer](https://samuelc54.github.io/cover-wingspan/)** to turn the assembly around and pull it apart in your browser.

![The cover on the spinner](previews/viewer_assembled.png)

![The base, spinner and cover pulled apart](previews/viewer_exploded.png)

## What you print

| File | What it is | Supports |
| --- | --- | --- |
| [models/generated/test_ring.stl](models/generated/test_ring.stl) | A 6 mm slice of the cover's side wall, to check the fit first | No |
| [models/generated/cover.stl](models/generated/cover.stl) | The cover | No |

The cover is 187 mm across and 44.2 mm tall, so it needs a bed at least 188 mm wide.

![The cover as it is printed, flat top on the bed](previews/print_layout.png)

## Printing

1. **Print the test ring first.** Slide it down over the spinner. It should drop under its own weight. If it drags, raise `clearance` in the design and export again.
2. **Print the cover** as exported, flat top on the bed and open side up, with supports off. Inside it follows the sloped top of the spinner so the pockets stay closed; outside it has a 45° bevel with rounded edges, a rounded finger scoop on each side and a lip around the lower edge. It is shaped so that everything prints without supports.

To take the cover off, put your fingertips into the two oval scoops on opposite sides of the shoulder and lift; the upper half of each scoop curves back under the surface, which gives your fingers something to pull against. Nothing sticks up above the flat top, so the game box still closes over it.

The fit is deliberately loose (0.5 mm of space per side) so the cover lifts off easily. It will not hold the spinner by friction: lifting it takes off the cover only.

### Slicer notes

- **Supports:** off for both pieces.
- **Infill:** the cover is thick behind the bevel, and that part is filled by your slicer's infill. 10–15% is plenty; more only adds filament and time.
- **Layer height:** the bevel is a visible face, so 0.16 mm or finer gives it a smoother finish than 0.2 mm.
- **Brim:** not needed; the flat top gives the cover a first layer about 141 mm wide.
- **Top edge:** the rounded edge of the top starts on the bed, so its first 2–3 mm overhang at a shallow angle. Print the outer wall slowly there, and expect that band to be a little less clean than the rest.
- **Bridging:** the flat floor of each finger scoop is printed as a short bridge, about 16 mm across. Default bridge settings are fine; a slightly rough floor is hidden inside the scoop.

## Changing the design

The cover is written in [OpenSCAD](https://openscad.org/). Open [cad/wingspan_spinner_cover.scad](cad/wingspan_spinner_cover.scad) and adjust the settings at the top. The ones you are most likely to want:

| Setting | Default | What it does |
| --- | --- | --- |
| `clearance` | 0.5 | Space between the spinner and the cover wall, per side. 0.4 slides but drags, 0.2 is snug, 0.1 is a press fit. |
| `base_gap` | 2 | Space between the base piece and the spinner above it. Measure yours once assembled. |
| `skirt` | 22 | How far the side wall reaches down the spinner. 22 stops about halfway down the stack; 35 reaches the bottom of the spinner. |
| `cover_base` | false | Turn on, with `skirt` at 35, to extend the wall over the base piece too, flush with the table. |
| `style` | bevel | `bevel` hugs the spinner inside and has a 45° slope with rounded corners outside. `flow` is the same, but the flat top runs into the side wall in one curve. Both print without supports. `cone` has a thin wall that follows the slope inside and out: lighter, but it needs supports. `flat` is a plain cup that prints without supports but leaves the pockets open to each other. |
| `wall` | 2 | Wall thickness. |
| `flow_w` | 12 | `flow` style: how far in from the side wall the curve starts. Wider looks rounder, but the part next to the flat top prints rougher. |
| `shoulder_fillet`, `top_fillet` | 8, 8 | `bevel` style: rounding of the shoulder and of the edge of the flat top. The top edge sits on the bed when printing, so if its curve prints rough, lower `top_fillet` (1.5 is safe). |
| `grip` | notches | How the cover is lifted: `notches` (two finger notches in the shoulder), `none` (plain), `pull` (a dip with a bar in the centre of the top), `ribbon` (two slots for a ribbon loop) or `rim` (an overhanging rim with a groove under it). Only `notches` has been checked closely. |
| `notch_w`, `notch_h` | 26, 20 | Size of each finger scoop, an oval dish: its width around the cover and its height up the slope. |
| `notch_drop` | 10 | How far the centre of each scoop sits below the flat top. |
| `lip_t`, `lip_h` | 1, 4 | The rounded lip around the lower edge: how far it stands out and how tall it is. It adds twice `lip_t` to the diameter; 0 removes it. |

On Windows, `powershell -File scripts\export.ps1` re-exports the STL files and the preview images. It expects OpenSCAD in `C:\Program Files\OpenSCAD`. On other systems, set `part` to `cover` or `test_ring` in OpenSCAD and export each one.

## Running the viewer locally

```
cd viewer
npm install
npm run dev
```

It is a small [three.js](https://threejs.org/) page built with Vite and TypeScript. It reads the STL files straight from `models/`, so a fresh export shows up after a refresh. In the published build each model gets a fingerprint in its file name, so browsers never show an outdated cached copy.

## What is in this repository

```
cad/                the OpenSCAD design
models/original/    the spinner housing and base from the MakerWorld model
models/generated/   the cover and test ring, ready to slice
previews/           images used on this page
scripts/            the export script
viewer/             the 3D viewer
```

## Credits

The spinner itself is not my design. The two files in `models/original/` come from [Spinning Token Storage for Wingspan](https://makerworld.com/en/models/1409358-spinning-token-storage-for-wingspan) on MakerWorld and belong to their designer; see that page for the full model, its other parts and its licence. They are included here only so the cover can be checked against them.

Wingspan is a board game by Elizabeth Hargrave, published by Stonemaier Games. This project is not affiliated with either.
