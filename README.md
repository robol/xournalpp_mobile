# <img src="assets/xournalpp.png" width="64" style="height: auto;"/> Xournal++ Mobile

[![Current version](https://img.shields.io/badge/dynamic/yaml?label=Current%20version&query=version&url=https%3A%2F%2Fraw.githubusercontent.com%2Frobol%2Fxournalpp_mobile%2Fmaster%2Fpubspec.yaml&style=for-the-badge&logo=flutter&logoColor=white)](https://github.com/robol/xournalpp_mobile)
[![License: EUPL-1.2](https://img.shields.io/badge/License-EUPL--1.2-blue?style=for-the-badge)](LICENSE)

Xournal++ Mobile is a Flutter companion for opening, editing, and annotating [Xournal++](https://github.com/xournalpp/xournalpp) `.xopp` notebooks on mobile devices and other platforms.

> **Status: beta.** The app is usable in practice for working with notebooks, but compatibility and platform behavior are still being improved. Keep backups of important documents.

This repository is a revived and modernized fork of the original **Xournal++ Mobile** by [TheOneWithTheBraid](https://github.com/TheOneWithTheBraid), later mirrored by [xournalpp/xournalpp_mobile](https://github.com/xournalpp/xournalpp_mobile). This fork builds on the original application's document support and editor, with significant changes to its code and design as well as an updated Flutter toolchain.

## Features

- Choose Dark, Light, or System appearance in Settings. Notebook page backgrounds, ink, and exported documents are independent of the interface theme.
- Open, create, edit, and save `.xopp` notebooks, including pages, layers, strokes, highlights, images, text, and LaTeX content.
- Draw with pen and highlighter tools, erase, select and move content, and undo edits. Shape tools include lines, circles, ellipses, squares, and rectangles.
- Use touch, mouse, or stylus input, with optional stylus pressure sensitivity where available. Navigate documents with continuous scrolling, zoom, and a page browser.
- Import PDFs as notebook backgrounds, annotate them, and export notebooks to PDF. Missing background PDFs can be located again when opening a notebook.
- Experimental right-hand annotation margins: open a notebook and choose **Add annotation margins (experimental)** in the document menu to create a wider copy with editable existing annotations. The action can be disabled in Settings.
- Open recent documents, remember the current page, and recover unsaved work from a recovery draft.
- Open documents through platform file and sharing integrations, including Android document providers and open intents.

Available integrations and behavior vary by platform. The app is a companion to the desktop application, and not every Xournal++ feature or document is supported identically.

## Platforms and downloads

Android, iOS, and web are the main targets. The repository also contains Linux, macOS, and Windows Flutter runners; support and testing vary across platforms.

See the [GitHub releases](https://github.com/robol/xournalpp_mobile/releases) for available builds. The release workflow builds Android APK and AAB packages and Linux, Debian, Windows, and macOS artifacts; Android Play publishing is configured for internal testing. Artifact availability depends on the release build.

## Getting started

Install a current stable [Flutter SDK](https://docs.flutter.dev/get-started/install) and the dependencies for your target platform. The project requires Flutter 3.50 or newer and Dart `>=3.14.0 <4.0.0`; use `flutter doctor` to check your setup. The current PDF engine requires iOS 15+ and macOS 12+.

```sh
git clone https://github.com/robol/xournalpp_mobile.git
cd xournalpp_mobile
flutter pub get
flutter run
```

To run in Chrome or build an Android APK:

```sh
flutter run -d chrome
flutter build apk
```

Android builds require the Android SDK and a compatible JDK. Other targets require their platform-specific Flutter build dependencies.

On Android, iOS, and desktop, new notebooks default to **Internal** storage in the app's private data. Saving there needs no file picker. Use **Save As** and choose **Local storage** to save a file in shared phone storage, on an SD card, or elsewhere through the system picker. Existing Local storage notebooks stay in their original locations. Internal notebooks and their PDF backgrounds are removed when the app's data is deleted. Save a Local storage copy and retain any original PDF backgrounds separately to keep them outside the app. The web app continues to use its existing storage workflow.

On Linux, building the Nextcloud credential-storage plugin also requires `libsecret-1-dev`; using Nextcloud requires a running desktop keyring service.

For Google Drive on Linux and Windows, configure a Google OAuth client of type **Desktop app**. Supply its ID with `--dart-define=GOOGLE_DESKTOP_CLIENT_ID=...` and its matching desktop client secret with `--dart-define=GOOGLE_DESKTOP_CLIENT_SECRET=...` when required by Google. The release workflow reads the latter from the repository Actions secret of the same name. Desktop OAuth clients are public clients; values compiled into an application can be extracted, so never use a confidential Web application/server client secret or a user token for this setting. PKCE and loopback state validation remain enabled.

## Development and tests

Run the analyzer and test suite with:

```sh
flutter analyze
flutter test
```

The tests cover document parsing, drawing and input, PDF export and rendering, saving and recovery, and editor behavior. See [AGENTS.md](AGENTS.md) for the project map, development conventions, and focused test commands.

## Known limitations

- Some `.xopp` documents may not render or behave exactly as they do in desktop Xournal++.
- Large notebooks and PDF backgrounds can consume significant memory and may affect performance.
- PDF export does not support every source PDF or notebook configuration, including encrypted or rotated source pages, repeated source pages, and notebooks backed by multiple source PDFs.
- Annotation margins extend supported solid paper styles across the page and generate a new, vector-preserving PDF background for compatible PDF pages. Mixed solid/PDF pages are supported; PDF copies require matching PDF/XOPP page sizes, a single source PDF, and native platforms (not web). The generated PDF is stored persistently in app-private storage by default; select the separate background PDF option to choose its location when you need to transfer a Local storage notebook to another device. Transfer both the notebook and the generated background PDF, and relink the PDF if necessary.
- Some editing features and platform integrations remain incomplete or differ between platforms.

### Feature availability (current beta)

| Feature | Android | iOS | Web | Linux/Windows | macOS |
| --- | --- | --- | --- | --- | --- |
| Xournal notebook editor | Yes | Yes | Yes | Yes | Yes |
| Internal app-private notebook storage | Yes | Yes | No | Yes | Yes |
| Android Storage Access Framework document providers | Yes | N/A | N/A | N/A | N/A |
| Nextcloud WebDAV settings | Yes | Yes | No | Yes | Yes |
| Google Drive sign-in | Yes | Not yet | Not yet | Yes | Not yet |
| PDF background import/export | Yes | Yes | Platform-dependent | Yes | Yes |

The desktop runners and storage-provider behavior are not yet tested equally on
every target. For important notes, keep an independently accessible `.xopp`
backup until you have verified opening and saving on your own device/provider.

### Important storage and recovery behavior

- **Internal** notebooks and copied PDF resources are app-private. Removing the
  app's data also removes those originals. Use **Save As → Local storage** to
  create a separate notebook file, and keep any referenced PDFs separately.
- **Local storage** notebooks may contain external PDF background paths; moving
  just the `.xopp` does not necessarily transfer the PDF. Relink it if asked.
- **Cloud storage** is not a collaborative real-time editor. Avoid editing the
  same notebook on two devices at once until version conflict handling is
  available. To protect a divergent version, save under a new filename.
- The recovery dialog restores a recent unsaved notebook checkpoint after a
  restart. If a destination fails while saving, keep the recovery draft and
  save a second copy before discarding it.

For contributors, run `flutter analyze` and `flutter test` locally and test
Android document providers with cancellation, revoked permissions, and
interrupted writes. See [AGENTS.md](AGENTS.md) for code ownership and test
targets. Cloud access requires configuring the corresponding OAuth or
Nextcloud account in Settings; never commit app passwords or client secrets.

## Contributing

Contributions are welcome, especially for compatibility, reliability, performance, accessibility, platform integrations, tests, and documentation. Before making large changes, please open an issue or discussion so the direction can be coordinated.

## Origins and license

The original project, created by [TheOneWithTheBraid](https://github.com/TheOneWithTheBraid), provided the foundation for `.xopp` rendering and editing in this fork. Its original locations are [GitLab](https://gitlab.com/TheOneWithTheBraid/xournalpp_mobile) and the archived [GitHub mirror](https://github.com/xournalpp/xournalpp_mobile). Credit for that original work goes to its author and contributors.

Xournal++ Mobile is licensed under the **European Union Public Licence v1.2**. See [LICENSE](LICENSE).
