#!/bin/bash
# Runs one phase of rattle/bootstrap.sh, so each fits in a 6h GitHub job.
# Phase 1: stages 0+1. Phase 2: stage 2. Phase 3: stage 3 (dev compiler; stages 4-5 skipped).
set -euo pipefail
phase=$1
cd "$(dirname "$0")/../rattle"
source bootstrap/steps.sh
export ANTT_CACHE_DIR=$PWD/build/stage1/antt-cache
case $phase in
  1)
    rm -rf build; mkdir -p build/stage{1..3}
    echo "Stage 0"; build_antt; generate_sources; bootstrap/mounts/generate.sh
    echo "Stage 1"; compile_with_antt build/stage1/bootstrap ;;
  2)
    generate_sources; bootstrap/mounts/generate.sh
    echo "Stage 2"; compile_with_prover build/stage1/bootstrap build/stage2
    build_image; link build/stage1/bootstrap build/stage2 rattle --image $image ;;
  3)
    echo "Stage 3"; optimize build/stage2/rattle build/stage3
    link build/stage2/rattle build/stage3 rattle --image $image
    install build/stage3/rattle build/rattle; sha256sum build/rattle ;;
esac
