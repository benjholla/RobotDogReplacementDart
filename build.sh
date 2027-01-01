#!/usr/bin/env bash
# Dockerized build wrapper for macOS, Linux, and Windows Git Bash / WSL
# Builds all Bambu-ready .3mf and Binary .stl dart models into exports/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="robot-dog-dart-builder:latest"

REBUILD_IMAGE=0
FORWARD_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --rebuild-image)
      REBUILD_IMAGE=1
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./build.sh [wrapper options] [build options] [-D param=value ...]

Builds 3D-printable .3mf and Binary .stl dart models into exports/ using Docker.

Wrapper options:
  --rebuild-image   Force rebuilding the Docker builder image
  -h, --help        Show this help message

Build options (forwarded to scripts/build_models.sh inside Docker):
  --part <name>     Build only one variant (2pc_shaft, 2pc_tip, 2pc_tip_exact,
                    full_exact, full_split_halves, fit_test_single, fit_test_pack)
  --render          Also regenerate PNG plots in renders/
  --no-verify       Skip watertight/manifold STL verification
  -D key=value      Override any parameter in cad/robot_dog_dart.scad

Examples:
  ./build.sh
  ./build.sh --part 2pc_shaft --part 2pc_tip
  ./build.sh --part 2pc_tip -D tip_bore_clearance=0.00
  ./build.sh --render
EOF
      exit 0
      ;;
    *)
      FORWARD_ARGS+=("$arg")
      ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is not installed or not on PATH." >&2
  echo "Install Docker Desktop (or run ./scripts/build_models.sh directly if OpenSCAD is installed)." >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "Error: Docker daemon is not running. Please start Docker and try again." >&2
  exit 1
fi

# Prevent Git Bash / MSYS2 on Windows from rewriting "/work" into a Windows path
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL="*"

# Translate host mount path cleanly on Git Bash / MSYS2 / Cygwin
MOUNT_DIR="$SCRIPT_DIR"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v cygpath >/dev/null 2>&1; then
      MOUNT_DIR="$(cygpath -w "$SCRIPT_DIR")"
    fi
    ;;
esac

if [[ "$REBUILD_IMAGE" -eq 1 ]] || ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
  echo "==> Building Docker image $IMAGE_NAME..."
  docker build -t "$IMAGE_NAME" "$MOUNT_DIR"
fi

# Run as current UID:GID on Linux so generated files in exports/ are owned by the host user
USER_FLAGS=()
if [[ "$(uname -s)" == "Linux" ]]; then
  USER_FLAGS=(-u "$(id -u):$(id -g)")
fi

mkdir -p "$SCRIPT_DIR/exports"

echo "==> Running containerized CAD build..."
docker run --rm \
  "${USER_FLAGS[@]}" \
  -v "$MOUNT_DIR:/work" \
  "$IMAGE_NAME" \
  "${FORWARD_ARGS[@]}"
