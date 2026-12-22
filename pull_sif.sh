#!/usr/bin/env bash
# Convert the published OCI image (built by GitHub Actions) to an Apptainer SIF.
# The image is ghcr.io/hyphaltip/deepkoala_container:<VERSION>.
# To build from deepkoala.def instead, run: apptainer build --fakeroot deepkoala-<VERSION>.sif deepkoala.def
# Usage: ./pull_sif.sh [dest-path]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(tr -d '[:space:]' < "$HERE/VERSION")"
DEST="${1:-$HERE/deepkoala-${VERSION}.sif}"
module load apptainer 2>/dev/null || true
export APPTAINER_CACHEDIR="${APPTAINER_CACHEDIR:-${SCRATCH:-/tmp}/apptainer_cache}"
export APPTAINER_TMPDIR="${APPTAINER_TMPDIR:-${SCRATCH:-/tmp}/apptainer_tmp}"
mkdir -p "$APPTAINER_CACHEDIR" "$APPTAINER_TMPDIR"
apptainer pull -F "$DEST" "docker://ghcr.io/hyphaltip/deepkoala_container:${VERSION}"
