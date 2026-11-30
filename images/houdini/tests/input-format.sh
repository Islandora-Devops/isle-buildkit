#!/usr/bin/env bash
set -euo pipefail

cmd="$(dirname "$0")/../rootfs/app/cmd.sh"
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

vips black "$workdir/source.v" 64 64 --bands 3
for format in jpg tiff jp2; do
  vips copy "$workdir/source.v" "$workdir/input.$format"
  # The declared TIFF source must not override the detected loader.
  bash "$cmd" tiff tiff < "$workdir/input.$format" > "$workdir/output.tiff"
  compression=$(vipsheader -f compression "$workdir/output.tiff")
  if [ "$format" = jp2 ]; then
    [ "$compression" = lzw ]
  else
    [ "$compression" = jpeg ]
  fi
done

bash "$cmd" jpg png < "$(dirname "$0")/IntegrationTests/fixtures/test.pdf" > "$workdir/output.png"
[ "$(vipsheader -f vips-loader "$workdir/output.png")" = pngload ]
