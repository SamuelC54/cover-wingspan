# Cover for the Wingspan spinning token storage

A 3D-printable lid for the [Spinning Token Storage for Wingspan](https://makerworld.com/en/models/1409358-spinning-token-storage-for-wingspan) on MakerWorld. It slides over the spinner and its base so the tokens stay in their pockets when the game goes back in the box.

**[Open the 3D viewer](https://samuelc54.github.io/cover-wingspan/)** to turn the assembly around and pull it apart in your browser.

![The cover over the spinner, shown see-through](previews/viewer_assembled.png)

![The base, spinner and cover pulled apart](previews/viewer_exploded.png)

## What you print

| File | What it is | Supports |
| --- | --- | --- |
| [models/generated/test_ring.stl](models/generated/test_ring.stl) | A 6 mm slice of the cover's side wall, to check the fit first | No |
| [models/generated/cover.stl](models/generated/cover.stl) | The cover | No |
| [models/generated/handle.stl](models/generated/handle.stl) | The handle, glued into the hole on top | No |

The cover is 184.8 mm across and 67.2 mm tall, so it needs a bed at least 185 mm wide.

![Cover and handle laid out for printing](previews/print_layout.png)

## Printing

1. **Print the test ring first.** Slide it down over the spinner and the base. It should drop the whole way under its own weight. If it drags, raise `clearance` in the design and export again.
2. **Print the cover** as exported, flat top on the bed and open side up, with supports off. Inside it follows the sloped top of the spinner so the pockets stay closed; outside it has a 45° bevel, which is what lets it print without supports.
3. **Print the handle** as exported, grip face down with the peg pointing up.
4. **Glue the handle's peg** into the hole in the centre of the cover.
5. **Optional:** loop an elastic band over the handle and under the base to hold everything shut. The groove across the top of the handle keeps the band from slipping off.

The fit is deliberately loose (0.4 mm of space per side) so the cover lifts off easily. It will not hold the spinner by friction: lifting by the handle takes off the cover only.

### Slicer notes

- **Supports:** off for all three pieces.
- **Infill:** the cover is thick behind the bevel (up to about 13 mm), and that part is filled by your slicer's infill. 10–15% is plenty; more only adds filament and time.
- **Layer height:** the bevel is a visible face, so 0.16 mm or finer gives it a smoother finish than 0.2 mm.
- **Brim:** not needed; the flat top gives the cover a 147 mm wide first layer.

## Changing the design

The cover is written in [OpenSCAD](https://openscad.org/). Open [cad/wingspan_spinner_cover.scad](cad/wingspan_spinner_cover.scad) and adjust the settings at the top. The ones you are most likely to want:

| Setting | Default | What it does |
| --- | --- | --- |
| `clearance` | 0.4 | Space between the spinner and the cover wall, per side. 0.2 is snug, 0.1 is a press fit. |
| `base_gap` | 2 | Space between the base piece and the spinner above it. Measure yours once assembled. |
| `cover_base` | true | Turn off to cover the spinner only, not the base under it. |
| `style` | bevel | `bevel` hugs the spinner inside with a 45° bevel outside, and prints without supports. `cone` has a thin wall that follows the slope inside and out: lighter, but it needs supports. `flat` is a plain cup that prints without supports but leaves the pockets open to each other. |
| `wall` | 2 | Wall thickness. |
| `shoulder_fillet`, `top_fillet` | 8, 1.5 | Rounding of the cover's shoulder and of the edge of its flat top. Keep `top_fillet` small: that edge sits on the bed when printing. |
| `handle_h`, `handle_grip_r` | 14, 11 | Size of the handle. |
| `elastic_groove`, `groove_w`, `groove_d` | true, 4, 1.5 | The groove for an elastic band across the top of the handle, and its width and depth. |

On Windows, `powershell -File scripts\export.ps1` re-exports the three STL files and the preview images. It expects OpenSCAD in `C:\Program Files\OpenSCAD`. On other systems, set `part` to `cover`, `handle` or `test_ring` in OpenSCAD and export each one.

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
models/generated/   the cover, handle and test ring, ready to slice
previews/           images used on this page
scripts/            the export script
viewer/             the 3D viewer
```

## Credits

The spinner itself is not my design. The two files in `models/original/` come from [Spinning Token Storage for Wingspan](https://makerworld.com/en/models/1409358-spinning-token-storage-for-wingspan) on MakerWorld and belong to their designer; see that page for the full model, its other parts and its licence. They are included here only so the cover can be checked against them.

Wingspan is a board game by Elizabeth Hargrave, published by Stonemaier Games. This project is not affiliated with either.
