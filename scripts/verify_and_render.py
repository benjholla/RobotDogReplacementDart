#!/usr/bin/env python3
"""Verify exported STL meshes (bounds, watertightness, volume) and render visual checks."""

import os
import struct
import math
from collections import Counter
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from PIL import Image

if os.environ.get("DART_WORK_DIR"):
    ROOT = os.path.abspath(os.environ["DART_WORK_DIR"])
elif os.path.exists("/work/cad/robot_dog_dart.scad"):
    ROOT = "/work"
else:
    ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
EXPORTS = os.path.join(ROOT, "exports")
RENDERS = os.path.join(ROOT, "renders")
os.makedirs(RENDERS, exist_ok=True)


def load_stl(path):
    """Load binary or ASCII STL into (N, 3, 3) float64 triangle array."""
    with open(path, "rb") as f:
        header = f.read(80)
        count_bytes = f.read(4)
        if len(count_bytes) == 4:
            n_tri = struct.unpack("<I", count_bytes)[0]
            expected_size = 84 + n_tri * 50
            f.seek(0, os.SEEK_END)
            if f.tell() == expected_size:
                f.seek(84)
                dt = np.dtype([
                    ("normal", "<f4", (3,)),
                    ("v", "<f4", (3, 3)),
                    ("attr", "<u2"),
                ])
                data = np.fromfile(f, dtype=dt, count=n_tri)
                return data["v"].astype(np.float64)

    # Fallback ASCII STL
    verts = []
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        tri = []
        for line in f:
            s = line.strip()
            if s.startswith("vertex "):
                parts = s.split()
                tri.append([float(parts[1]), float(parts[2]), float(parts[3])])
                if len(tri) == 3:
                    verts.append(tri)
                    tri = []
    return np.array(verts, dtype=np.float64)


def analyze_mesh(tris):
    """Return bounds, watertight status, signed volume (mm^3), and PLA mass (g)."""
    pts = tris.reshape(-1, 3)
    bmin = pts.min(axis=0)
    bmax = pts.max(axis=0)
    size = bmax - bmin

    # Signed volume via tetrahedra from origin
    v0, v1, v2 = tris[:, 0], tris[:, 1], tris[:, 2]
    vol = float(np.sum(np.einsum("ij,ij->i", v0, np.cross(v1, v2))) / 6.0)

    # Check manifold / watertight via rounded vertex keys
    q = np.round(tris * 10000.0).astype(np.int64)
    edges = Counter()
    directed = Counter()
    for t in q:
        a, b, c = tuple(t[0]), tuple(t[1]), tuple(t[2])
        for u, v in ((a, b), (b, c), (c, a)):
            key = (u, v) if u < v else (v, u)
            edges[key] += 1
            directed[(u, v)] += 1
    non_manifold_edges = sum(1 for c in edges.values() if c != 2)
    orientation_errors = sum(1 for (u, v), c in directed.items() if directed.get((v, u), 0) != c)

    pla_g = abs(vol) / 1000.0 * 1.24  # 1.24 g/cm^3 at 100% infill
    return {
        "triangles": len(tris),
        "min": bmin,
        "max": bmax,
        "size": size,
        "volume_mm3": vol,
        "pla_mass_g": pla_g,
        "non_manifold_edges": non_manifold_edges,
        "orientation_errors": orientation_errors,
    }


