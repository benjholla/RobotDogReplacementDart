# Bambu Studio Advanced Print Guide (Bambu Lab P2S, 0.4 mm Nozzle)

Complete per-model print settings, exact Bambu Studio UI locations, and material-specific notes for every exported variant in `exports/`.

> **First step in Bambu Studio:** Switch the **Advanced** toggle **ON** at the top of the left **Process** panel so settings like `Wall generator`, `Top Z distance`, `On build plate only`, and `Print sequence` are visible. *(Shortcut: click the magnifying-glass search icon at the top of the Process panel to jump directly to any setting.)*

---

## 1. Per-Model Quick Reference Matrix

| Model (`exports/robot_dog_dart_*.3mf`) | Material | Orientation | Layer Height | Wall Gen / Loops | Infill | Supports | Brim | Status |
|---|---|---|---|---|---|---|---|---|
| **`2pc_shaft`** | PETG *(or PLA Tough / ABS)* | Horizontal (as exported) | `0.12 mm` High Quality | `Arachne` / **`6`** | `100%` | **ON** (`Snug`, `0.20 mm` Top Z) | Optional (`3 mm`) | Phase 2 |
| **`2pc_tip`** *(recommended TPU)* | **TPU 90A** *(external spool)* | Upright, collar down | `0.16 mm` *(or `0.12 mm`)* | `Arachne` / **`2–3`** | `10–15%` Gyroid | **OFF** *(100% support-free)* | Optional (`3 mm`) | Phase 2 |
| **`2pc_tip_exact`** | **TPU 90A** *(external spool)* | Upright, collar down | `0.16 mm` *(or `0.12 mm`)* | `Arachne` / **`2–3`** | `10–15%` Gyroid | **ON** (`Normal`, **`On build plate only`**, `0.24–0.28 mm` Top Z) | Optional (`3 mm`) | Phase 2 |
| **`full_exact`** | **PETG** *(verified)* | Horizontal (as exported) | `0.12 mm` High Quality | `Arachne` / **`6`** | `100%` *(or `25%` Gyroid)* | **ON** (`Snug` or `Tree Slim`, `0.20 mm` Top Z) | Optional (`3 mm`) | **Verified working & test-fired** |
| **`full_split_halves`** | PETG *(or PLA Tough / ABS)* | Flat on split face | `0.12 mm` High Quality | `Arachne` / **`6`** | `100%` | **OFF** | **ON** (`Outer`, `3–5 mm`) | Zero-support fallback (CA glue) |
| **`fit_test_single`** | PETG *(or PLA)* | Horizontal flat-bottom | `0.12 mm` High Quality | `Arachne` / **`6`** | `100%` | **OFF** | **ON** (`Outer`, `3–5 mm`) | Barrel-slide check only *(flat side slips at 0°)* |
| **`fit_test_pack`** | PETG *(or PLA)* | Horizontal flat-bottom | `0.12 mm` High Quality | `Arachne` / **`6`** | `100%` | **OFF** | **ON** (`Outer`, `3–5 mm`) | 3-size barrel-slide tolerance plate |

---

## 2. Exact Bambu Studio UI Paths (Advanced Mode ON)

| Setting | Bambu Studio Path (`Process` panel) |
|---|---|
| **Layer height preset** | Top dropdown → `0.12mm High Quality @BBL P2S` *(or `0.16mm Optimal`)* |
| **Wall generator** | `Quality` → `Wall generator` → `Wall generator` (`Arachne`) |
| **Seam position** | `Quality` → `Seam` → `Seam position` (`Aligned` or `Back`) |
| **Elephant foot compensation** | `Quality` → `Precision` → `Elephant foot compensation` (`0.10–0.15 mm`) |
| **Avoid crossing walls** | `Quality` → `Avoid crossing wall` (`ON` for TPU) |
| **Wall loops** | `Strength` → `Walls` → `Wall loops` (`6` for shafts; `2–3` for TPU tips) |
| **Sparse infill density / pattern** | `Strength` → `Sparse infill` → `Density` & `Pattern` |
| **Enable support / Type / Style** | `Support` → `Support` → `Enable support`, `Type`, `Style` |
| **On build plate only** | `Support` → `Support` → `On build plate only` *(critical for `2pc_tip_exact`!)* |
| **Top Z distance** | `Support` → `Advanced` → `Top Z distance` |
| **Top interface layers & spacing** | `Support` → `Advanced` → `Top interface layers`, `Top interface spacing` |
| **Support/object XY distance** | `Support` → `Advanced` → `Support/object XY distance` |
| **Brim type / width / gap** | `Others` → `Bed adhesion` → `Brim type`, `Brim width`, `Brim-object gap` |
| **Print sequence (By object)** | `Others` → `Special mode` → `Print sequence` (`By object` for multi-tip TPU plates) |

