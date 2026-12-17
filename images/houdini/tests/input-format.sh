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

# JPEG tiles need 8-bit sRGB: CMYK, 16-bit and alpha inputs are normalized.
vips colourspace "$workdir/source.v" "$workdir/cmyk.v" cmyk
vips copy "$workdir/cmyk.v" "$workdir/cmyk.tiff"
vips colourspace "$workdir/source.v" "$workdir/rgb16.v" rgb16
vips copy "$workdir/rgb16.v" "$workdir/rgb16.png"
vips bandjoin_const "$workdir/source.v" "$workdir/alpha.v" 128
vips copy "$workdir/alpha.v" "$workdir/alpha.png"
for input in cmyk.tiff rgb16.png alpha.png; do
  bash "$cmd" tiff tiff < "$workdir/$input" > "$workdir/output.tiff"
  [ "$(vipsheader -f bands "$workdir/output.tiff")" = 3 ]
  [[ "$(vipsheader -f interpretation "$workdir/output.tiff")" = *_sRGB* ]]
done

# When libvips fails, ImageMagick converts the image instead.
mkdir "$workdir/bin"
# shellcheck disable=SC2016 # the stub expands $1 and $@, not this shell
printf '#!/bin/sh\n[ "$1" = tiffsave ] && { echo "libvips diagnostic"; exit 1; }\nexec %s "$@"\n' "$(command -v vips)" > "$workdir/bin/vips"
chmod +x "$workdir/bin/vips"
PATH="$workdir/bin:$PATH" bash "$cmd" jpg tiff < "$workdir/input.jpg" > "$workdir/output.tiff"
identify "$workdir/output.tiff" > /dev/null
[ "$(od -An -tx1 -N4 "$workdir/output.tiff" | tr -d ' \n')" != 6c696276 ]

# Auto-orient must reach ImageMagick without contaminating the image stream.
printf '#!/bin/sh\necho "ImageMagick diagnostic"\nexec %s "$@"\n' "$(command -v magick)" > "$workdir/bin/magick"
chmod +x "$workdir/bin/magick"
PATH="$workdir/bin:$PATH" bash "$cmd" tiff jpg -auto-orient < "$workdir/input.tiff" > "$workdir/output.jpg"
[ "$(od -An -tx1 -N2 "$workdir/output.jpg" | tr -d ' \n')" = ffd8 ]
identify "$workdir/output.jpg" > /dev/null