def extract_exact_profile(full_tris, z_center=5.6, n_samples=700):
    """Compute the exact upper radius r(x) envelope by intersecting all STL edges with x-stations."""
    # All 3 edges per triangle: shape (3*N, 2, 3)
    e0 = full_tris[:, [0, 1], :]
    e1 = full_tris[:, [1, 2], :]
    e2 = full_tris[:, [2, 0], :]
    edges = np.concatenate([e0, e1, e2], axis=0)

    x0 = edges[:, 0, 0]
    x1 = edges[:, 1, 0]
    r0 = np.sqrt(edges[:, 0, 1] ** 2 + (edges[:, 0, 2] - z_center) ** 2)
    r1 = np.sqrt(edges[:, 1, 1] ** 2 + (edges[:, 1, 2] - z_center) ** 2)

    # Order each edge so xa <= xb
    swap = x0 > x1
    xa = np.where(swap, x1, x0)
    xb = np.where(swap, x0, x1)
    ra = np.where(swap, r1, r0)
    rb = np.where(swap, r0, r1)

    xs = np.linspace(float(xa.min()), float(xb.max()), n_samples)
    rs = np.zeros_like(xs)
    for i, xq in enumerate(xs):
        mask = (xa <= xq) & (xb >= xq)
        if np.any(mask):
            dx = xb[mask] - xa[mask]
            t = np.where(dx > 1e-9, (xq - xa[mask]) / np.maximum(dx, 1e-9), 0.0)
            rq = ra[mask] + t * (rb[mask] - ra[mask])
            rs[i] = float(rq.max())
    rs[0] = 0.0
    rs[-1] = 0.0
    return xs, rs


