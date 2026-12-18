#!/bin/sh
# SPDX-License-Identifier: MIT
# Run from a clean Linux checkout. The pinned image contains the ORFS tools and PDK.
set -eu
if [ "${1-}" = "--inside" ]; then
  test -e /OpenROAD-flow-scripts/flow/Makefile
  cd /OpenROAD-flow-scripts/flow
  make DESIGN_CONFIG=/work/rtl-to-gds/config.mk NUM_CORES=4 WORK_HOME=/work/blit finish
  cd /work/blit
  printf '%s\n' 'read_db results/sky130hd/blink/base/2_1_floorplan.odb' 'write_def floorplan.def' > read.tcl
  /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -no_init -exit read.tcl
  python3 /work/rtl-to-gds/capture.py /work/blit > /work/flow.json
  exit 0
fi
cd "$(dirname "$0")/../.."
dir=$(mktemp -d "${TMPDIR:-/tmp}/blit-flow.XXXXXXXX")
echo "Evidence directory: $dir"
mkdir "$dir/blink" "$dir/rtl-to-gds"
cp examples/blink/blink.v "$dir/blink/"
cp examples/rtl-to-gds/*.* "$dir/rtl-to-gds/"
image=openroad/orfs@sha256:335d2afe99f06a211f4b91f9acafdf994e2b19f3fd016c179202076c6a8e3970
docker run --rm --platform linux/amd64 --network none --user "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$dir:/work" --entrypoint /bin/sh "$image" /work/rtl-to-gds/run.sh --inside
echo "Snapshot: $dir/flow.json"
