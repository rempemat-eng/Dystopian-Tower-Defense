"""Offline Dry Road size proof. Run from the project root with NumPy, SciPy and Godot."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np
from scipy.spatial import ConvexHull, cKDTree


def mesh(folder, name):
    return np.fromfile(folder / (name + ".bin"), dtype="<f4").reshape(-1, 3)


def obstacles(tri, road):
    """Return only pose/triangle pairs close enough to touch a vehicle.
    Bound by the triangle's enclosing disk so spans with remote vertices survive.
    """
    # Ignore surface paint, rumble studs, tread and rubble below the running gear.
    tri = tri[tri[:, :, 1].max(1) > .12]
    xz = tri[:, :, [0, 2]]
    centre = xz.mean(1)
    radius = np.linalg.norm(xz - centre[:, None], axis=2).max(1)
    tree = cKDTree(np.ascontiguousarray(road[:, :2]))
    ids = tree.query_ball_point(centre, radius + 1.75, return_sorted=False)
    idx = np.repeat(np.arange(len(ids)), [len(v) for v in ids])
    poses = np.concatenate(ids).astype(int)
    assert len(idx), "No nearby scenery in test"
    yaw = road[poses, 2, None]
    dx, dz = (xz[idx] - road[poses, None, :2]).transpose(2, 0, 1)
    forward = dx * np.cos(yaw) + dz * np.sin(yaw)
    side = dx * np.sin(yaw) - dz * np.cos(yaw)
    return np.stack([forward, tri[idx, :, 1], side], axis=2), poses


def overlap(t, half):
    """Triangle vs axis-aligned box. The three box axes are already checked."""
    def separates(norm):
        proj = (t * norm[:, None]).sum(2)
        return np.maximum(proj.min(1), -proj.max(1)) > (np.abs(norm) * half).sum(1)

    edge = t - np.roll(t, 1, axis=1)
    split = separates(np.cross(edge[:, 0], edge[:, 1]))
    for i in range(3):
        for axis in np.eye(3):
            split |= separates(np.cross(edge[:, i], axis))
    return ~split


def check_site(name, dims, road, triangles, pose):
    # Expand a Runner's footprint to include the entire pass from centre to shoulder.
    # The scale splits both rider and truck traffic into one queue at Limekiln.
    lane = road[pose, 3] if name == "runner" else np.zeros(len(pose))
    half = np.broadcast_to(dims * .5, (len(pose), 3)).copy()
    half[:, 2] += lane * .5
    mid = np.stack([np.zeros(len(pose)), .041 + half[:, 1], lane * .5], axis=1)
    # Add 30 mm around every box in plan. The maximum step is 40 mm between poses.
    half[:, [0, 2]] += .03
    assert np.max(np.linalg.norm(half[:, [0, 2]], axis=1) + lane * .5) < 1.75
    broad = ((triangles.min(1) <= mid + half) & (triangles.max(1) >= mid - half)).all(1)
    hit = overlap(triangles[broad] - mid[broad, None], half[broad])
    if hit.any():
        raise ValueError(f"{name} obstructed at {road[pose[broad][hit][0], :2]}")


def following_clearance(hull, road, spacing, shoulder):
    """Advisory. Project both convex footprints onto the line joining their centres."""
    a = road[road[:, 4] + spacing <= road[-1, 4]]
    coords = [road[:, 0], road[:, 1], np.unwrap(road[:, 2]), road[:, 3]]
    b = np.array([np.interp(a[:, 4] + spacing, road[:, 4], col) for col in coords]).T

    def centre(r):
        side = np.stack([np.sin(r[:, 2]), -np.cos(r[:, 2])], axis=1)
        return r[:, :2] + side * r[:, 3, None] if shoulder else r[:, :2]

    delta = centre(b) - centre(a)
    theta = np.arctan2(delta[:, 1], delta[:, 0])
    # Model fronts point down local -X. Positive local Z faces the rider shoulder.
    def reach(r, sign):
        angle = theta - r[:, 2]
        axis = np.stack([np.cos(angle), np.sin(angle)], axis=1)
        return (axis @ (sign * hull.T)).max(1)

    return (np.linalg.norm(delta, axis=1) - reach(a, -1) - reach(b, 1)).min()


def check(folder):
    jobs, sites, arm = json.loads((folder / "study.json").read_text())
    sizes, hulls = {}, {}
    for name, (length, spacing) in jobs.items():
        p = mesh(folder, name)
        scale = length / np.ptp(p[:, 0])
        sizes[name] = np.ptp(p, axis=0) * scale
        centred = (p - .5 * (p.min(0) + p.max(0)))[:, [0, 2]] * scale
        hulls[name] = centred[ConvexHull(centred).vertices]
        assert spacing - length > .04 and arm - length * .5 > .1
        print(f"{name:8} L/H/W {sizes[name].round(3)}  gap {spacing-length:.3f}  Salt arm {arm-length*.5:.3f}")
    tight = {name: np.inf for name in jobs}
    for stop, routes in sites:
        triangles = mesh(folder, stop).reshape(-1, 3, 3)
        for i, route in enumerate(routes):
            road = np.array(route)
            local, indices = obstacles(triangles, road)
            for name, (_, spacing) in jobs.items():
                check_site(name, sizes[name], road, local, indices)
                gap = following_clearance(hulls[name], road, spacing, name == "runner")
                tight[name] = min(tight[name], gap)
                # Stress probe only. No alteration to actual traffic or queue spacing.
                probe = spacing + (.8 if name == "runner" else .1)
                assert following_clearance(hulls[name], road, probe, name == "runner") > 0
            print(f"{stop} grade {i} · {len(road)} poses · static clear")
    print("Conservative same-job bend gaps at present spacing",
          {k: round(float(v), 3) for k, v in tight.items()})


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["godot", "--headless", "-s", "test/dry_road/clearance.gd", "--", tmp], check=True)
        check(Path(tmp))