---

## 3. Detailed Per-Model Settings

### A. `robot_dog_dart_2pc_shaft` (2-Piece Rigid Shaft — PETG)
- **Why these settings:** The `2.50 mm` catch neck and `Ø3.40 mm` front mounting stem must have 100% continuous lengthwise filament strands so they never snap during loading or firing. Because there is no `Ø11.2 mm` dome lifting it off the plate, it sits directly on the bed (`63.20 × 4.25 × 4.25 mm`) and prints faster with minimal support.
- **Material:** **PETG** (Bambu PETG HF / PETG Basic recommended; PLA Tough / PLA+ or ABS/ASA also work). *Avoid PLA Basic/Matte/Silk and `-CF`/`-GF` filaments.*
- **Orientation:** **Horizontal** (as exported—never stand vertically).
- **Quality:**
  - Layer height: `0.12 mm` (`0.12mm High Quality`)
  - Wall generator: **`Arachne`**
  - Seam position: **`Aligned`** (rotate/paint seam away from the `90°` catch lip if needed)
- **Strength:**
  - Wall loops: **`6`** *(makes shaft, catch neck, and retention barbs 100% solid lengthwise)*
  - Sparse infill: `100%`
- **Support (PETG-tuned for clean breakaway):**
  - Enable support: **ON**
  - Type / Style: `Normal (auto)` → **`Snug`** *(or `Tree (auto)` → `Tree Slim`)*
  - Top Z distance: **`0.20 mm`** *(critical for PETG—default `0.12 mm` fuses to the shaft)*
  - Top interface layers: `2`
  - Top interface spacing: `0.25–0.30 mm`
  - Support/object XY distance: `0.35 mm`
- **Bed adhesion:** Optional `Outer brim only` (`3 mm`, `0.15 mm` gap) if you want extra hold on the slim tail.

---

### B. `robot_dog_dart_2pc_tip` (2-Piece Soft Tip — Pink TPU 90A, Support-Free)
- **Why these settings:** Designed with a `45°` outer underside flare and a `45°` internal air-cushion roof so **zero supports** are needed inside or out.
- **Material & Hardware Setup:**
  - Load **TPU 90A on the external spool** (do **not** feed 90A through a standard AMS).
  - Dry TPU 90A (`55–65 °C` for 4–8 h) if it has absorbed moisture—wet TPU strings badly inside the small `Ø3.35 mm` bore.
  - **Build plate:** Use a **Textured PEI plate** (or apply a light glue-stick barrier on Smooth PEI—TPU 90A can bond too aggressively to bare Smooth PEI).
  - **Filament profile:** Use Bambu's **Bambu TPU 90A** / **Generic TPU** profile (conservative max volumetric speed `~2.5–3.5 mm³/s`).
- **Orientation:** **Upright, collar down** (as exported, `Z = 0` at collar base).
- **Quality:**
  - Layer height: **`0.16 mm`** *(or `0.12 mm` for an even smoother dome)*
  - Wall generator: **`Arachne`**
  - Seam position: **`Aligned`** or **`Back`**
  - Elephant foot compensation: **`0.12–0.15 mm`** *(keeps the bottom entry chamfer crisp)*
  - Avoid crossing walls: **ON** *(reduces internal bore stringing)*
- **Strength (Squish Tuning):**
  - Wall loops: **`2`** for maximum kid-safe squish, or **`3`** for a slightly firmer collar grip while keeping the hollow dome bouncy
  - Sparse infill: **`10–15%` Gyroid**
- **Support:** **OFF** (100% support-free!).
- **Bed adhesion:** Optional `Outer brim only` (`3 mm`, `0.15 mm` gap) if the `Ø6.0 mm` base needs extra grip.
- **Batching multiple tips:** Clone `robot_dog_dart_2pc_tip.3mf` on the build plate and set **`Others → Special mode → Print sequence: By object`**. Space objects apart so the toolhead clears each finished tip—this eliminates nozzle travel between tips and prevents TPU stringing.

---

### C. `robot_dog_dart_2pc_tip_exact` (2-Piece Soft Tip — TPU 90A, Exact OEM 90° Back)
- Use the **exact same settings as `2pc_tip`**, EXCEPT turn supports ON for the flat `90°` dome shelf:
  - Enable support: **ON**
  - Type / Style: `Normal (auto)` → **`Snug`**
  - **On build plate only:** **ON** *(CRITICAL — prevents Bambu Studio from putting hard-to-remove TPU support inside the `Ø3.35 mm` shaft bore!)*
  - Top Z distance: **`0.24–0.28 mm`** *(TPU bonds strongly to itself; extra Z clearance is needed so the support ring peels cleanly off the underside of the dome)*
  - Top interface spacing: `0.35 mm`

