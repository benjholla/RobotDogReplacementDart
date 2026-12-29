#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCAD_FILE="$ROOT_DIR/cad/robot_dog_dart.scad"
OUT_DIR="$ROOT_DIR/exports"

ALL_PARTS=(
  "fit_test_pack"
  "fit_test_single"
  "full_exact"
  "full_split_halves"
)

SELECTED_PARTS=()
EXTRA_SCAD_ARGS=()
DO_RENDER=0
DO_VERIFY=1

usage() {
  cat <<'EOF'
Usage: build_models.sh [options] [-D param=value ...]

Exports Bambu-ready .3mf and compact Binary .stl models into exports/.

Options:
  --part <name>     Build only one variant (repeatable). Choices:
                      fit_test_pack, fit_test_single, full_exact, full_split_halves
  --render          Also regenerate PNG preview/dimension plots in renders/
  --no-verify       Skip watertight/manifold STL verification
  -D key=value      Override any OpenSCAD parameter in cad/robot_dog_dart.scad
                    (e.g., -D shaft_d=4.10 -D groove_d=2.20)
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --part)
      [[ $# -ge 2 ]] || { echo "Error: --part requires a value" >&2; exit 1; }
      SELECTED_PARTS+=("$2")
      shift 2
      ;;
    --render)
      DO_RENDER=1
      shift
      ;;
    --no-verify)
      DO_VERIFY=0
      shift
      ;;
    -D)
      [[ $# -ge 2 ]] || { echo "Error: -D requires key=value" >&2; exit 1; }
      EXTRA_SCAD_ARGS+=("-D" "$2")
      shift 2
      ;;
    -D*)
      EXTRA_SCAD_ARGS+=("$1")
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ ${#SELECTED_PARTS[@]} -eq 0 ]]; then
  PARTS=("${ALL_PARTS[@]}")
else
  PARTS=("${SELECTED_PARTS[@]}")
fi

mkdir -p "$OUT_DIR"

ascii_to_binary_stl() {
  python3 - "$1" <<'PY'
import sys, struct, os

path = sys.argv[1]
with open(path, "rb") as f:
    raw = f.read()

# If already binary STL, skip
if len(raw) >= 84:
    n_tri = struct.unpack("<I", raw[80:84])[0]
    if len(raw) == 84 + n_tri * 50:
        sys.exit(0)

tris = []
normal = (0.0, 0.0, 0.0)
verts = []
for line in raw.decode("utf-8", errors="ignore").splitlines():
    s = line.strip()
    if s.startswith("facet normal "):
        p = s.split()
        normal = (float(p[2]), float(p[3]), float(p[4]))
        verts = []
    elif s.startswith("vertex "):
        p = s.split()
        verts.append((float(p[1]), float(p[2]), float(p[3])))
    elif s.startswith("endfacet") and len(verts) == 3:
        tris.append((normal, verts[0], verts[1], verts[2]))

header = b"Binary STL - Tueesn Robot Dog Replacement Dart".ljust(80, b"\x00")[:80]
tmp = path + ".bin.tmp"
with open(tmp, "wb") as f:
    f.write(header)
    f.write(struct.pack("<I", len(tris)))
    pack = struct.Struct("<12fH").pack
    for n, v0, v1, v2 in tris:
        f.write(pack(n[0], n[1], n[2], v0[0], v0[1], v0[2], v1[0], v1[1], v1[2], v2[0], v2[1], v2[2], 0))
os.replace(tmp, path)
PY
}

for p in "${PARTS[@]}"; do
  echo "==> Exporting $p (.3mf + Binary .stl)..."
  stl_out="$OUT_DIR/robot_dog_dart_${p}.stl"
  tmf_out="$OUT_DIR/robot_dog_dart_${p}.3mf"
  openscad -q -D "part=\"$p\"" "${EXTRA_SCAD_ARGS[@]}" -o "$stl_out" "$SCAD_FILE"
  ascii_to_binary_stl "$stl_out"
  openscad -q -D "part=\"$p\"" "${EXTRA_SCAD_ARGS[@]}" -o "$tmf_out" "$SCAD_FILE"
done

echo ""
echo "==> Generated models in exports/:"
ls -lh "$OUT_DIR"

if [[ "$DO_VERIFY" -eq 1 || "$DO_RENDER" -eq 1 ]]; then
  echo ""
  PY_BIN="python3"
  if ! "$PY_BIN" -c "import numpy" >/dev/null 2>&1 && [[ -x /usr/bin/python3 ]]; then
    PY_BIN="/usr/bin/python3"
  fi
  if [[ "$DO_RENDER" -eq 1 ]]; then
    "$PY_BIN" "$ROOT_DIR/scripts/verify_and_render.py"
  else
    "$PY_BIN" "$ROOT_DIR/scripts/verify_and_render.py" --verify-only
  fi
fi
