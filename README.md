# RobotDogReplacementDart

Parametric 3D-printable replacement dart for the **Tueesn Robot Dog** (Amazon: `https://a.co/d/0aoOUzxz`), designed for FDM 3D printing on a **Bambu Lab P2S** (0.4 mm nozzle).

> **Phase 1 — Single-Material Proof of Concept:** This initial release focuses on dialing in the **body diameter, barrel fit, and catch-groove latch geometry** in a single rigid filament (PLA / PLA+ / PETG). Once the catch and firing reliability are proven, a two-piece soft TPU mushroom tip can be added in Phase 2.

---

## Visual Verification

### 1:1 Overlay Against Calibrated Reference Photo
![CAD Profile Overlay](renders/photo_overlay_verification.png)

### Nominal Dimensions
![Dimensioned Side Profile](renders/dimensioned_profile.png)

### Printable Variants
![Printable Variants Preview](renders/variants_preview.png)

### Interactive Catch & Release Mechanism Diagnostic
- **Live interactive demo:** https://ben-holland.com/RobotDogReplacementDart/diagnostics/catch_mechanism.html
- **Local offline file:** [`diagnostics/catch_mechanism.html`](diagnostics/catch_mechanism.html) (zero external dependencies)

Interactive cutaway and end-on cross-section of the spring-loaded sear catch, trigger release, and why flat-bottomed test prints slip when rotated to `0°`.

---

## Quick Start: Build the 3D Models (Docker)

Generated `.3mf` and `.stl` meshes are gitignored so the repository stays lean and reproducible. Build all models locally with Docker (no local OpenSCAD or Python install required):

### macOS / Linux
```bash
./build.sh
```

### Windows (CMD or PowerShell)
```bat
build.bat
```

Both wrappers automatically build the `robot-dog-dart-builder` Docker image on first run, export all variants into `exports/` as **`.3mf`** (recommended for Bambu Studio) and compact **Binary `.stl`** (universal slicer compatibility), and verify every mesh is 100% watertight/manifold.

### Useful Build Options
```bash
# Build only the 3-dart fit-test plate (fastest iteration)
./build.sh --part fit_test_pack          # Windows: build.bat --part fit_test_pack

# Override any CAD parameter without editing the .scad file
./build.sh -D shaft_d=4.10 -D tail_d=4.10 -D groove_d=2.20

# Also regenerate dimension/3D preview PNGs in renders/
./build.sh --render

# Force rebuilding the Docker image
./build.sh --rebuild-image
```

*(Prefer a GUI? You can also open [`cad/robot_dog_dart.scad`](cad/robot_dog_dart.scad) directly in OpenSCAD and use the Customizer panel, or run `./scripts/build_models.sh` natively if OpenSCAD is installed.)*

---

## Generated Output Files (`exports/`)

Running `./build.sh` or `build.bat` generates both `.3mf` and Binary `.stl` for each variant:

| File (`.3mf` & Binary `.stl`) | Description | Supports Needed? | Recommended Use |
|---|---|---|---|
| `robot_dog_dart_fit_test_single` | Single support-free horizontal dart at proven `4.25 mm` shaft OD / `2.50 mm` catch neck with `0.35 mm` flat bed contact | **None** | **Recommended for load/fire testing!** Print 2 copies and thumb-flex test 1 before loading |
| `robot_dog_dart_fit_test_pack` | **3-dart tolerance plate** (`4.15`, `4.25`, `4.35 mm` shaft OD) with `0.35 mm` flat bed contact and crisp flat-pad collar size labels | **None** | Fine-tuning barrel clearance (~12 min print) |
| `robot_dog_dart_full_split_halves` | Exact 1:1 round OEM dart split cleanly lengthwise into two halves lying flat on the plate | **None** | Smoothest round barrel surface + max bed-fused neck strength (dab of CA glue) |
| `robot_dog_dart_full_exact` | Exact 1:1 round single-piece OEM dart lying horizontally | **Tree (Auto) or Snug** | True 1-piece round print with full lengthwise catch-neck strength |

---

## Measured Reference Dimensions (v2 Calibrated)

Initial measurements from millimeter tape-measure photos, then side-by-side calibrated against a printed `4.25 mm` gauge directly beside the OEM dart:

