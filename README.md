# Vision OCR Pro (Flutter + ML Kit)

Production-ready Flutter mobile OCR app with clean architecture and Riverpod.

## Features

- Capture image from camera and pick image from gallery
- On-device OCR using Google ML Kit Text Recognition (offline)
- Structured OCR output at block, line, and element level
- Bounding box overlay for detected blocks
- Tap detected block to copy text
- Pattern extraction for phone numbers, emails, and URLs
- Real-time OCR using camera preview stream
- Document scanner flow with auto-crop (ML Kit Document Scanner)
- Translate extracted text via free translation API (requires internet)
- Export OCR output as JSON and plain text
- Error states for permissions, no internet (translation), and empty OCR results
- Heavy pattern extraction done in isolate via `compute()`

## Architecture

Clean architecture style under `lib/src`:

- `core/` shared constants, utils, and widgets
- `features/ocr/data` ML Kit datasource + repository implementation
- `features/ocr/domain` entities, repository contract, and use case
- `features/ocr/presentation` Riverpod controller, pages, and UI widgets
- `features/translation` free API translation service

## Main Dependencies

- `flutter_riverpod`
- `google_mlkit_text_recognition`
- `google_mlkit_document_scanner`
- `camera`
- `image_picker`
- `permission_handler`
- `connectivity_plus`
- `http`
- `path_provider`
- `intl`

## Run Instructions

1. Ensure Flutter stable is installed.
2. From project root, install dependencies:

```bash
flutter pub get
```

3. Run on a physical device (recommended for camera and ML Kit):

```bash
flutter run
```

## Notes

- OCR works offline because ML Kit text recognition is on-device.
- Translation uses a free public endpoint and needs internet connectivity.
- Exported files are saved under the app documents directory; path is shown in the UI.
- Handwriting recognition and custom TFLite model support can be added as next phases.
