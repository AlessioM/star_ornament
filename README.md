# Telescoping star tree ornament

A Christmas tree ornament that **prints in place, collapsed flat**. Pull the star on top
and it extends into a tree. Nested star-shaped rings slide out of each other, catch on
45° lips and click into place on small snap bumps. You don't need supports or assembly.

The whole design is one parametric [OpenSCAD](https://openscad.org) file. You can change
the size, number of rings, star shape, twist, wavy crests, bauble cut-outs and more in the
Customizer.

![All variants, extended and collapsed](images/lineup.png)

<p>
  <img src="images/deployed.png" width="32%" alt="Extended tree">
  <img src="images/collapsed.png" width="32%" alt="Collapsed for printing">
  <img src="images/section.png" width="32%" alt="Cut-away view showing the sliding lock">
</p>

## Download

Ready-to-print files of the **collapsed** (print) state, in [`models/`](models):

| Model | Star | Rings | Twist | Print size (mm) | Extended height | STL | 3MF |
|---|---|---|---|---|---|---|---|
| `8ring_twisted` (main design, ✅ print-tested) | 10-point | 8 | 90° | 114 × 119 × 38 | ≈ 120 mm | [STL](models/8ring_twisted.stl) | [3MF](models/8ring_twisted.3mf) |
| `mini_ruby` | 5-point | 4 | 0° | 75 × 71 × 30 | ≈ 60 mm | [STL](models/mini_ruby.stl) | [3MF](models/mini_ruby.3mf) |
| `snow_six` | 6-point | 6 | −30° | 83 × 95 × 37 | ≈ 93 mm | [STL](models/snow_six.stl) | [3MF](models/snow_six.3mf) |
| `gold_spiral` | 8-point | 7 | 60° | 111 × 111 × 38 | ≈ 110 mm | [STL](models/gold_spiral.stl) | [3MF](models/gold_spiral.3mf) |
| `ice_tower` | 7-point, tall tiers | 5 | −45° | 97 × 94 × 48 | ≈ 125 mm | [STL](models/ice_tower.stl) | [3MF](models/ice_tower.3mf) |
| `grand_forest` | 12-point | 9 | 0° | 143 × 143 × 39 | ≈ 137 mm | [STL](models/grand_forest.stl) | [3MF](models/grand_forest.3mf) |

On a file's GitHub page, use the **Download raw file** button.

## Printing

- Print it exactly as exported, flat on the bed, with **no supports**. Every lock surface is
  at 45° so it prints without support.
- Each model is several separate pieces nested inside each other (rings + centre piece),
  with 0.4 mm gaps between them. Don't let your slicer merge them, and avoid elephant's foot
  on the first layer, or the rings will stick together.
- To deploy it, hold the outer ring and pull the star up. Each ring slides out, then clicks
  over its snap bumps and stays extended.
- **Print-tested:** `8ring_twisted` (the main design, with a 90° twist) printed successfully
  with the default settings: 0.4 mm `clearance` and 0.25 mm `detent_interference`.
- The other five configs use the same lock settings but haven't been printed yet. If the
  rings stick on your printer, raise `clearance`. If they won't stay extended, raise
  `detent_interference`.

## Customizing

1. Open `star_ornament.scad` in OpenSCAD (a recent snapshot with the **Manifold** backend
   is strongly recommended).
2. Open the Customizer (Window → Customizer). The saved configs above are in the
   parameter-set dropdown, loaded from `star_ornament.json`.
3. Set `view` to `deployed` to preview the extended tree, or `cut_away` to see the lock
   profile. Set `view` back to `collapsed` before exporting for printing.

Command line:

```bash
openscad --backend=manifold -p star_ornament.json -P gold_spiral -o gold_spiral.stl star_ornament.scad
```

Override any setting with `-D`, for example `-D ring_count=6 -D 'tree_color="#ff0000"'`.

If a combination doesn't fit, the model stops with a clear message, such as
*"Star too small for this many rings"*. Lower `ring_count`, `wall_lean` or `step_taper`, or
use a shallower star (higher `valley_ratio`).

## Repository layout

| Path | What it is |
|---|---|
| `star_ornament.scad` | The design. All settings are at the top. |
| `star_ornament.json` | Customizer parameter sets (the configs above). |
| `models/` | Ready-to-print STL and 3MF files. |
| `images/` | Renders used in this README. |
| `snapshots/` | An earlier, simpler version of the design. |
| `tools/fit_sweep.py` | Regression test: slides neighbouring pieces against each other and checks the lock (free travel, snap, hard stops). |
| `tools/stl_check.py` | Volume, bounding box and separate-body count of an ASCII STL. |
| `tools/make_variants.py` | Writes the five variant configs into `star_ornament.json`. |
| `tools/lineup.scad` | Scene for the group render (reads deployed and collapsed STLs from `exports/`). |

## License

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
You may share and adapt this design, including commercially, as long as you give
appropriate credit (**"Telescoping star tree ornament" by AlessioM**, with a link to
this repository), link to the license and say whether you made changes. See [LICENSE](LICENSE).
