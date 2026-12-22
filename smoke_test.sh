#!/usr/bin/env bash
# Smoke-test the deepkoala image: version, and KO assignment of test_proteins.faa (Candida
# glabrata CBS138 proteins, FungiDB release 31). Uses the GPU if one is visible, else the CPU.
# Exits non-zero on any failure.
# Usage: ./smoke_test.sh <image> [model_dir] [YYYYMM]
set -euo pipefail
source /etc/profile.d/modules.sh >/dev/null 2>&1 || true
module load apptainer >/dev/null 2>&1 || true
IMG="$(readlink -f "$1")"
[ -e "$IMG" ] || { echo "image not found: $1" >&2; exit 1; }
HERE="$(readlink -f "$(dirname "$0")")"
DB="${2:-/srv/projects/db/deepkoala}"
DATE="${3:-202612}"
VERSION="$(tr -d '[:space:]' < "$HERE/VERSION")"
SCR="${SCRATCH:-/tmp}"
TMP="$(mktemp -d "${SCR}/deepkoala-smoke.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
NV=""
DEV=cpu
if nvidia-smi -L >/dev/null 2>&1; then
    NV="--nv"
    DEV=cuda
fi
RUN="apptainer exec $NV --bind ${SCR}:${SCR},${DB}:/opt/deepkoala/resources,${HERE}:${HERE} $IMG"
echo "== versions =="
$RUN cat /opt/deepkoala/BUILD_VERSION | grep -F "$VERSION"
$RUN python -c "import torch; print('torch', torch.__version__, 'cuda', torch.cuda.is_available())"
echo "== predict on $DEV, model $DATE =="
$RUN deepkoala -i "$HERE/test_proteins.faa" -o "$TMP/out.csv" -d "$DATE" --device "$DEV" --detail 2> "$TMP/err.log" \
    || { tail -20 "$TMP/err.log"; exit 1; }
head -1 "$TMP/out.csv" | grep -qx 'name,predict_label,probability,threshold,annotate'
NSEQ=$(grep -c '^>' "$HERE/test_proteins.faa")
NROW=$(($(wc -l < "$TMP/out.csv") - 1))
NKO=$(grep -c ',\*$' "$TMP/out.csv" || true)
echo "   proteins: $NSEQ  rows: $NROW  KOs above threshold: $NKO"
[ "$NSEQ" -eq "$NROW" ] && [ "$NKO" -gt 0 ] || { echo "unexpected output" >&2; exit 1; }
echo "SMOKE TEST PASSED"
