#!/usr/bin/env python3
"""Add the variant parameter sets to star_ornament.json (base: 8ring_twisted + overrides)."""
import json, os
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P = os.path.join(HERE, "star_ornament.json")

VARIANTS = {
 "mini_ruby": dict(outer_radius=40, ring_count=4, star_points=5, valley_ratio=0.6, tier_height=12,
                   twist=0, wall_lean=4, step_taper=0, wave_amplitude=4, wave_count=2, cutout_shape="round",
                   cutout_max_radius=2.5, center_steps=1, center_point_height=12, eye_radius=5,
                   tree_color="#c0392b", wave_seed=3, cutout_seed=7),
 "snow_six": dict(outer_radius=48, ring_count=6, star_points=6, valley_ratio=0.72, tier_height=14,
                  twist=-30, wall_lean=6, step_taper=1, wave_amplitude=5, cutout_shape="round",
                  tree_color="#eef2f5", wave_seed=21, cutout_seed=12),
 "gold_spiral": dict(outer_radius=56, ring_count=7, star_points=8, valley_ratio=0.78, tier_height=15,
                     twist=60, wall_lean=6, step_taper=1, wave_amplitude=6, wave_count=4,
                     tree_color="#d4a937", wave_seed=42, cutout_seed=9),
 "ice_tower": dict(outer_radius=50, ring_count=5, star_points=7, valley_ratio=0.7, tier_height=20,
                   twist=-45, wall_lean=5, step_taper=1, wave_amplitude=9, wave_count=2, center_point_height=20,
                   tree_color="#8fd3f4", wave_seed=5, cutout_seed=30, cutout_density=0.7),
 "grand_forest": dict(outer_radius=72, ring_count=9, star_points=12, valley_ratio=0.88, tier_height=15.5,
                      twist=0, wall_lean=8, step_taper=2.5, center_steps=3, wave_amplitude=7,
                      tree_color="#1f6b3a", wave_seed=17, cutout_seed=2, eye_radius=7),
}

def s(v):
    return ("true" if v else "false") if isinstance(v, bool) else str(v)

if __name__ == "__main__":
    d = json.load(open(P))
    base = d["parameterSets"]["8ring_twisted"]
    for name, ov in VARIANTS.items():
        ps = dict(base); ps.update({k: s(v) for k, v in ov.items()})
        d["parameterSets"][name] = ps
    json.dump(d, open(P, "w"), indent=4)
    print("added:", ", ".join(VARIANTS))
