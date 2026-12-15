# Merge PDF

Create a searchable PDF from an Islandora IIIF manifest or [add a search layer to a scanned PDF](#add-a-search-layer-to-a-scanned-pdf) using page images and hOCR.

Built from [Islandora-DevOps/isle-buildkit mergpdf](https://github.com/Islandora-DevOps/isle-buildkit/tree/main/images/mergepdf)

## Dependencies

Requires `islandora/scyllaridae` Docker image to build. Please refer to the
[Scyllaridae Image README](../scyllaridae/README.md) for additional information including
additional settings, volumes, ports, etc.

## Build from an Islandora IIIF manifest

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

## Add a search layer to a scanned PDF

A scanned thesis can look perfectly readable while a search for a word on
the page finds nothing. Assembly mode creates a new searchable PDF from the
scans and their OCR results. Keep the original PDF as the preservation copy.

1. Render each page of the source PDF as a JPEG in reading order.
2. Run OCR on each JPEG with Scribe, Tesseract, or another engine that exports
   hOCR. Each hOCR file describes the words and their positions in the matching
   JPEG's pixel coordinates.
3. POST the ordered image and hOCR pairs to Scyllaridae as an uncompressed
   tar archive with content type `application/x-tar`. Scyllaridae runs
   `mergepdf --assemble-tar` and returns the new PDF in the HTTP response.
4. Save the response as the searchable copy. Each JPEG supplies the visible
   page. An invisible text layer places the recognized words over the scan
   so readers can search, select, and copy text.

Assembly needs no IIIF manifest or Drupal credentials. It runs no OCR itself.
For a dedicated service, set `SCYLLARIDAE_YML_PATH=/app/scyllaridae-assemble.yml`.
This configuration accepts only tar archives and disables credential forwarding.

### Two-page example

With Poppler and Tesseract installed on the client and the assembly service
listening on port 8080, run the following in a fresh directory containing
a two-page `scan.pdf`. If Scribe already produced the JPEGs and matching hOCR,
skip the loop and use those files directly.

```sh
set -e
for i in 0 1; do
  page=$((i + 1))
  pdftoppm -f "$page" -l "$page" -singlefile -r 300 -jpeg scan.pdf "img_$i"
  tesseract "img_$i.jpg" "img_$i" -l eng hocr
done

tar -cf pages.tar img_0.jpg img_0.hocr img_1.jpg img_1.hocr
curl --fail --show-error --header 'Content-Type: application/x-tar' \
  --data-binary @pages.tar http://localhost:8080/ --output searchable.pdf
pdftotext searchable.pdf -
```

Number pairs from zero without gaps and put each JPEG immediately before
its hOCR file. Keep the rendering resolution equal to `PDF_DPI` (default 300)
to preserve page dimensions. The archive limit is 1,000 pages and 2 GiB.
The output is rebuilt from images and text, so source bookmarks, links,
and form fields are not carried over.

## Settings

| Environment Variable | Default                                                   | Description                                                             |
| :------------------- | :-------------------------------------------------------- | :---------------------------------------------------------------------- |
| MAX_THREADS          | 5                                                         | How many images to download at once from a IIIF manifest                |
| MAX_WIDTH            | 2000                                                      | Maximum image width and height in pixels                                |
| PDF_DPI              | 300                                                       | Resolution used to determine PDF page size                              |
| URI_SCHEME           | `private`                                                 | The Drupal URI to store the generated PDF in                            |
