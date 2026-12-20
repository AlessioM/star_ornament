#!/usr/bin/env python3
"""Lock test for the stacked ball ornament (ball/ball_stack.scad).

Slides each ring against its outer neighbour from where it is printed to where it locks and
reports the intersection volume (mm^3) along the way. Run from the project folder:

  python3 tools/stack_sweep.py -D rings_per_side=2 -D ball_radius=30
  python3 tools/stack_sweep.py -D 'lock="click"'

Offsets are fractions of the travel from the print position (0) to the locked position (D):

  0 .. 1         the path: must be 0 (with lock="click": > 0 only in the last few mm, where
                 the lip snaps over the bumps, and 0 again at D)
  D              deployed: about 0 (surface contact)
  past           0.05 mm past deployed: > 0 (hard stop, the ring cannot come out)
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAIN = os.path.join(HERE, "ball", "ball_stack.scad")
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
    tmp = tempfile.mkdtemp(prefix="stack_sweep_")
    src = open(MAIN).read()
    open(os.path.join(tmp, "lib.scad"), "w").write(src[:src.index("// --- top level ---")])
    head = "include <lib.scad>;\n" + "".join(f"{o};\n" for o in overrides)

    def run(name, body):
        scad, out = os.path.join(tmp, name + ".scad"), os.path.join(tmp, name + ".stl")
        open(scad, "w").write(head + body)
        r = subprocess.run([OPENSCAD, "--backend=manifold", "--export-format", "asciistl", "-o", out, scad],
                           capture_output=True, text=True)
        if "ERROR" in r.stderr or "WARNING" in r.stderr:
            print(r.stderr); sys.exit(1)
        return out, r.stderr

    probe = ('echo(str("S=",s));'
             'for(j=[0:s]) for(sd=[1,-1]) echo(str("P",j,"_",sd,"=",j==0||sd<0?0:H(j,-1)+g,";",'
             'j==0?-E0:sd>0?ZB(j):-ZE(j,sd)));cube(1);')
    _, err = run("probe", probe)
    s = int(re.search(r'"S=(\d+)"', err).group(1))
    pos = {(int(a), int(b)): (float(c), float(d))
           for a, b, c, d in re.findall(r'"P(\d+)_(-?1)=([-\d.e]+);([-\d.e]+)"', err)}
    print(f"rings per side = {s}, overrides = {overrides or 'none'}")

    pairs = [((0 if j == 1 else j - 1), j, sd) for sd in (1, -1) for j in range(1, s + 1)]
    fr = ["0", "0.25", "0.5", "0.75", "D-2", "D-1", "D-0.5", "D-0.2", "D", "past"]
    jobs = []
    for a, b, sd in pairs:
        oa = pos[(a, sd if a else 1)]
        ob = pos[(b, sd)]
        r0 = ob[0] - oa[0]           # inner relative to outer in the print
        r1 = ob[1] - oa[1]           # ... and deployed
        D = r1 - r0
        sg = 1 if D >= 0 else -1
        for label in fr:
            if label == "D": t = r1
            elif label == "past": t = r1 + sg * 0.05
            elif label.startswith("D-"):
                d = float(label[2:])
                if d >= abs(D): continue
                t = r1 - sg * d
            else: t = r0 + D * float(label)
            jobs.append((a, b, sd, label, t, D))

    def job(jb):
        a, b, sd, label, t, _ = jb
        name = f"p{a}_{b}_{'t' if sd > 0 else 'b'}_{label.replace('.', '_').replace('-', 'm')}"
        out, _ = run(name, f"intersection() {{ ring({a},{sd}); translate([0,0,{t}]) ring({b},{sd}); }}")
        try:
            return volume(out)
        except Exception:
            return 0.0

    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        vols = list(ex.map(job, jobs))
    res, trav = {}, {}
    for (a, b, sd, label, t, D), v in zip(jobs, vols):
        res.setdefault((a, b, sd), []).append(f"{label}:{abs(v):.2f}")
        trav[(a, b, sd)] = D
    for k in pairs:
        a, b, sd = k
        side = "top" if sd > 0 else "bottom"
        print(f"{side} {'equator' if a == 0 else a}/{b} (travel {trav[k]:.2f}) " + " ".join(res[k]))


if __name__ == "__main__":
    main()
