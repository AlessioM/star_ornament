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

## 🚧 Under development: telescoping star ball

> **⚠️ Under development.** The first 11-ring print (v1) fell apart. v2 has a deeper lock
> and thicker walls. Its 3-ring test print works (photo below). The bigger v2 balls haven't
> been printed yet. For a proven print, use the tree further down.

A second design in [`ball/`](ball): a star-shaped **ball** that also prints flat. Hang it by
the star and it opens up. The rings are numbered from the inside out. The odd rings rise and
the even rings drop, so the widest ring ends up at the equator (with 5 rings, top to bottom:
1 3 5 4 2).

<p>
  <img src="ball/images/ball_deployed_rings.png" width="32%" alt="Ball deployed, one colour per ring">
  <img src="ball/images/ball_collapsed.png" width="32%" alt="Ball collapsed for printing">
  <img src="ball/images/ball_section.png" width="32%" alt="Cut-away of the ball's locks">
</p>

| Model | Rings | Size | Print height | STL | 3MF |
|---|---|---|---|---|---|
| `ball_test_3ring_v2` (lock test, ✅ test print works) | 3 | 50 mm across | 32 mm | [STL](ball/models/ball_test_3ring_v2.stl) | [3MF](ball/models/ball_test_3ring_v2.3mf) |
| `ball_5_v2` (next step, not printed yet) | 5 | 72 mm across, 62 mm tall | 24 mm | [STL](ball/models/ball_5_v2.stl) | [3MF](ball/models/ball_5_v2.3mf) |
| `ball_9_v2` (full ball, not printed yet) | 9 | 112 mm across, 101 mm tall | 26 mm | [STL](ball/models/ball_9_v2.stl) | [3MF](ball/models/ball_9_v2.3mf) |

**Test print:** the 3-ring v2 lock test, collapsed as printed (left) and opened by the star (right).

![3-ring v2 ball test print, collapsed and deployed](ball/images/ball_test_3ring_v2_print.jpg)

**How it locks:** rings that touch when deployed (k and k+2) aren't next to each other in the
print. Ring k+1 sits between them. The outer ring of each pair has tabs that reach inward
across ring k+1, through notches in it, and catch a lip on the inner ring. Ring k+1 moves the
other way while the ball opens, so its notches slide off the tabs. The same tabs stop every
ring from sliding out the wrong side. All catching surfaces are at 45°, so it needs no
supports. The only overhangs are the notch roofs, which are short bridges of about 5 mm.

**Notes:**
- There are no snap bumps. The ball holds its shape while it hangs: the rising rings hang
  from the top cap and the dropping rings hang from the equator ring. Set down, it collapses.
- The bottom has an opening about 30 mm across (9-ring ball). The top cap slides out through the lowest
  ring, so the hole is the size of the cap.
- v2 lock: lips 2 mm deep (1.6 mm of catch past the 0.4 mm clearance, twice v1's), 2 mm
  walls, tabs 6 mm wide and 1.8 mm thick at the tip. With this lock, 11 rings need a ball
  at least about 124 mm across. Near the poles the rings get short, and each tab has to be
  as tall as it reaches, to keep 45° surfaces. With fewer rings it can be smaller.
- The top cap is hollow, open at the bottom, with a 45° roof.
- **Status: under development.** v1 (11 rings, 1.6 mm walls, 0.8 mm catch) fell apart
  when printed. The v2 3-ring test print works. The 5- and 9-ring v2 balls pass the geometry
  checks (piece count, overlaps, and a lock sweep with `tools/ball_sweep.py`) but haven't
  been printed yet.

Customize it in `ball/ball_ornament.scad` (ring count, ball size, star shape, walls, lock).
If a combination doesn't fit, the model stops with a message naming the ring that is too
short.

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
| `ball/ball_ornament.scad` | The star ball design (work in progress). All settings are at the top. |
| `ball/models/`, `ball/images/` | Ready-to-print ball files and its renders. |
| `tools/ball_sweep.py` | Lock test for the ball: slides every pair of rings that could touch along its path and reports any overlap. |
| `sketches/` | Early concept sketches for the ball. |

## License

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
You may share and adapt this design, including commercially, as long as you give
appropriate credit (**"Telescoping star tree ornament" by AlessioM**, with a link to
this repository), link to the license and say whether you made changes. See [LICENSE](LICENSE).
