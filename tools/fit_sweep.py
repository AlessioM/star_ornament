#!/usr/bin/env python3
"""Fit sweep for the telescoping star ornament: the main regression test for the lock.

Moves neighbouring pieces against each other along their sliding path and reports the
intersection volume (mm^3) at each offset. Run from the project folder:

  python3 tools/fit_sweep.py                    # settings as in star_ornament.scad
  python3 tools/fit_sweep.py -D twist=-120 -D ring_count=7

-D NAME=VALUE overrides a setting (written after the include, which OpenSCAD honours).
Pairs tested: ring0/ring1, a middle pair, and the top ring with the centre piece.

What a healthy result looks like (ds = deployed_step, printed first):
  -0.8           > 0   down-stop: a piece cannot sink 0.8 mm below collapsed
  -0.5 .. ds-1.5   0   free travel
  ~ds-1 .. ds-0.15 > 0 small values (about 0.2-2): the snap bumps squeezing past the top lip
  ds-0.1, ds-0.05  0   seated: bumps have snapped through, about 0.1 mm of play
  ds             ~ 0   the V-lip rests on the top lip (surface contact, so 0 or a tiny value)
  ds+0.05        > 0   hard stop
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.dirname(HERE)
MAIN = os.path.join(PROJECT, "star_ornament.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")


def stl_volume(path):
    if not os.path.exists(path):
        return 0.0
    text = open(path).read()
    vs = [tuple(float(x) for x in m) for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]
    vol = 0.0
    for i in range(0, len(vs), 3):
        a, b, c = vs[i:i + 3]
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return vol


def main():
    overrides = []
    args = sys.argv[1:]
    while args:
        if args[0] == "-D" and len(args) > 1:
            overrides.append(args[1])
            args = args[2:]
        else:
            print(__doc__)
            sys.exit(1)

    tmp = tempfile.mkdtemp(prefix="fit_sweep_")
    # Library copy: the main file without its top-level geometry
    src = open(MAIN).read()
    lib = src[:src.index("\nif(cut_away)")]
    open(os.path.join(tmp, "lib.scad"), "w").write(lib)
    head = "include <lib.scad>;\n" + "".join(f"{o};\n" for o in overrides)

    def run(body, out):
        scad = os.path.join(tmp, "x.scad")
        open(scad, "w").write(head + body)
        if os.path.exists(out):
            os.remove(out)
        r = subprocess.run([OPENSCAD, "--backend=manifold", "-o", out, scad], capture_output=True, text=True)
        return r.stderr

    err = run("echo(DS=deployed_step, RC=ring_count, TAU=tau); cube(1);", os.path.join(tmp, "p.stl"))
    m = re.search(r"DS = ([-\d.e]+), RC = (\d+)", err)
    if not m:
        print(err)
        sys.exit(1)
    ds, rc = float(m.group(1)), int(m.group(2))
    print(f"deployed_step = {ds}, ring_count = {rc}, overrides = {overrides or 'none'}")

    mid = max(0, rc // 2 - 1)
    pairs = [("ring0/ring1", "tier(0);", "tier(1);"),
             (f"ring{mid}/ring{mid+1}", f"tier({mid});", f"tier({mid+1});"),
             (f"ring{rc-1}/center", f"tier({rc-1});", "center_piece();")]
    if rc < 3:
        pairs = [pairs[0], pairs[2]] if rc == 2 else [pairs[2]]
    deltas = [-0.8, -0.5, 0, 3, 6, round(ds - 2.9, 2), round(ds - 1.4, 2), round(ds - 1.0, 2), round(ds - 0.6, 2),
              round(ds - 0.3, 2), round(ds - 0.15, 2), round(ds - 0.1, 2), round(ds - 0.05, 2), ds, round(ds + 0.05, 2)]
    out = os.path.join(tmp, "x.stl")
    for name, a, b in pairs:
        row = []
        for d in deltas:
            # Sliding along the screw path: up by d and turned by tau*d (tau = 0 without twist)
            run(f"intersection(){{ {a} translate([0,0,{d}]) rotate([0,0,tau*{d}]) {b} }}", out)
            row.append(f"{d}:{stl_volume(out):.2f}")
        print(name, " ".join(row), flush=True)


if __name__ == "__main__":
    main()
