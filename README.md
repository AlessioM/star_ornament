# Telescoping star tree ornament

A Christmas tree ornament that **prints in place, collapsed flat**. Pull the star on top
and it extends into a tree. Nested star-shaped rings slide out of each other, catch on
45° lips and click into place on small snap bumps. You don't need supports or assembly.

The whole design is one parametric [OpenSCAD](https://openscad.org) file. You can change
the size, number of rings, star shape, twist, wavy crests, bauble cut-outs and more in the
Customizer.

**On Printables:** [Parametric Holiday Decoration](https://www.printables.com/model/1965330-parametric-holiday-decoration)
(download, post a make, leave a comment).

![All variants, extended and collapsed](images/lineup.png)

<p>
  <img src="images/deployed.png" width="32%" alt="Extended tree">
  <img src="images/collapsed.png" width="32%" alt="Collapsed for printing">
  <img src="images/section.png" width="32%" alt="Cut-away view showing the sliding lock">
</p>

**Printed:** `8ring_twisted` extended on a stand (left) and collapsed straight off the
printer (right).

![8ring_twisted print, extended and collapsed](images/photos/tree_8ring_twisted_print.jpg)

## 🚧 Under development: telescoping ball

> **⚠️ Under development.** v1 (11 rings) and v2 (9 rings) both printed fine but fell apart
> when opened. v3 is a redesign with three different locks. None of the v3 files has been
> printed yet. For a proven print, use the tree further down.

A second design in [`ball/`](ball): a **ball** that prints flat and opens into a sphere
when you hang it up.

![v3 designs: deployed (top) and as printed (bottom). Left to right: stack + lip, stack + click, shelf](ball/images/v3/v3_overview.png)

**Why v2 fell apart:** only rings that sit next to each other in the print held together
(the 3-ring test and the two largest rings of the 9-ring ball). All other pairs had a ring
between them in the print, so their tabs had to reach across it and only caught the inner
ring at a 1.8 mm tip. Their 45° catch faces then pushed the inner ring inward until it
slipped through.

### v3: three locks

| Design | File | How it locks |
|---|---|---|
| **Stack + lip** (recommended) | `ball/ball_stack.scad`, `lock="lip"` | The top half is printed standing on the bottom half, separated by one 0.2 mm layer. Every ring locks to its direct neighbour with lips that run all the way round. |
| **Stack + click** | `ball/ball_stack.scad`, `lock="click"` | Same, plus 3 small bumps per joint that each lip snaps past at the end of its travel, so the ball stays open when set down. Tune with `click_depth`. |
| **Shelf** | `ball/ball_shelf.scad` | The v2 layout (top to bottom 1 3 5 4 2, everything in one layer), with 4 mm guide tabs and 30° catch faces. No separation step, but the locks still reach across a ring. |

| Model | Rings | Size | STL | 3MF |
|---|---|---|---|---|
| `ball_stack_lip_test5` (print this first) | 5 | 60 mm | [STL](ball/models/ball_stack_lip_test5.stl) | [3MF](ball/models/ball_stack_lip_test5.3mf) |
| `ball_stack_click_test5` | 5 | 60 mm | [STL](ball/models/ball_stack_click_test5.stl) | [3MF](ball/models/ball_stack_click_test5.3mf) |
| `ball_shelf_test5` | 5 | 72 mm | [STL](ball/models/ball_shelf_test5.stl) | [3MF](ball/models/ball_shelf_test5.3mf) |
| `ball_stack_lip_13` | 13 | 90 mm across, 80 mm tall | [STL](ball/models/ball_stack_lip_13.stl) | [3MF](ball/models/ball_stack_lip_13.3mf) |
| `ball_stack_click_13` | 13 | 90 mm across, 80 mm tall | [STL](ball/models/ball_stack_click_13.stl) | [3MF](ball/models/ball_stack_click_13.3mf) |
| `ball_shelf_9` | 9 | 112 mm across | [STL](ball/models/ball_shelf_9.stl) | [3MF](ball/models/ball_shelf_9.3mf) |

**Printing the stacked versions:**
- Print at 0.2 mm layers: the release gap between the halves is exactly one layer.
- After printing, pull the top half off the bottom half once (twist a little if it's stuck).
  Then hang it by the eye and it opens.
- The bottom is flat (about 33 mm across on the 13-ring ball) for bed adhesion.

![Cross-section of the stacked design, deployed and as printed](ball/images/v3/stack_profile_deployed.png)

### Earlier versions (v1, v2)

The star-shaped v2 is still in `ball/ball_ornament.scad`. It works as a 3-ring test, but the
9-ring ball fell apart.

<p>
  <img src="ball/images/ball_deployed_rings.png" width="32%" alt="v2 ball deployed, one colour per ring">
  <img src="ball/images/ball_collapsed.png" width="32%" alt="v2 ball collapsed for printing">
  <img src="ball/images/ball_section.png" width="32%" alt="Cut-away of the v2 locks">
</p>

| Model | Rings | Size | Print height | STL | 3MF |
|---|---|---|---|---|---|
| `ball_test_3ring_v2` (✅ test print works) | 3 | 50 mm across | 32 mm | [STL](ball/models/ball_test_3ring_v2.stl) | [3MF](ball/models/ball_test_3ring_v2.3mf) |
| `ball_5_v2` (not printed) | 5 | 72 mm across, 62 mm tall | 24 mm | [STL](ball/models/ball_5_v2.stl) | [3MF](ball/models/ball_5_v2.3mf) |
| `ball_9_v2` (❌ printed, fell apart) | 9 | 112 mm across, 101 mm tall | 26 mm | [STL](ball/models/ball_9_v2.stl) | [3MF](ball/models/ball_9_v2.3mf) |

**Test print:** the 3-ring v2 lock test, collapsed as printed (left) and opened by the star (right).

![3-ring v2 ball test print, collapsed and deployed](ball/images/ball_test_3ring_v2_print.jpg)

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
| `ball/ball_stack.scad`, `ball/ball_shelf.scad` | The v3 ball designs (work in progress). All settings are at the top. |
| `ball/ball_ornament.scad` | The v2 star ball. |
| `ball/models/`, `ball/images/` | Ready-to-print ball files and its renders. |
| `tools/ball_sweep.py` | Lock test for the v2 ball and `ball_shelf.scad` (`BALL_SCAD=ball/ball_shelf.scad`): slides every pair of rings that could touch along its path and reports any overlap. |
| `tools/stack_sweep.py` | Lock test for `ball_stack.scad`: slides each pair of neighbouring rings from print to deployed position and checks the stop. |
| `sketches/` | Early concept sketches for the ball. |

## License

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
You may share and adapt this design, including commercially, as long as you give
appropriate credit (**"Telescoping star tree ornament" by AlessioM**, with a link to
this repository), link to the license and say whether you made changes. See [LICENSE](LICENSE).
