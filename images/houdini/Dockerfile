# syntax=docker/dockerfile:1.20.0
FROM imagemagick
FROM scyllaridae

ARG TARGETARCH

EXPOSE 8080

WORKDIR /app

ARG \
  # renovate: datasource=repology depName=alpine_3_24/openjpeg-tools
  OPENJPEG_TOOLS_VERSION=2.5.4-r2 \
  # renovate: datasource=repology depName=alpine_3_24/vips
  VIPS_VERSION=8.18.2-r0

# ImageMagick is the fallback when libvips cannot convert an image.
# Platform specific does require arch specific identifier.
# Though platform information is included via the FROM imagemagick.
RUN --mount=type=cache,id=houdini-apk-${TARGETARCH},sharing=locked,target=/var/cache/apk \
    --mount=type=bind,from=imagemagick,source=/packages,target=/packages \
    --mount=type=bind,from=imagemagick,source=/etc/apk/keys,target=/etc/apk/keys \
    apk add \
        /packages/imagemagick-*.apk \
        openjpeg-tools=="${OPENJPEG_TOOLS_VERSION}" \
        vips=="${VIPS_VERSION}" \
        vips-poppler=="${VIPS_VERSION}" \
        vips-tools=="${VIPS_VERSION}" \
    && cleanup.sh

COPY --link rootfs /