| Feature | v2 Nominal (mm) | Notes |
|---|---|---|
| **Overall length** | `70.8` | Tail tip to mushroom dome apex |
| **Tail & main shaft OD** | `4.25` | Confirmed smooth barrel slide (~`0.10–0.15 mm` clearance vs. OEM); test pack spans `4.15 / 4.25 / 4.35 mm` |
| **Tail length** | `12.6` | Hemispherical end (`R = 2.125 mm`) to sharp 90° catch lip |
| **Catch groove OD** | `2.50` | Matches OEM neck; +28% bending strength over v1 `2.30 mm` |
| **Catch groove flat length** | `2.70` | Includes `0.35 mm` inner root fillet for snap-stress relief |
| **Groove-to-shaft ramp length** | `2.20` | Smooth conical transition up to main shaft |
| **Exposed straight shaft length** | `34.7` | Ramp end to front collar (`52.2 mm` total from tail tip) |
| **Front collar OD × length** | `6.00 × 10.5` | Matches OEM red sleeve section |
| **Mushroom dome OD × length** | `11.2 × 8.1` | Semi-ellipsoidal nose bumper (`62.7 mm` stop face from tail tip) |

---

## Recommended Bambu Studio Settings (Bambu Lab P2S)

**Critical strength rule:** Always print the darts **horizontally** (as already oriented in the exported files) with **6+ wall loops**. The catch groove is `2.50 mm` thick—printing horizontally with solid wall loops runs continuous extruded strands lengthwise through the neck for **5–10× greater snap resistance** than vertical printing or low-wall infill.

- **Material:** **PETG** (e.g., Bambu PETG HF / PETG Basic — best overall; flexes instead of snapping) or **PLA Tough / PLA+** (or ABS/ASA). *Avoid PLA Basic/Matte/Silk and `-CF`/`-GF` filaments for load/fire testing.*
- **Nozzle:** `0.4 mm`
- **Layer height:** `0.12 mm` High Quality (or `0.16 mm` Optimal) for crisp roundness and a clean `90°` catch step
- **Wall generator:** **Arachne** (handles the `2.50 mm` neck cleanly with solid perimeter paths)
- **Wall loops:** **`6`** (forces **100% solid longitudinal perimeters** through the entire shaft, tail, and catch neck—no diagonal infill weak spots)
- **Sparse infill:** `100%` (or `25%` Gyroid if you want the dome lighter; the shaft/neck is already 100% solid with 6 walls)
- **Seam position:** `Aligned` (place on the top or side away from the bottom flat)
- **Brim:** `Outer brim only` (`3–5 mm`, `0.15 mm` gap) recommended for `fit_test_*` and `full_split_halves` to keep the slim tail tips firmly anchored
- **Supports:**
  - `fit_test_pack`, `fit_test_single`, `full_split_halves`: **OFF** (zero supports needed)
  - `full_exact`: **ON** — `Tree (auto)` or `Normal (snug)`, `Top Z distance: 0.16–0.20 mm`; lightly deburr the underside with 220-grit sandpaper before loading

---

## Fit-Testing & Troubleshooting Cheat Sheet

1. Print **2 copies** of `exports/robot_dog_dart_fit_test_single.3mf` (or `fit_test_pack.3mf`) in **PETG / PLA+** with **6 wall loops**.
2. **Pre-chamber thumb check:** Firmly flex and pull the tail of one spare dart at the catch groove with your fingers before loading the second copy into the robot dog.
3. Test **barrel slide** (smooth with slight clearance), **latch click/hold** (stays seated under spring tension), and **firing release** (fires cleanly).
4. Adjust parameters permanently at the top of [`cad/robot_dog_dart.scad`](cad/robot_dog_dart.scad) or pass quick overrides via `-D`:
   - **Dart won't slide into barrel:** Decrease `shaft_d` & `tail_d` by `0.10–0.15 mm`.
   - **Slides in but won't click/latch:** Try shifting `tail_len` by `±0.5 mm`, widening `groove_len` to `3.2 mm`, or reducing `groove_d` to `2.35 mm` for a deeper catch pocket.
   - **Latches but slips out prematurely:** Check that the `90°` catch lip has no burr, reduce `groove_d` to `2.35 mm`, or set `catch_outer_chamfer=0.05`.
   - **Won't release / jams on fire:** Slightly increase `groove_d` (`2.60 mm`) or reduce `shaft_d` by `0.10 mm`.
