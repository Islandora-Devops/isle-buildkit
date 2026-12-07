FROM golang:1.27.4-alpine3.24@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS mergepdf-builder
# renovate: datasource=github-releases depName=mergepdf packageName=lehigh-university-libraries/mergepdf
ARG MERGEPDF_VERSION=0.0.2
ARG MERGEPDF_SHA256=b4059b94175f6edce97e8a1f9a0d3c0183617739de7d0fed1ef8372c42fa061c
RUN wget -q -O /tmp/mergepdf.tar.gz "https://codeload.github.com/lehigh-university-libraries/mergepdf/tar.gz/refs/tags/v${MERGEPDF_VERSION}" && \
    echo "${MERGEPDF_SHA256}  /tmp/mergepdf.tar.gz" | sha256sum -c - && \
    mkdir /src && tar xzf /tmp/mergepdf.tar.gz --strip-components=1 -C /src && \
    cd /src && CGO_ENABLED=0 go build -trimpath -o /go/bin/mergepdf .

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
