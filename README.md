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
| `robot_dog_dart_fit_test_pack` | **3-dart tolerance plate** (`3.95`, `4.10`, `4.25 mm` shaft OD) with `0.35 mm` flat bed contact and engraved collar size labels | **None** | **Start here!** ~12 min print (~4.7 g) to dial in barrel & latch fit |
| `robot_dog_dart_fit_test_single` | Single support-free horizontal dart at nominal `4.15 mm` shaft OD | **None** | Quick single-dart test (~1.6 g) after tuning parameters |
| `robot_dog_dart_full_split_halves` | Exact 1:1 round OEM dart split cleanly lengthwise into two halves lying flat on the plate | **None** | Smoothest round barrel surface + max lengthwise strength (dab of CA glue) |
| `robot_dog_dart_full_exact` | Exact 1:1 round single-piece OEM dart lying horizontally | **Tree (Auto) or Snug** | True 1-piece round print with full lengthwise catch-neck strength |

---

## Measured Reference Dimensions (Nominal)

Calibrated directly from millimeter tape-measure photos with elevation parallax correction:

| Feature | Nominal (mm) | Notes |
|---|---|---|
| **Overall length** | `71.2` | Tail tip to mushroom dome apex |
| **Tail & main shaft OD** | `4.15` | Test pack spans `3.95 / 4.10 / 4.25 mm` |
| **Tail length** | `13.0` | Hemispherical end (`R = 2.075 mm`) to sharp 90° catch lip |
| **Catch groove OD** | `2.30` | Engaging neck for the internal spring latch/sear |
| **Catch groove flat length** | `2.70` | Includes `0.20 mm` inner root fillet for snap-stress relief |
| **Groove-to-shaft ramp length** | `2.40` | Smooth conical transition (~21°) up to main shaft |
| **Exposed straight shaft length** | `34.5` | Ramp end to front collar (`52.6 mm` total from tail tip) |
| **Front collar OD × length** | `6.00 × 10.5` | Matches OEM red sleeve section |
| **Mushroom dome OD × length** | `11.2 × 8.1` | Semi-ellipsoidal nose bumper (`63.1 mm` stop face from tail tip) |

---

## Recommended Bambu Studio Settings (Bambu Lab P2S)

**Critical strength rule:** Always print the darts **horizontally** (as already oriented in the exported files). The catch groove is only `2.3 mm` thick — printing horizontally runs continuous extruded strands lengthwise through the neck for **5–10× greater snap resistance** than vertical printing.

- **Material:** **PETG** or **PLA+** (regular PLA works fine for initial fit testing; PETG / PLA+ resists snapping at the `2.3 mm` neck much better during repeated loading/firing).
- **Nozzle:** `0.4 mm`
- **Layer height:** `0.12 mm` High Quality (or `0.16 mm` Optimal) for crisp roundness and a clean `90°` catch step
- **Wall generator:** **Arachne** (handles the `2.3 mm` neck cleanly with solid perimeter paths)
- **Wall loops:** `5` (effectively **100% solid** through the entire shaft and catch neck)
- **Sparse infill:** `100%` (or `25%` Gyroid if you want the dome lighter; the shaft/neck is already solid with 5 walls)
- **Seam position:** `Aligned` (place on the top or side away from the bottom flat)
- **Brim:** `Outer brim only` (`3–5 mm`, `0.15 mm` gap) recommended for `fit_test_pack` and `full_split_halves` to keep the slim tail tips firmly anchored
- **Supports:**
  - `fit_test_pack`, `fit_test_single`, `full_split_halves`: **OFF** (zero supports needed)
  - `full_exact`: **ON** — `Tree (auto)` or `Normal (snug)`, `Top Z distance: 0.16–0.20 mm`; lightly deburr the underside with 220-grit sandpaper before loading

---

## Fit-Testing & Troubleshooting Cheat Sheet

After printing `exports/robot_dog_dart_fit_test_pack.3mf`:

1. Test **`3.95`**, **`4.10`**, and **`4.25`** in the robot dog's launcher barrel.
2. Check **barrel slide** (smooth with slight clearance), **latch click/hold** (stays seated under spring tension), and **firing release** (fires cleanly).
3. Adjust parameters permanently at the top of [`cad/robot_dog_dart.scad`](cad/robot_dog_dart.scad) or pass quick overrides via `-D`:
   - **Dart won't slide into barrel:** Decrease `shaft_d` & `tail_d` by `0.10–0.15 mm`.
   - **Slides in but won't click/latch:** Try shifting `tail_len` by `±0.5 mm`, widening `groove_len` to `3.2 mm`, or reducing `groove_d` to `2.10 mm` for a deeper catch pocket.
   - **Latches but slips out prematurely:** Check that the `90°` catch lip has no burr, reduce `groove_d` to `2.15 mm`, or set `catch_outer_chamfer=0.05`.
   - **Won't release / jams on fire:** Slightly increase `groove_d` (`2.45 mm`) or reduce `shaft_d` by `0.10 mm`.
