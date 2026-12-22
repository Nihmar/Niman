# niman_apple

Niman's native code for macOS and iOS, in one Swift source shared by both
(`darwin/`), as `docs/records/apple-platforms.md` plans it.

| Channel | Method | What it does |
|---|---|---|
| `niman/audio` | `decodeToWav` `{source, target}` | Decodes any audio AVFoundation reads (m4a, mp3, aac, caf, aiff, flac…) to a PCM16 WAV at the source's own rate and channels. The app's Dart resampler takes it to whisper's 16 kHz mono, as it does a recorded WAV. Replaces FFmpeg on Apple. |
| `niman/pdf` | `print` `{htmlPath, pdfPath, paper}`, `cancel` | macOS: WebKit lays the export's HTML out off screen and its print operation saves a paginated PDF; iOS: a page renderer paginates WebKit's print formatter into a PDF context with real text — A4 with an 18 mm margin, A4 landscape with the same one (a wide kanban board), or a 16:9 sheet a slide. As Android's `PdfBridge.kt`. |
| `niman/clipboard` | `readHtml` | macOS and iOS: the pasteboard's HTML and the page it came from — `public.html` and `org.chromium.source-url` from Chrome and Edge, `public.html` from Firefox, a web archive's main resource from Safari — for Paste as Markdown. As Linux's `clipboard_html.cc`. |
| `niman/page_reader` | `read` `{url, timeoutMs, maxCharacters}`, `cancel` | macOS and iOS: an offscreen WebKit view runs the page, waits for its text to stop growing, and answers its `outerHTML`. As Android's `PageReaderBridge.kt`. |
| `niman/screen` | `keepOn` `bool` | iOS: the idle timer off while slides are presented, as Android's keep-screen-on flag (a Mac's power assertion is taken from Dart). |
| `niman/shortcuts` | `publish` `[{id, label}]`, `consumeLaunchAction`; sends `shortcut` | iOS: the home screen's quick actions, as Android's launcher shortcuts (scene bridge). |
| `niman/apple_app` | `takePendingFiles`; sends `open` | iOS: the notes the Files app opens, kept until Dart asks (a Mac's app delegate answers the same channel). |
| `niman/widgets` | `publish` `{files}`, `read` path, `placed`, `consumeLaunchTarget`; sends `target` | macOS and iOS (#1495): writes what the home-screen widgets draw into the App Group's `widgets/` folder and has WidgetKit draw it again; answers which widget kinds are on a screen; a tap on a widget (`niman://open?kind=&library=&note=`) is the widget target Android's taps send. |
| `niman/share` | `consumeLaunchRequest`, `ack` id; sends `share` | iOS (#1496): what the share extension left in the App Group's `share-inbox/`, in the payloads Android's share intents send (`core/share_in.dart`). |
| `niman/text_share` | `share` `{text, x, y, width, height}` | iOS: the share sheet over a passage selected in a book or a PDF, an iPad's hung from where the passage is: Flutter's `Share.invoke` places it by a text field. |
| `niman/background` | `begin` `name` → id, `end` `id` | iOS: background time for a sync or a capture under way once the app is left, as Android's short foreground service; the scene takes a few seconds of its own when it goes to the background, so the work started then reaches `begin`. |
