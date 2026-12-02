#!/bin/sh
# Build the firmware as a UF2 file for the nice!nano, Badger'd nRFnano and other nRF52840
# boards that run the Adafruit nRF52 UF2 bootloader with S140 6.1.1.
#
#   tools/build-nicenano-uf2.sh            build with a local nRF Connect SDK (west on PATH)
#   tools/build-nicenano-uf2.sh --docker   build in Nordic's toolchain image
#
# Output: firmware/build-nicenano/zephyr/zephyr.uf2. Double-tap reset on the board and copy
# the file onto the NICENANO drive.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NCS_VERSION=v3.4.2
BOARD=adafruit_feather_nrf52840/nrf52840/uf2
BUILD_ARGS="-b $BOARD -p always --no-sysbuild"
EXTRA="-DEXTRA_DTC_OVERLAY_FILE=nice_nano.overlay -DEXTRA_CONF_FILE=nice_nano.conf"

if [ "${1:-}" = "--docker" ]; then
  # The SDK checkout lives in a named volume so later builds skip the download.
  docker volume create "ncs-$NCS_VERSION" >/dev/null
  # The image's entrypoint is "bash -c", so the script goes in as a single argument.
  docker run --rm --platform linux/amd64 \
    -v "ncs-$NCS_VERSION:/ncs" -v "$ROOT:/src" \
    "ghcr.io/nrfconnect/sdk-nrf-toolchain:$NCS_VERSION" "
      set -e
      cd /ncs
      [ -d .west ] || west init -m https://github.com/nrfconnect/sdk-nrf --mr $NCS_VERSION
      [ -d zephyr ] || west update --narrow -o=--depth=1
      export ZEPHYR_BASE=/ncs/zephyr
      cd /src/firmware
      west build $BUILD_ARGS -d build-nicenano -- $EXTRA"
else
  cd "$ROOT/firmware"
  west build $BUILD_ARGS -d build-nicenano -- $EXTRA
fi

echo "firmware/build-nicenano/zephyr/zephyr.uf2"
