# Merge PDF

Docker image for mergepdf. Aggregate IIIF manifests for books/paged-content into a PDF.

Built from [Islandora-DevOps/isle-buildkit mergpdf](https://github.com/Islandora-DevOps/isle-buildkit/tree/main/images/mergepdf)

## Dependencies

Requires `islandora/scyllaridae` Docker image to build. Please refer to the
[Scyllaridae Image README](../scyllaridae/README.md) for additional information including
additional settings, volumes, ports, etc.

### IIIF Manifest

The drupal site requires a route available at `/node/{node}/book-manifest`. This View is installed by default in the [views.view.iiif_manifest.yml](https://github.com/Islandora-Devops/islandora-starter-site/blob/main/config/sync/views.view.iiif_manifest.yml) config in the Islandora Starter Site.

### Taxonomy Term Name to TID

The drupal site requires a route available at `/term_from_term_name`. This View is installed by default in the [views.view.term_from_term_name.yml](https://github.com/Islandora-Devops/islandora-starter-site/blob/main/config/sync/views.view.term_from_term_name.yml) config in the Islandora Starter Site. This View **must** have `jwt_auth` enabled in the `Path settings > Authentication` at `/admin/structure/views/view/term_from_term_name`

### Existing hOCR

For each canvas, mergepdf uses an hOCR `seeAlso` resource with format
`text/vnd.hocr+html` to create a searchable PDF text layer. Pages without hOCR
use Tesseract. hOCR coordinates are scaled when `MAX_WIDTH` reduces the image.

The scanned image supplies the visible page. mergepdf embeds Go Regular for
the invisible OCR text layer, so no system font packages are required.

The PDF library supports Unicode characters in the Basic Multilingual Plane;
characters outside that range are dropped with a warning. hOCR download and conversion
errors also fail the job. Drupal credentials are sent only to the node origin.

## Assemble transcribed pages

Send an `application/x-tar` archive of ordered JPEG and hOCR pairs to
assemble a searchable PDF. Start with `img_0.jpg` and `img_0.hocr`, then
`img_1.jpg` and `img_1.hocr`, and continue without gaps. The response
contains the PDF. This mode skips IIIF downloads and Tesseract.

For a dedicated archive-only service, set `SCYLLARIDAE_YML_PATH` to
`/app/scyllaridae-assemble.yml`. This configuration disables credential
forwarding and accepts only tar archives.

## Settings

| Environment Variable | Default                                                   | Description                                                             |
| :------------------- | :-------------------------------------------------------- | :---------------------------------------------------------------------- |
| MAX_THREADS          | 5                                                         | How many images to download at once from a IIIF manifest                |
| MAX_WIDTH            | 2000                                                      | Maximum image width and height in pixels                                |
| PDF_DPI              | 300                                                       | Resolution used to determine PDF page size                              |
| URI_SCHEME           | `private`                                                 | The Drupal URI to store the generated PDF in                            |
