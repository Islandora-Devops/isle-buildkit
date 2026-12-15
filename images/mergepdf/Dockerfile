FROM scyllaridae AS mergepdf-release

ARG TARGETARCH
# renovate: datasource=github-releases depName=mergepdf packageName=lehigh-university-libraries/mergepdf
ARG MERGEPDF_VERSION=1.1.0
ARG MERGEPDF_URL="https://github.com/lehigh-university-libraries/mergepdf/releases/download/v${MERGEPDF_VERSION}/mergepdf_${MERGEPDF_VERSION}_linux_${TARGETARCH}.tar.gz"
ARG MERGEPDF_AMD64_SHA256="6e97c033a0ff5c6389881183f2214b09ec3c7af211531bc3b86b42bd24b4dc20"
ARG MERGEPDF_ARM64_SHA256="6ca0a1f27b8c49a01ab2751d0fedab0963410c214d8ed19c3f8c10828735a81a"

RUN case "${TARGETARCH}" in \
      amd64) checksum="${MERGEPDF_AMD64_SHA256}" ;; \
      arm64) checksum="${MERGEPDF_ARM64_SHA256}" ;; \
      *) echo "Unsupported mergepdf architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    download.sh \
      --url "${MERGEPDF_URL}" \
      --sha256 "${checksum}" \
      --dest /release

FROM leptonica
FROM scyllaridae

EXPOSE 8080

WORKDIR /app

ARG \
  # renovate: datasource=repology depName=alpine_3_24/tesseract-ocr
  TESSERACT_VERSION=5.5.2-r0

RUN --mount=type=bind,from=leptonica,source=/packages,target=/packages \
    --mount=type=bind,from=leptonica,source=/etc/apk/keys,target=/etc/apk/keys \
    apk update && \
    apk add --no-cache \
        /packages/leptonica-*.apk \
        tesseract-ocr=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-eng=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-fra=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-spa=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-ita=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-por=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-hin=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-deu=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-jpn=="${TESSERACT_VERSION}" \
        tesseract-ocr-data-rus=="${TESSERACT_VERSION}"

ENV \
  MAX_THREADS=5 \
  MAX_WIDTH=2000 \
  URI_SCHEME="private"

COPY --from=mergepdf-release /release/mergepdf /app/mergepdf
COPY --link rootfs /
