FROM scyllaridae AS mergepdf-source

# renovate: datasource=github-releases depName=mergepdf packageName=lehigh-university-libraries/mergepdf
ARG MERGEPDF_VERSION=1.1.0
ARG MERGEPDF_URL="https://github.com/lehigh-university-libraries/mergepdf/archive/refs/tags/v${MERGEPDF_VERSION}.tar.gz"
ARG MERGEPDF_SHA256="8098fe57d9f64e33b8e7228b053d764756f1d04fe5cd2ec7d740696c4a2d4e89"
RUN download.sh \
      --url "${MERGEPDF_URL}" \
      --sha256 "${MERGEPDF_SHA256}" \
      --dest /src \
      --strip

FROM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS mergepdf-builder
WORKDIR /src
COPY --from=mergepdf-source /src/ ./
RUN CGO_ENABLED=0 go build -trimpath -o /go/bin/mergepdf .

FROM leptonica
FROM scyllaridae

ARG TARGETARCH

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

COPY --from=mergepdf-builder /go/bin/mergepdf /app/mergepdf
COPY --link rootfs /
