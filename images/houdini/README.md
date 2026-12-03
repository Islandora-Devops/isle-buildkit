# Houdini

Docker image for [Houdini]. libvips as a microservice, with ImageMagick as a
fallback.

Built from [Islandora-DevOps/isle-buildkit houdini](https://github.com/Islandora-DevOps/isle-buildkit/tree/main/images/houdini)

## Image Derivatives

The command wrapper reads the source image from stdin and writes the converted
image to stdout. It uses libvips defaults that are intended for web service
derivatives. Input format is detected with `vipsheader`, so source extensions do
not determine page selection or TIFF compression.

- TIFF output is tiled and pyramidal with JPEG compression, and BigTIFF when
  large. Images that are not 8-bit sRGB or greyscale (CMYK, 16-bit, alpha) are
  converted to 8-bit sRGB on white first, since JPEG tiles cannot hold them.
- JPEG, PNG, and WebP output is downscaled to `HOUDINI_MAX_DIMENSION`, default
  `4096`, without upscaling.
- JP2 output is written through libvips with explicit quality and tile size
  options.

Every output is checked with `identify -verbose`. If libvips fails, or its
output does not pass that check, ImageMagick converts the image instead and the
check runs again. The fallback writes `houdini: WARNING: ...` to stderr.
scyllaridae logs a successful command's stderr only at `debug` level, so set
`SCYLLARIDAE_LOG_LEVEL=debug` to see fallback warnings. An `identify` timeout counts as a pass, since very large
images can take longer to decode than `HOUDINI_VALIDATE_TIMEOUT` allows.

Arguments are assumed to be ImageMagick options, since that is what Islandora
sends. The libvips path maps `-thumbnail` and `-resize` geometry and ignores
`-strip`, and passes any other argument to libvips as-is. The ImageMagick
fallback receives the arguments unchanged.

Optional tuning:

- `HOUDINI_MAX_DIMENSION`, default `4096`
- `HOUDINI_TILE_WIDTH`, default `512`
- `HOUDINI_TILE_HEIGHT`, default `512`
- `HOUDINI_JPEG_QUALITY`, default `90`
- `HOUDINI_WEBP_QUALITY`, default `80`
- `HOUDINI_JP2_QUALITY`, default `100`
- `HOUDINI_VALIDATE_TIMEOUT`, seconds, default `5`

## Dependencies

Requires `islandora/scyllaridae` Docker image to build. Please refer to the
[Scyllaridae Image README](../scyllaridae/README.md) for additional information including
additional settings, volumes, ports, etc.
