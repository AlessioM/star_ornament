#!/usr/bin/env python3
"""Lock test for the alternating ball ornament (ball/ball_ornament.scad).

Slides pairs of rings against each other along their deploying path and reports the
intersection volume (mm^3). Run from the project folder:

  python3 tools/ball_sweep.py -D ring_count=3 -D ball_radius=25
  python3 tools/ball_sweep.py                   # settings as in the file
  BALL_SCAD=ball/ball_shelf.scad python3 tools/ball_sweep.py   # the v3 shelf lock

Pairs tested: every ring with the next ring in (m, m+1) and the one after that (m, m+2),
which covers every pair a tab can reach. Offsets are of the inner ring relative to the outer
one, from collapsed (0) to deployed (D), as fractions of D, plus a little past each end:

  before  0.6 mm the wrong way past collapsed
  0 .. 1  the deploying path: must be 0 for every pair
  D       deployed: about 0 for locked pairs (surface contact)
  past    0.05 mm past deployed: > 0 for locked pairs (hard stop)

What healthy looks like:
  locked pairs (lip and tab: m=0/1, and m/m+2)  0 along the path, ~0 at D, > 0 past D
  wrong-way stops (tabs in notches)            > 0 at "before" for m/m+1 pairs with m > 0
  everything else                               0 everywhere
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAIN = os.environ.get("BALL_SCAD", os.path.join(HERE, "ball", "ball_ornament.scad"))
OPENSCAD = os.environ.get("OPENSCAD", "/opt/homebrew/bin/openscad")


def volume(path):
    text = open(path).read()
    vs = [tuple(float(x) for x in m) for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]
    v = 0.0
    for i in range(0, len(vs), 3):
        a, b, c = vs[i:i + 3]
        v += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
              + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return v


def main():
    overrides, args = [], sys.argv[1:]
    while args:
        if args[0] == "-D" and len(args) > 1:
            overrides.append(args[1]); args = args[2:]
        else:
            print(__doc__); sys.exit(1)
    tmp = tempfile.mkdtemp(prefix="ball_sweep_")
    src = open(MAIN).read()
    open(os.path.join(tmp, "lib.scad"), "w").write(src[:src.index("// --- top level ---")])
    head = "include <lib.scad>;\n" + "".join(f"{o};\n" for o in overrides)

    def run(name, body):
        scad, out = os.path.join(tmp, name + ".scad"), os.path.join(tmp, name + ".stl")
        open(scad, "w").write(head + body)
        r = subprocess.run([OPENSCAD, "--backend=manifold", "-o", out, scad], capture_output=True, text=True)
        if "ERROR" in r.stderr or "WARNING" in r.stderr:
            print(r.stderr); sys.exit(1)
        return out, r.stderr

    _, err = run("probe", 'echo(str("N=",n));for(m=[0:n-1]) echo(str("Z",m,"=",ZLO(m)));cube(1);')
    nring = int(re.search(r'"N=(\d+)"', err).group(1))
    zlo = {int(a): float(b) for a, b in re.findall(r'"Z(\d+)=([-\d.e]+)"', err)}
    print(f"rings = {nring}, overrides = {overrides or 'none'}")

    pairs = [(m, m + d) for d in (1, 2) for m in range(nring) if m + d < nring]
    fr = [("before", None), ("0", 0), ("0.25", .25), ("0.5", .5), ("0.75", .75), ("D-0.3", None),
          ("D-0.1", None), ("D", 1), ("past", None)]
    jobs = []
    for a, b in pairs:
        D = zlo[b] - zlo[a]
        sgn = 1 if D >= 0 else -1
        for label, f in fr:
            if label == "before": t = -sgn * 0.6
            elif label == "D-0.3": t = D - sgn * 0.3
            elif label == "D-0.1": t = D - sgn * 0.1
            elif label == "past": t = D + sgn * 0.05
            else: t = D * f
            jobs.append((a, b, label, t))

    def job(j):
        a, b, label, t = j
        out, _ = run(f"p{a}_{b}_{label.replace('.', '_').replace('-', 'm')}",
                     f"intersection() {{ ring({a}); translate([0,0,{t}]) ring({b}); }}")
        try:
            return volume(out)
        except Exception:
            return 0.0  # empty result: OpenSCAD writes no triangles

    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        vols = list(ex.map(job, jobs))
    res = {}
    for (a, b, label, t), v in zip(jobs, vols):
        res.setdefault((a, b), []).append(f"{label}:{abs(v):.2f}")
    for (a, b) in pairs:
        kind = ("locked" if (a, b) == (0, 1) or (b == a + 2) else
                "stop" if (a > 0) else "-")
        print(f"ring{nring - a}/ring{nring - b} (m{a}/m{b}, {kind}, D={zlo[b] - zlo[a]:.2f}) " + " ".join(res[(a, b)]))


if __name__ == "__main__":
    main()