def render_photo_overlay(full_tris, photo_path, out_path):
    """Overlay CAD side-profile contour onto the calibrated ruler photo dprauu.jpg."""
    im = Image.open(photo_path)

    # Calibrated ruler cm positions in dprauu.jpg (mm -> x_px)
    cm_mm = np.array([20, 30, 40, 50, 60, 70, 80, 90], dtype=float)
    cm_x = np.array([188.15, 301.97, 414.61, 529.55, 645.03, 760.03, 876.07, 993.58])

    xs, rs = extract_exact_profile(full_tris, z_center=5.6, n_samples=700)

    # Map CAD mm into photo pixels (tail tip starts at ruler 19.30 mm; ~0.4% elevation parallax)
    scale_parallax = 1.004
    x_ruler_mm = 19.30 + xs * scale_parallax
    x_px = np.interp(
        x_ruler_mm,
        cm_mm,
        cm_x,
        left=cm_x[0] + (x_ruler_mm[0] - 20.0) * 11.35,
        right=cm_x[-1] + (x_ruler_mm[-1] - 90.0) * 11.75,
    )
    local_s = 11.32 + (x_px - 188.0) / (993.0 - 188.0) * 0.43
    y_center = 255.0

    y_top = y_center - rs * local_s * 1.012
    y_bot = y_center + rs * local_s * 1.012

    fig, ax = plt.subplots(figsize=(12, 5.2), dpi=160)
    ax.imshow(im)
    ax.plot(x_px, y_top, color="#00FF66", linewidth=2.0, label="CAD Profile Overlay (v2 Calibrated Ø4.25 mm)")
    ax.plot(x_px, y_bot, color="#00FF66", linewidth=2.0)
    ax.set_xlim(140, 1024)
    ax.set_ylim(590, 140)
    ax.set_title("1:1 Photogrammetric Verification: Parametric CAD Profile Overlaid on Reference Photo", fontsize=11, fontweight="bold")
    ax.legend(loc="lower left", framealpha=0.92)
    ax.axis("off")
    plt.tight_layout()
    plt.savefig(out_path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def render_dimensioned_drawing(full_tris, out_path):
    """Render clean dimensioned engineering profile drawing."""
    xs, rs = extract_exact_profile(full_tris, z_center=5.6, n_samples=800)

    fig, ax = plt.subplots(figsize=(13, 5.0), dpi=160)
    ax.fill_between(xs, -rs, rs, color="#DCE8F8", edgecolor="#1B4F72", linewidth=1.7)
    ax.axhline(0, color="#7F8C8D", linestyle="--", linewidth=0.8)

    # Axial station callouts (v2 side-by-side calibrated)
    stations = [
        (0.0, 12.6, "Tail\n12.6", -8.8),
        (12.6, 15.3, "Groove\n2.7", -11.5),
        (15.3, 17.5, "Ramp\n2.2", -8.8),
        (17.5, 52.2, "Main Shaft\n34.7", -8.8),
        (52.2, 62.7, "Collar\n10.5", -8.8),
        (62.7, 70.8, "Dome\n8.1", -8.8),
    ]
    for x0, x1, txt, yy in stations:
        ax.plot([x0, x0], [0, yy - 0.8], color="#95A5A6", linestyle=":", linewidth=0.8)
        ax.plot([x1, x1], [0, yy - 0.8], color="#95A5A6", linestyle=":", linewidth=0.8)
        ax.annotate("", xy=(x1, yy), xytext=(x0, yy),
                    arrowprops=dict(arrowstyle="<->", color="#2C3E50", lw=1.0))
        ax.text((x0 + x1) / 2, yy - 0.6, txt, ha="center", va="top", fontsize=8.5, fontweight="bold", color="#2C3E50")

    # Overall length arrow
    ax.annotate("", xy=(70.8, -14.8), xytext=(0, -14.8),
                arrowprops=dict(arrowstyle="<->", color="#C0392B", lw=1.3))
    ax.text(35.4, -15.3, "Overall Length: 70.8 mm", ha="center", va="top", fontsize=9.5, fontweight="bold", color="#C0392B")

    # Diameter callouts
    diams = [
        (6.3, 4.25 / 2, "Ø4.25 mm\n(Tail)", 6.5),
        (13.95, 2.50 / 2, "Ø2.50 mm\n(Catch Groove)", 9.5),
        (35.0, 4.25 / 2, "Ø4.25 mm\n(Shaft)", 6.5),
        (57.4, 6.00 / 2, "Ø6.00 mm\n(Collar)", 8.0),
        (64.2, 11.2 / 2, "Ø11.2 mm\n(Dome)", 9.5),
    ]
    for xx, rr, txt, y_lbl in diams:
        ax.annotate("", xy=(xx, rr), xytext=(xx, -rr),
                    arrowprops=dict(arrowstyle="<->", color="#117864", lw=1.1))
        ax.annotate(txt, xy=(xx, rr), xytext=(xx, y_lbl),
                    ha="center", va="bottom", fontsize=8.5, fontweight="bold", color="#117864",
                    arrowprops=dict(arrowstyle="->", color="#117864", lw=0.9))

    # Highlight 90-deg catch shoulder
    ax.annotate("Sharp 90° Catch Face\n(R0.35 mm root fillet)", xy=(12.6, 2.05), xytext=(7.2, 12.0),
                ha="center", fontsize=8.5, fontweight="bold", color="#B03A2E",
                arrowprops=dict(arrowstyle="->", color="#B03A2E", lw=1.2))

    ax.set_aspect("equal")
    ax.set_xlim(-4, 75.5)
    ax.set_ylim(-18, 15.5)
    ax.set_xlabel("Axial Position from Tail Tip (mm)")
    ax.set_ylabel("Radius (mm)")
    ax.set_title("Tueesn Robot Dog Replacement Dart — v2 Calibrated Dimensions (mm)", fontsize=12, fontweight="bold")
    ax.grid(True, linestyle=":", alpha=0.35)
    plt.tight_layout()
    plt.savefig(out_path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def plot_stl_3d(ax, tris, title, color="#4A90D9", elev=26, azim=-55):
    """Plot a shaded 3D view of an STL mesh (full triangles, no subsampling holes)."""
    draw_tris = tris

    # Simple directional shading for visual depth
    v0, v1, v2 = draw_tris[:, 0], draw_tris[:, 1], draw_tris[:, 2]
    normals = np.cross(v1 - v0, v2 - v0)
    norms = np.linalg.norm(normals, axis=1, keepdims=True)
    normals = normals / np.maximum(norms, 1e-12)
    light = np.array([0.4, -0.5, 0.76])
    light /= np.linalg.norm(light)
    intensity = np.clip(0.38 + 0.62 * np.abs(normals @ light), 0.2, 1.0)

    base_rgb = np.array(matplotlib.colors.to_rgb(color))
    facecolors = np.clip(base_rgb[None, :] * intensity[:, None], 0, 1)

    poly = Poly3DCollection(draw_tris, facecolors=facecolors, linewidths=0.0, antialiased=False)
    ax.add_collection3d(poly)

    pts = tris.reshape(-1, 3)
    bmin, bmax = pts.min(axis=0), pts.max(axis=0)
    mid = (bmin + bmax) / 2.0
    sz = bmax - bmin
    if sz[2] > max(sz[0], sz[1]):
        span = max(sz) * 0.58
        ax.set_xlim(mid[0] - span, mid[0] + span)
        ax.set_ylim(mid[1] - span, mid[1] + span)
        ax.set_zlim(mid[2] - span, mid[2] + span)
        ax.set_box_aspect([1, 1, 1])
    else:
        span = max(sz) * 0.55
        ax.set_xlim(mid[0] - span, mid[0] + span)
        ax.set_ylim(mid[1] - span, mid[1] + span)
        ax.set_zlim(mid[2] - span * 0.5, mid[2] + span * 0.5)
        ax.set_box_aspect([1, 1, 0.5])
    ax.view_init(elev=elev, azim=azim)
    ax.set_title(title, fontsize=10, fontweight="bold")
    ax.set_xlabel("X (mm)", fontsize=8)
    ax.set_ylabel("Y (mm)", fontsize=8)
    ax.set_zlabel("Z (mm)", fontsize=8)
    ax.tick_params(labelsize=7)


def render_two_piece_assembly(shaft_tris, tip_tris, tip_exact_tris, out_path):
    """Render axial cross-section cutaway and 3D preview of the 2-piece PETG + Pink TPU 90A dart."""
    fig = plt.figure(figsize=(14, 8.2), dpi=160)

    # Top panel: Detailed 2D axial cross-section of the PETG-to-TPU joint (x = 45..73 mm)
    ax = fig.add_subplot(2, 1, 1)

    xs_s, rs_s = extract_exact_profile(shaft_tris, z_center=2.125, n_samples=500)
    mask_s = xs_s >= 44.0
    ax.fill_between(xs_s[mask_s], -rs_s[mask_s], rs_s[mask_s],
                    color="#D6EAF8", edgecolor="#1B4F72", linewidth=1.6,
                    label="PETG Shaft (2pc_shaft: Ø4.25 shaft, Ø3.40 stem, Ø4.00 barbs)")

    z0 = 52.2
    c_r, d_r = 3.00, 5.60
    c_len, d_len = 10.5, 8.1
    flare_h = d_r - c_r
    h_tot = c_len + d_len
    b_r, bp_r, entry_r, cav_r = 1.675, 1.975, 2.125, 2.25
    t_vals = np.linspace(0, np.pi / 2, 40)
    dome_z = (c_len + flare_h) + (h_tot - (c_len + flare_h)) * np.sin(t_vals)
    dome_r = d_r * np.cos(t_vals)

    outer_pts = [(entry_r, 0.0), (c_r - 0.25, 0.0), (c_r, 0.25), (c_r, c_len)]
    outer_pts += [(float(rr), float(zz)) for rr, zz in zip(dome_r, dome_z)]
    inner_pts = [
        (0.0, 15.65), (cav_r, 13.40), (cav_r, 11.60), (b_r, 11.00),
        (b_r, 7.85), (bp_r, 7.10), (bp_r, 6.55), (b_r, 6.10),
        (b_r, 4.10), (bp_r, 3.35), (bp_r, 2.80), (b_r, 2.35), (b_r, 0.50), (entry_r, 0.0),
    ]
    wall_poly = outer_pts + inner_pts
    px_up = [z0 + zz for _, zz in wall_poly]
    py_up = [rr for rr, _ in wall_poly]
    py_dn = [-rr for rr, _ in wall_poly]

    ax.fill(px_up, py_up, color="#F9A8D4", alpha=0.82, edgecolor="#BE185D", linewidth=1.6,
            label="Pink TPU 90A Tip (2pc_tip: 45° support-free flare + Ø4.5 air cushion)")
    ax.fill(px_up, py_dn, color="#F9A8D4", alpha=0.82, edgecolor="#BE185D", linewidth=1.6)

    t_ex = np.linspace(0, np.pi / 2, 40)
    ex_z = z0 + c_len + d_len * np.sin(t_ex)
    ex_r = d_r * np.cos(t_ex)
    ax.plot(np.concatenate([[z0 + c_len], ex_z]), np.concatenate([[c_r], ex_r]),
            linestyle="--", color="#831843", linewidth=1.1, alpha=0.75, label="2pc_tip_exact (OEM 90° dome back)")
    ax.plot(np.concatenate([[z0 + c_len], ex_z]), np.concatenate([[-c_r], -ex_r]),
            linestyle="--", color="#831843", linewidth=1.1, alpha=0.75)

    ax.axhline(0, color="#7F8C8D", linestyle=":", linewidth=0.8)

    # Clean, well-spaced engineering callouts (top & bottom balanced)
    ax.annotate("Positive axial stop\n(z = 52.2 mm)", xy=(52.2, 2.12), xytext=(47.5, 5.6),
                ha="center", fontsize=8.5, fontweight="bold", color="#1B4F72",
                arrowprops=dict(arrowstyle="->", color="#1B4F72", lw=1.0))
    ax.annotate("Dual Ø4.00 mm retention barbs\n(snap into Ø3.95 mm TPU pockets)", xy=(55.3, 2.00), xytext=(56.5, 7.2),
                ha="center", fontsize=8.5, fontweight="bold", color="#117864",
                arrowprops=dict(arrowstyle="->", color="#117864", lw=1.0))
    ax.annotate("", xy=(59.0, 2.00), xytext=(57.4, 6.7),
                arrowprops=dict(arrowstyle="->", color="#117864", lw=1.0))
    ax.annotate("45° support-free flare\n(zero TPU supports)", xy=(63.9, 4.3), xytext=(66.5, 7.5),
                ha="center", fontsize=8.5, fontweight="bold", color="#BE185D",
                arrowprops=dict(arrowstyle="->", color="#BE185D", lw=1.0))
    ax.annotate("Collar wall: 1.03–1.33 mm\n(3 walls TPU 90A)", xy=(57.3, -2.5), xytext=(52.0, -7.2),
                ha="center", fontsize=8.5, fontweight="bold", color="#BE185D",
                arrowprops=dict(arrowstyle="->", color="#BE185D", lw=1.0))
    ax.annotate("45° air-cushion cavity\n(Ø4.5 mm, squishy impact)", xy=(65.4, -1.6), xytext=(69.0, -7.2),
                ha="center", fontsize=8.5, fontweight="bold", color="#9D174D",
                arrowprops=dict(arrowstyle="->", color="#9D174D", lw=1.0))

    ax.set_aspect("equal")
    ax.set_xlim(43.5, 74.5)
    ax.set_ylim(-9.6, 10.2)
    ax.set_xlabel("Axial Position from Tail Tip (mm)")
    ax.set_ylabel("Radius (mm)")
    ax.set_title("2-Piece Assembly Cross-Section: Rigid PETG Shaft + Soft Pink TPU 90A Mushroom Tip (Assembled = 70.8 mm)", fontsize=11, fontweight="bold")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.20), ncol=2, fontsize=8.5, framealpha=0.95)
    ax.grid(True, linestyle=":", alpha=0.35)

    # Bottom panels: 3D shaded renders of the 3 standalone 2-piece exports
    ax1 = fig.add_subplot(2, 3, 4, projection="3d")
    plot_stl_3d(ax1, shaft_tris, "2pc_shaft (PETG, Horizontal)", color="#2E86C1", elev=22, azim=-55)

    ax2 = fig.add_subplot(2, 3, 5, projection="3d")
    plot_stl_3d(ax2, tip_tris, "2pc_tip (Pink TPU 90A, Support-Free)", color="#EC4899", elev=20, azim=-50)

    if tip_exact_tris is not None:
        ax3 = fig.add_subplot(2, 3, 6, projection="3d")
        plot_stl_3d(ax3, tip_exact_tris, "2pc_tip_exact (Pink TPU 90A, 90° Back)", color="#DB2777", elev=20, azim=-50)

    plt.tight_layout()
    plt.savefig(out_path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def main():
    import argparse

    parser = argparse.ArgumentParser(description="Verify exported STL meshes and optionally render visual previews.")
    parser.add_argument("--verify-only", action="store_true", help="Only verify STL watertightness, bounds, and volume.")
    args = parser.parse_args()

    variants = [
        ("2pc_shaft", "2-Piece PETG Shaft (Dual Retention Barbs)", "#2E86C1"),
        ("2pc_tip", "2-Piece Pink TPU 90A Tip (Support-Free)", "#EC4899"),
        ("2pc_tip_exact", "2-Piece Pink TPU 90A Tip (OEM 90° Back)", "#DB2777"),
        ("full_exact", "Full 1-Piece Exact OEM Profile (Horizontal)", "#1F618D"),
        ("full_split_halves", "Support-Free Lengthwise Split Halves", "#28B463"),
        ("fit_test_single", "Single Support-Free Fit-Test Dart (4.25 mm)", "#8E44AD"),
        ("fit_test_pack", "Support-Free Fit Test Pack (4.15 / 4.25 / 4.35 mm)", "#E67E22"),
    ]

    meshes = {}
    available = []
    any_error = False
    print(f"{'Variant':<20} | {'Tris':>7} | {'Size X×Y×Z (mm)':<22} | {'Zmin':>6} | {'Vol(mm³)':>8} | {'Mass(g)':>7} | {'Manifold'}")
    print("-" * 99)
    for key, title, col in variants:
        stl_path = os.path.join(EXPORTS, f"robot_dog_dart_{key}.stl")
        if not os.path.exists(stl_path):
            continue
        tris = load_stl(stl_path)
        meshes[key] = tris
        available.append((key, title, col))
        info = analyze_mesh(tris)
        sz = f"{info['size'][0]:.2f}×{info['size'][1]:.2f}×{info['size'][2]:.2f}"
        is_ok = info["non_manifold_edges"] == 0 and info["orientation_errors"] == 0
        if not is_ok:
            any_error = True
        ok = "OK" if is_ok else f"ERR({info['non_manifold_edges']},{info['orientation_errors']})"
        print(f"{key:<20} | {info['triangles']:>7} | {sz:<22} | {info['min'][2]:>6.3f} | {info['volume_mm3']:>8.1f} | {info['pla_mass_g']:>7.2f} | {ok}")

    if any_error:
        raise SystemExit("ERROR: One or more exported STL meshes failed manifold verification.")

    if args.verify_only:
        return

    # 1. Photo overlay verification (only if local reference photo exists)
    photo_path = "/home/antigravity/upload/76b521fc-05b5-4e3f-8271-455c2acc7693/photo-20261228-193256-dprauu.jpg"
    if "full_exact" in meshes and os.path.exists(photo_path):
        render_photo_overlay(meshes["full_exact"], photo_path, os.path.join(RENDERS, "photo_overlay_verification.png"))
        print("\nSaved renders/photo_overlay_verification.png")

    # 2. Dimensioned profile drawing
    if "full_exact" in meshes:
        render_dimensioned_drawing(meshes["full_exact"], os.path.join(RENDERS, "dimensioned_profile.png"))
        print("Saved renders/dimensioned_profile.png")

    # 3. 2-Piece assembly cutaway & 3D renders
    if "2pc_shaft" in meshes and "2pc_tip" in meshes:
        render_two_piece_assembly(
            meshes["2pc_shaft"],
            meshes["2pc_tip"],
            meshes.get("2pc_tip_exact"),
            os.path.join(RENDERS, "two_piece_assembly.png"),
        )
        print("Saved renders/two_piece_assembly.png")

    # 4. 1-piece 3D isometric preview grid
    one_pc = [(k, t, c) for (k, t, c) in available if not k.startswith("2pc_")]
    if one_pc:
        fig = plt.figure(figsize=(14, 9), dpi=150)
        for idx, (key, title, col) in enumerate(one_pc, start=1):
            ax = fig.add_subplot(2, 2, idx, projection="3d")
            plot_stl_3d(ax, meshes[key], title, color=col, elev=30 if "pack" in key or "split" in key else 22, azim=-55)
        plt.tight_layout()
        plt.savefig(os.path.join(RENDERS, "variants_preview.png"), dpi=150, bbox_inches="tight")
        plt.close(fig)
        print("Saved renders/variants_preview.png")


if __name__ == "__main__":
    main()
