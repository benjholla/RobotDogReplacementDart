# RobotDogReplacementDart

Parametric 3D-printable replacement dart for the **Tueesn Robot Dog** (Amazon: `https://a.co/d/0aoOUzxz`), designed and verified for FDM 3D printing on a **Bambu Lab P2S** (0.4 mm nozzle).

- **Phase 1 (Verified Working):** Single-material `full_exact` printed horizontally in **PETG** (6 walls, `0.12 mm` layers, Snug supports at `0.20 mm` Top Z) fits smoothly, latches at all angles, and test-fires cleanly.
- **Phase 2 (2-Material Soft Tip):** Rigid **PETG** shaft (`2pc_shaft`) with dual retention barbs + soft **TPU 90A** slip-on mushroom tip (`2pc_tip`, printed upright with **zero supports** and an internal air-cushion chamber for kid-safe play).

---

## Visual Verification

### 2-Piece Assembly Cross-Section (PETG Shaft + Soft TPU 90A Tip)
![2-Piece Assembly Cross-Section](renders/two_piece_assembly.png)

### 1:1 Overlay Against Calibrated Reference Photo
![CAD Profile Overlay](renders/photo_overlay_verification.png)

### Nominal Dimensions (v2 Verified)
![Dimensioned Side Profile](renders/dimensioned_profile.png)

### 1-Piece Printable Variants
![Printable Variants Preview](renders/variants_preview.png)

### Interactive Catch & Release Mechanism Diagnostic
- **Live interactive demo:** https://ben-holland.com/RobotDogReplacementDart/diagnostics/catch_mechanism.html
- **Local offline file:** [`diagnostics/catch_mechanism.html`](diagnostics/catch_mechanism.html) (zero external dependencies)

Interactive cutaway and end-on cross-section of the spring-loaded sear catch, trigger release, and why flat-bottomed test prints slip when rotated to `0°`.

---

## Quick Start: Build the 3D Models (Docker)

Generated `.3mf` and `.stl` meshes are gitignored so the repository stays lean and reproducible. Build all models locally with Docker (no local OpenSCAD or Python install required):

### macOS / Linux / Git Bash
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
# Build only the 2-piece PETG shaft + standalone TPU 90A tip
./build.sh --part 2pc_shaft --part 2pc_tip

# Build only the standalone TPU 90A tip (e.g., if tweaking bore fit)
./build.sh --part 2pc_tip -D tip_bore_clearance=0.00

# Build only the verified 1-piece PETG dart
./build.sh --part full_exact

# Also regenerate dimension/3D/cutaway PNGs in renders/
./build.sh --render

