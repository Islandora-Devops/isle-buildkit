#!/usr/bin/env bash

set -eou pipefail

# shellcheck disable=SC1091
source /usr/local/share/isle/utilities.sh

# The URL of the houdini service
URL="http://localhost:8080"

# Wait for Houdini service to be ready
wait_20x "$URL/healthcheck"

# Install file utility for checking file type, tiffinfo for TIFF structure
apk update && apk add file tiff-tools

# Test: Generate PNG thumbnail from PDF served by nginx
echo "Testing PNG thumbnail generation from PDF..."

curl -s -o image.png \
    --header "Accept: image/png" \
    --header "Content-Type: application/pdf" \
    --header "Apix-Ldp-Resource: http://nginx/test.pdf" \
    "$URL"

if grep -q PNG <<<"$(file image.png)"; then
    echo "✓ PNG thumbnail created from PDF"
else
    echo "✗ Failed to create PNG thumbnail"
    file image.png
    exit 1
fi

rm image.png

# TIFF derivatives are served by Cantaloupe, which needs a tiled pyramid with
# JPEG tiles for fast random tile access on large images. Every TIFF Houdini
# returns must have that structure, whichever converter produced it.
assert_pyramidal_tiff() {
    local file="$1" label="$2" info levels
    info=$(tiffinfo "$file")
    levels=$(grep -c '^TIFF Directory' <<<"$info")
    if [ "$levels" -ge 2 ] &&
        [ "$(grep -c 'Tile Width: 512 Tile Length: 512' <<<"$info")" = "$levels" ] &&
        [ "$(grep -c 'Compression Scheme: JPEG' <<<"$info")" = "$levels" ]; then
        echo "✓ $label: tiled pyramidal TIFF, $levels levels"
    else
        echo "✗ $label: not a tiled pyramidal JPEG TIFF"
        echo "$info"
        exit 1
    fi
}

echo "Testing pyramidal TIFF generation from JPEG..."
curl -s -o image.tiff \
    --header "Accept: image/tiff" \
    --header "Content-Type: image/jpeg" \
    --header "Apix-Ldp-Resource: http://nginx/test.jpg" \
    "$URL"
assert_pyramidal_tiff image.tiff "libvips"

# Force libvips to fail so the ImageMagick fallback writes the TIFF.
echo "Testing pyramidal TIFF generation through the ImageMagick fallback..."
mkdir -p /tmp/no-tiffsave
# shellcheck disable=SC2016 # the stub expands $1 and $@, not this shell
printf '#!/bin/sh\n[ "$1" = tiffsave ] && exit 1\nexec %s "$@"\n' "$(command -v vips)" > /tmp/no-tiffsave/vips
chmod +x /tmp/no-tiffsave/vips
curl -s http://nginx/test.jpg |
    PATH="/tmp/no-tiffsave:$PATH" /app/cmd.sh jpg tiff > image.tiff
assert_pyramidal_tiff image.tiff "ImageMagick fallback"

# Clean up
rm image.tiff
rm -r /tmp/no-tiffsave

echo "All tests passed!"
exit 0
