#!/usr/bin/env bash
set -euo pipefail

cmd="$(dirname "$0")/../rootfs/app/cmd.sh"
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

vips black "$workdir/source.v" 1024 1024 --bands 3
for format in jpg tiff jp2; do
  vips copy "$workdir/source.v" "$workdir/input.$format"
  # The declared TIFF source must not override the detected loader.
  bash "$cmd" tiff tiff < "$workdir/input.$format" > "$workdir/output.tiff"
  [ "$(vipsheader -f vips-loader "$workdir/output.tiff")" = tiffload ]
done

bash "$cmd" jpg png < "$(dirname "$0")/IntegrationTests/fixtures/test.pdf" > "$workdir/output.png"
[ "$(vipsheader -f vips-loader "$workdir/output.png")" = pngload ]