# Force rebuilding the Docker image after pulling script updates
./build.sh --rebuild-image
```

*(Prefer a GUI? Open [`cad/robot_dog_dart.scad`](cad/robot_dog_dart.scad) directly in OpenSCAD and use the Customizer panel, or run `./scripts/build_models.sh` natively if OpenSCAD is installed.)*

---

## Generated Output Files (`exports/`)

Running `./build.sh` or `build.bat` generates standalone `.3mf` and Binary `.stl` files for every variant:

### 2-Piece Soft-Tip Model (PETG + TPU 90A)
| File (`.3mf` & Binary `.stl`) | Material & Orientation | Supports Needed? | Notes |
|---|---|---|---|
| `robot_dog_dart_2pc_shaft` | **PETG**, horizontal (360° round) | **Snug (`0.20 mm` Top Z)** | Proven v2 shaft & catch groove + dual `Ø4.00 mm` retention barbs and `52.2 mm` stop shoulder (~`0.95 g`) |
| `robot_dog_dart_2pc_tip` | **TPU 90A**, upright (collar down) | **None** | **Recommended TPU-only tip!** `45°` support-free underside flare, matching barb pockets, and `Ø4.5 mm` internal air-cushion cavity (~`0.65 g`) |
| `robot_dog_dart_2pc_tip_exact` | **TPU 90A**, upright (collar down) | Small support ring under dome | Exact OEM `90°` flat dome underside with the same internal barb pockets & cushion cavity |

### 1-Piece Models (Single Material)
| File (`.3mf` & Binary `.stl`) | Supports Needed? | Notes |
|---|---|---|
| `robot_dog_dart_full_exact` | **Snug (`0.20 mm` Top Z)** | **Verified working & test-fired in PETG!** Exact 1:1 round 1-piece dart |
| `robot_dog_dart_full_split_halves` | **None** | Exact 1:1 round dart split lengthwise into two flat halves (dab of CA glue) |
| `robot_dog_dart_fit_test_single` | **None** | Flat-bottomed single barrel-slide test dart (`4.25 mm`) |
| `robot_dog_dart_fit_test_pack` | **None** | 3-dart tolerance plate (`4.15`, `4.25`, `4.35 mm`) |

---

## Verified Dimensions (v2 Calibrated)

| Feature | Nominal (mm) | Notes |
|---|---|---|
| **Overall assembled length** | `70.8` | Identical for both 1-piece and assembled 2-piece darts |
| **Tail & main shaft OD** | `4.25` | Verified smooth barrel slide & catch hold |
| **Tail length** | `12.6` | Hemispherical end (`R = 2.125 mm`) to sharp `90°` catch lip |
| **Catch groove OD × length** | `2.50 × 2.70` | `0.35 mm` inner root fillet; verified sturdy in PETG |
| **Groove-to-shaft ramp** | `2.20` | Smooth conical transition up to main shaft |
| **Exposed straight shaft** | `34.7` | Ramp end to collar stop shoulder (`52.2 mm` from tail tip) |
| **2-piece stem & barbs** | `Ø3.40` core / `Ø4.00` barbs × `11.0` | Interlocks into `Ø3.35` / `Ø3.95 mm` TPU pockets (`-0.05 mm` snug fit) |
| **Front collar OD × length** | `6.00 × 10.5` | `1.03–1.33 mm` TPU collar wall thickness (3 solid TPU walls) |
| **Mushroom dome OD × length** | `11.2 × 8.1` | `Ø4.5 mm` support-free `45°` internal air-cushion chamber |

---

## Recommended Bambu Studio Settings (Bambu Lab P2S)

> **Full per-model advanced settings & exact Bambu Studio menu paths:** See **[`PRINTING.md`](PRINTING.md)** for the complete 7-model matrix (including `On build plate only` for `2pc_tip_exact`, Textured PEI release for TPU 90A, `Elephant foot compensation`, `Avoid crossing walls`, and optional AMS PLA support-interface settings).

### 1. Rigid Shafts (`2pc_shaft` or 1-piece `full_exact`) — PETG
- **Material:** **PETG** (e.g., Bambu PETG HF / PETG Basic — verified working; PLA Tough / PLA+ or ABS/ASA also work; avoid PLA Basic/Matte/Silk and `-CF`/`-GF`)
- **Orientation:** **Horizontal** (as exported—critical so strands run lengthwise through the `2.50 mm` catch neck)
- **Layer height:** `0.12 mm High Quality` (0.4 mm nozzle)
- **Wall generator:** `Arachne`
- **Wall loops:** **`6`** (forces 100% solid longitudinal perimeters through shaft, catch neck, and barbs)
- **Supports:** **ON** → `Normal (auto)` / **`Snug`** (or `Tree Slim`), **`Top Z distance: 0.20 mm`**, `Top interface layers: 2`, `Top interface spacing: 0.25–0.30 mm`, `XY distance: 0.35 mm`

### 2. Soft Mushroom Tip (`2pc_tip`) — Pink TPU 90A
- **Feed path:** Load **TPU 90A on the external spool** (do **not** run 90A through a standard AMS) and dry the spool first if stringy.
- **Orientation:** **Upright, collar down** (as exported — `Z = 0` at collar base)
- **Supports:** **OFF** (`2pc_tip` has a `45°` underside flare and `45°` internal cavity ceiling—100% support-free!)
- **Layer height:** `0.16 mm` (or `0.12 mm` for an even smoother dome)
- **Wall generator:** `Arachne`
- **Wall loops:** **`2` or `3`** (`2` walls = extra squishy dome; `3` walls = firmer collar grip while still bouncy)
- **Sparse infill:** **`10–15% Gyroid`** (keeps the dome soft and compressible)
- **Brim:** `Outer brim only` (`3 mm`, `0.15 mm` gap) optional if your textured PEI plate needs extra grip on the `Ø6.0 mm` base
- **Batching multiple tips:** Clone `robot_dog_dart_2pc_tip.3mf` in Bambu Studio and set **`Others → Special mode → Print sequence: By object`** so the nozzle never travels between tips—virtually eliminating TPU stringing!

### Assembling the 2-Piece Dart
1. Deburr the `2pc_shaft` underside lightly if needed.
2. Push the `2pc_tip` firmly onto the dual-barbed PETG stem until the collar seats flush against the `52.2 mm` shoulder (you'll feel both barbs click into the internal TPU pockets).
3. *(Tip: a tiny drop of rubbing alcohol or soapy water inside the TPU bore makes it glide on effortlessly, then evaporates dry for a rock-solid grip. If you want it slightly looser or tighter, rebuild with `-D tip_bore_clearance=0.05` or `-D tip_bore_clearance=-0.10`.)*
