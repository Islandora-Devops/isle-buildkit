# syntax=docker/dockerfile:1.20.0
FROM imagemagick
FROM scyllaridae

ARG TARGETARCH

EXPOSE 8080

WORKDIR /app

# ImageMagick is the fallback when libvips cannot convert an image.
# Platform information is included via the FROM imagemagick.
RUN --mount=type=bind,from=imagemagick,source=/packages,target=/packages \
    --mount=type=bind,from=imagemagick,source=/etc/apk/keys,target=/etc/apk/keys \
    apk add --no-cache \
      /packages/imagemagick-*.apk \
      openjpeg-tools \
      vips \
      vips-poppler \
      vips-tools && \
    cleanup.sh

COPY --link rootfs /