---

### D. `robot_dog_dart_full_exact` (1-Piece Exact OEM Dart — PETG, Verified Working)
- **Verified working & test-fired on Bambu Lab P2S in PETG.**
- **Orientation:** **Horizontal** (as exported—do not stand vertically).
- **Quality:** `0.12 mm High Quality`, Wall generator: **`Arachne`**, Seam position: `Aligned`.
- **Strength:** Wall loops: **`6`**, Sparse infill: `100%` *(or `25%` Gyroid for a slightly lighter dome; the entire shaft and catch neck are already 100% solid with 6 walls)*.
- **Support:**
  - Enable support: **ON**
  - Type / Style: `Normal (auto)` → **`Snug`** *(or `Tree (auto)` → `Tree Slim`)*
  - Top Z distance: **`0.20 mm`**
  - Top interface layers: `2`, Top interface spacing: `0.25–0.30 mm`, XY distance: `0.35 mm`
- **Optional AMS Support-Interface Pro Tip:** If you have **PLA** loaded in an AMS slot alongside **PETG**, set `Support → Filament for Supports → Support/raft interface` to **PLA** and set `Top Z distance = 0.00 mm` for a glass-smooth underside (PLA and PETG don't bond). Increase flushing volume (`600–800 mm³`) so no PLA contaminates the PETG catch neck.

---

### E. `robot_dog_dart_full_split_halves` (1-Piece Lengthwise Split Halves — Zero Supports)
- **Use case:** Ultra-smooth 360° round barrel with zero support marks and every layer of the `2.50 mm` catch groove fused directly on the build plate.
- **Orientation:** Flat on split faces (as exported).
- **Quality:** `0.12 mm High Quality`, Wall generator: **`Arachne`**, Elephant foot compensation: **`0.15 mm`** *(prevents a seam ridge where the two halves mate)*.
- **Strength:** Wall loops: **`6`**, Sparse infill: `100%`.
- **Support:** **OFF**.
- **Bed adhesion:** **`Outer brim only`** (`3–5 mm`, `0.15 mm` gap).
- **Assembly:** Lightly scrape any brim flash, align the two halves, and bond with thin CA (super) glue.

---

### F. `robot_dog_dart_fit_test_single` & `robot_dog_dart_fit_test_pack` (Flat-Bottom Barrel-Slide Tests)
- **Important note:** These variants shave `0.35 mm` off the bottom for fast zero-support printing. They are ideal for verifying **barrel sliding clearance** and **insertion depth**, but the flattened face will slip off the internal sear when rotated to `0°` (see [`diagnostics/catch_mechanism.html`](diagnostics/catch_mechanism.html)). Use **`2pc_shaft` + `2pc_tip`** or **`full_exact`** for final 360° catch/fire darts.
- **Quality / Strength:** `0.12 mm High Quality`, Wall generator: **`Arachne`**, Wall loops: **`6`**.
- **Support:** **OFF**.
- **Bed adhesion:** **`Outer brim only`** (`3–5 mm`, `0.15 mm` gap).

---

## 4. Post-Processing, Assembly & Fit Tuning

### Post-Processing Rigid Shafts (`2pc_shaft` / `full_exact`)
1. Snap off Snug/Tree supports and inspect the underside of the `4.25 mm` shaft and `90°` catch lip.
2. Give any minor support nubs a quick 10-second pass with a hobby knife or 220-grit sandpaper so the shaft slides effortlessly.
3. **Quick safety check:** Flex the tail firmly with your fingers at the `2.50 mm` catch neck before loading into the robot dog.

### Assembling the 2-Piece Dart (`2pc_shaft` + `2pc_tip`)
1. Push the Pink TPU 90A tip straight onto the dual-barbed PETG stem until the collar seats flush against the `52.2 mm` shoulder (you will feel both `Ø4.00 mm` barbs click into the internal TPU pockets).
2. A tiny drop of rubbing alcohol or soapy water inside the TPU bore makes it glide over the barbs effortlessly and evaporates dry for a locked-in grip.

### Quick Parameter Overrides (`-D` via `./build.sh` or `build.bat`)
- **TPU tip too tight on PETG stem:** `./build.sh --part 2pc_tip -D tip_bore_clearance=0.05`
- **TPU tip too loose on PETG stem:** `./build.sh --part 2pc_tip -D tip_bore_clearance=-0.10`
- **Want a firmer solid TPU dome (no internal air cavity):** `./build.sh --part 2pc_tip -D tip_cushion_cavity=false`
- **Shaft slightly tight/loose in barrel:** `./build.sh -D shaft_d=4.20 -D tail_d=4.20` (or `4.30`)
