"""Render the trajectories of an n-body output csv with OVITO.

usage:
  python plot_trajectories.py run/output.csv                    # still image trajectories.png (final frame)
  python plot_trajectories.py run/output.csv -o orbit.mp4       # animation (.mp4 / .gif / .avi / .mov)
  python plot_trajectories.py run/output.csv -o orbit.mp4 --every 5   # faster: render every 5th saved frame
  python plot_trajectories.py run/output.csv --axes             # add axes tripod, bounding box and extent labels
  python plot_trajectories.py run/output.csv --view xy          # iso (default), xy, xz or yz
  python plot_trajectories.py run/output.csv --xyz traj.xyz     # also keep the trajectory as a file for the OVITO desktop app
"""
import argparse
import tempfile
import numpy as np
from ovito.io import import_file
from ovito.modifiers import GenerateTrajectoryLinesModifier
from ovito.qt_compat import QtCore
from ovito.vis import Viewport, TachyonRenderer, CoordinateTripodOverlay, TextLabelOverlay

Align = QtCore.Qt.AlignmentFlag

ap = argparse.ArgumentParser()
ap.add_argument("csv")
ap.add_argument("-o", "--output", default="trajectories.png")
ap.add_argument("--axes", action="store_true", help="draw axes tripod, bounding box and extent labels")
ap.add_argument("--view", choices=["iso", "xy", "xz", "yz"], default="iso")
ap.add_argument("--fps", type=int, default=20)
ap.add_argument("--frame-dt", type=float, help="simulation time between saved frames (save_interval * dt); adds a time label")
ap.add_argument("--every", type=int, default=1, help="animation: render only every n-th saved frame (faster)")
ap.add_argument("--xyz", help="also save the converted multi-frame xyz file here")
args = ap.parse_args()

# each saved step is one line: x, x1, y1, z1, x2, y2, z2, ...  (other keys, e.g. v, are skipped)
frames = []
with open(args.csv) as f:
    for line in f:
        key, *values = line.split(",")
        if key.strip() == "x":
            frames.append(np.array(values, dtype=float).reshape(-1, 3))

# the simulation appends to the output file, so it may hold several runs: keep only the last one
starts = [i for i, fr in enumerate(frames) if np.array_equal(fr, frames[0])]
if len(starts) > 1:
    print(f"note: file holds {len(starts)} runs, plotting only the last one")
    frames = frames[starts[-1]:]
n_objects, n_frames = frames[0].shape[0], len(frames)

all_pos = np.concatenate(frames)
lo, hi = all_pos.min(axis=0), all_pos.max(axis=0)
extent = (hi - lo).max() or 1.0
pad = 0.05 * extent
cell_origin, cell_size = lo - pad, hi - lo + 2 * pad  # bounding box around the whole motion

# OVITO reads a multi-frame extended xyz file as a trajectory (the Lattice defines the bounding box)
header = (f'Lattice="{cell_size[0]:.17g} 0 0 0 {cell_size[1]:.17g} 0 0 0 {cell_size[2]:.17g}" '
          f'Origin="{cell_origin[0]:.17g} {cell_origin[1]:.17g} {cell_origin[2]:.17g}" '
          'Pbc="F F F" Properties=species:S:1:pos:R:3')
with tempfile.NamedTemporaryFile("w", suffix=".xyz") as tmp:
    for k, pos in enumerate(frames):
        time_tag = f" Time={k * args.frame_dt:.10g}" if args.frame_dt else ""
        tmp.write(f"{n_objects}\n{header}{time_tag}\n")
        for i, (x, y, z) in enumerate(pos, start=1):
            tmp.write(f"obj{i} {x:.17g} {y:.17g} {z:.17g}\n")
    tmp.flush()
    if args.xyz:
        import shutil
        shutil.copy(tmp.name, args.xyz)
    pipeline = import_file(tmp.name)

    # paths of every object; during an animation they grow with the current frame
    traj = GenerateTrajectoryLinesModifier(only_selected=False)
    traj.vis.upto_current_time = args.output.lower().endswith((".mp4", ".gif", ".avi", ".mov"))
    traj.vis.width = 0.006 * extent
    pipeline.modifiers.append(traj)

    data = pipeline.source.data
    data.particles.vis.radius = 0.015 * extent
    data.cell.vis.line_width = 0.002 * extent
    data.cell.vis.enabled = args.axes
    pipeline.add_to_scene()

    vp = {"iso": Viewport(type=Viewport.Type.Perspective, camera_dir=(-1, -1, -1)),
          "xy": Viewport(type=Viewport.Type.Top),
          "xz": Viewport(type=Viewport.Type.Front),
          "yz": Viewport(type=Viewport.Type.Left)}[args.view]
    if args.axes:
        vp.overlays.append(CoordinateTripodOverlay(alignment=Align.AlignLeft | Align.AlignTop, size=0.12, font_size=0.35, offset_y=-0.04))
        label = (f"x: [{lo[0]:.4g}, {hi[0]:.4g}]   y: [{lo[1]:.4g}, {hi[1]:.4g}]   z: [{lo[2]:.4g}, {hi[2]:.4g}]\n"
                 f"saved frame [SourceFrame] of {n_frames - 1}"
                 + ("\ntime: [Time] s" if args.frame_dt else ""))
        vp.overlays.append(TextLabelOverlay(text=label, alignment=Align.AlignRight | Align.AlignTop,
                                            font_size=0.035, text_color=(0, 0, 0)))

    size = (800, 600)
    vp.zoom_all(size=size)
    renderer = TachyonRenderer()
    if args.output.lower().endswith((".mp4", ".gif", ".avi", ".mov")):
        vp.render_anim(filename=args.output, size=size, fps=args.fps, every_nth=args.every, renderer=renderer)
    else:
        vp.render_image(filename=args.output, size=size, renderer=renderer, frame=n_frames - 1 )
print(f"wrote {args.output}")
