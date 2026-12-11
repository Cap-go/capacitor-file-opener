# @capgo/capacitor-file-opener

<a href="https://capgo.app/?ref=plugin_file_opener"><img src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-file-opener" alt="Capgo - Build Capacitor apps with AI, ship updates instantly" /></a>

<div align="center">
  <p><b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and roll back in one click.</p>
  <h2><a href="https://capgo.app/register/?ref=plugin_file_opener">➡️ Get started for free</a></h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

> 🤖 **Building with an AI coding agent?** Install [Capgo skills](https://capgo.app/skills/?ref=plugin_file_opener) so Claude Code, Codex, Cursor, Copilot, or Gemini CLI know how to install and use `@capgo/capacitor-file-opener` in your Capacitor app: `npx skills add Cap-go/capgo-skills`. Then ask your agent: *"Add @capgo/capacitor-file-opener to my Capacitor app and wire it up."* [Agent setup guides](https://capgo.app/agents/?ref=plugin_file_opener) · [Hosted MCP](https://capgo.app/docs/ai/mcp/?ref=plugin_file_opener)

Capacitor 9 plugin for opening local files (PDF, DOCX, images, videos, APKs, archives, and more) with the default native viewer or app chooser on iOS, Android, and Web.

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews, tests and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human reviews, tests and merges.
- A human, Martin, reviews, tests and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Features

- **iOS QuickLook & Open In**: Presents files natively via `UIDocumentInteractionController` + `QuickLook` with automatic UTI resolution via `UniformTypeIdentifiers`, graceful fallback to the "Open In" / options menu, and custom iPad popover positioning (`chooserPosition`).
- **Android FileProvider & Intent Chooser**: Resolves `content://`, `file://`, and plain filesystem paths securely via `androidx.core.content.FileProvider` (`FLAG_GRANT_READ_URI_PERMISSION | FLAG_ACTIVITY_NEW_TASK`) with automatic MIME type detection via `MimeTypeMap`.
- **Web Support**: Opens HTTP(S), `blob:`, and `data:` URLs in a new browser tab with clear error reporting if popups are blocked.
- **Drop-in replacement** for `@capacitor-community/file-opener` on Capacitor 9.

## Compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v9.\*.\*       | v9.\*.\*                | ✅         |

## Install

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-file-opener` plugin in my project.
```

If you prefer Manual Setup, install the plugin by running the following commands:

```bash
npm install @capgo/capacitor-file-opener
npx cap sync
```

## Platform Setup

### iOS

No extra Info.plist permissions are required to open local files inside your app sandbox (for example files written with `@capacitor/filesystem`).

### Android (`FileProvider` Setup)

On Android, local file paths and `file://` URLs are converted to `content://` URIs using your app's `FileProvider` with authority `${applicationId}.fileprovider`.

Capacitor Android projects configure a default `FileProvider` out of the box in `android/app/src/main/AndroidManifest.xml`:

```xml
<provider
    android:name="androidx.core.content.FileProvider"
    android:authorities="${applicationId}.fileprovider"
    android:exported="false"
    android:grantUriPermissions="true">
    <meta-data
        android:name="android.support.FILE_PROVIDER_PATHS"
        android:resource="@xml/file_paths" />
</provider>
```

Verify that `android/app/src/main/res/xml/file_paths.xml` exposes every directory from which your app opens files (such as internal files, cache, or external storage):

```xml
<?xml version="1.0" encoding="utf-8"?>
<paths xmlns:android="http://schemas.android.com/apk/res/android">
    <files-path name="my_files" path="." />
    <cache-path name="my_cache" path="." />
    <external-path name="my_external" path="." />
    <external-files-path name="my_external_files" path="." />
    <external-cache-path name="my_external_cache" path="." />
</paths>
```

> If you want to open `.apk` files for installation on Android 8+, also declare `<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />` in your app's `AndroidManifest.xml` (subject to Google Play policy).

### Web

On Web, `FileOpener.open` opens the provided URL (for example an HTTP(S), `blob:`, or `data:` URL) in a new browser tab via `window.open`. Local filesystem paths are not accessible from browser contexts.

## Usage

```typescript
import { FileOpener } from '@capgo/capacitor-file-opener';

// Open a local PDF in the default viewer (QuickLook on iOS, ACTION_VIEW on Android)
await FileOpener.open({
  filePath: 'file:///path/to/invoice.pdf',
  contentType: 'application/pdf',
});

// Auto-detect MIME type and show the system app chooser
await FileOpener.open({
  filePath: '/path/to/report.docx',
  openWithDefault: false,
  chooserPosition: { x: 160, y: 240 },
});
```

## Migrating from `@capacitor-community/file-opener`

`@capgo/capacitor-file-opener` is designed as a drop-in replacement for `@capacitor-community/file-opener` on Capacitor 9:

1. Swap the npm package:

```bash
npm uninstall @capacitor-community/file-opener
npm install @capgo/capacitor-file-opener
npx cap sync
```

2. Update your import:

```diff
- import { FileOpener } from '@capacitor-community/file-opener';
+ import { FileOpener } from '@capgo/capacitor-file-opener';
```

All `FileOpener.open({ filePath, contentType, openWithDefault, chooserPosition })` options work identically.

## Example App

The `example-app/` folder is linked via `file:..` and can be used to validate native and web behavior during development.

## API

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Looking for a smaller, single-purpose plugin?

If you only need one isolated capability from this plugin without the full feature set:

- [`@capgo/capacitor-pdf-viewer`](https://github.com/Cap-go/capacitor-pdf-viewer) ([docs](https://capgo.app/docs/plugins/pdf-viewer/)) — Focused alternative if you only need Opening and viewing PDF documents on iOS and Android. Dedicated in-app PDF viewer with programmatic page navigation (`goToPage`), zoom (`setZoom`), and direct URL/base64/file loading without leaving your app.

### Complementary Capgo plugins

- [`@capgo/capacitor-pdf-generator`](https://github.com/Cap-go/capacitor-pdf-generator) ([docs](https://capgo.app/docs/plugins/pdf-generator/)) — Generating PDF files natively from HTML strings or remote URLs. Pairs directly with `capacitor-pdf-viewer`, `capacitor-file-opener`, `capacitor-file-sharer`, and `capacitor-printer`.
- [`@capgo/capacitor-file-sharer`](https://github.com/Cap-go/capacitor-file-sharer) ([docs](https://capgo.app/docs/plugins/file-sharer/)) — Sharing and saving files via the OS share sheet on iOS, Android, and Web. Use when users need to export/send a file rather than just preview it; pair with `capacitor-share-target` to receive files shared into your app.
- [`@capgo/capacitor-share-target`](https://github.com/Cap-go/capacitor-share-target) ([docs](https://capgo.app/docs/plugins/share-target/)) — Receiving files, images, and text shared into your Capacitor app from other apps. Incoming counterpart to `capacitor-file-sharer`.
- [`@capgo/capacitor-printer`](https://github.com/Cap-go/capacitor-printer) ([docs](https://capgo.app/docs/plugins/printer/)) — Native AirPrint / Android PrintManager printing for PDFs, HTML, images, base64, and WebViews. Print counterpart to `capacitor-pdf-generator` and `capacitor-pdf-viewer`.

<!-- capgo-related-plugins:end -->

<docgen-index>

* [`open(...)`](#open)
* [`getPluginVersion()`](#getpluginversion)
* [Interfaces](#interfaces)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

Capacitor plugin for opening local files (PDF, DOCX, images, videos, APKs, and more)
with the default native viewer on iOS and Android.

### open(...)

```typescript
open(options: FileOpenerOptions) => Promise<void>
```

Open a local file (or URL on Web) using the platform's default viewer or app chooser.

Rejects if the file path is missing, the file does not exist, or no application can handle the file.

| Param         | Type                                                            |
| ------------- | --------------------------------------------------------------- |
| **`options`** | <code><a href="#fileopeneroptions">FileOpenerOptions</a></code> |

--------------------


### getPluginVersion()

```typescript
getPluginVersion() => Promise<PluginVersionResult>
```

Returns the native or web plugin version string.

**Returns:** <code>Promise&lt;<a href="#pluginversionresult">PluginVersionResult</a>&gt;</code>

--------------------


### Interfaces


#### FileOpenerOptions

Options for opening a file with the native viewer or app chooser.

| Prop                  | Type                                                        | Description                                                                                                                                                                                                                                                                                                                                                       | Default           |
| --------------------- | ----------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------- |
| **`filePath`**        | <code>string</code>                                         | Path or URI of the file to open. - On iOS: accepts local filesystem paths or `file://` URLs. - On Android: accepts `content://` URIs, `file://` URLs, or local filesystem paths. - On Web: accepts an HTTP(S), `blob:`, or `data:` URL.                                                                                                                           |                   |
| **`contentType`**     | <code>string</code>                                         | Optional MIME type of the file (for example `application/pdf`, `image/png`, or `application/vnd.android.package-archive`). When omitted, the MIME type / UTI is automatically inferred from the file extension on iOS and Android.                                                                                                                                |                   |
| **`openWithDefault`** | <code>boolean</code>                                        | Whether to open the file directly with the default application or previewer. - When `true` (default): iOS presents a QuickLook preview (falling back to the "Open In" menu if unsupported), and Android launches `Intent.ACTION_VIEW` directly. - When `false`: iOS presents the "Open In" / options menu, and Android presents an `Intent.createChooser` dialog. | <code>true</code> |
| **`chooserPosition`** | <code><a href="#chooserposition">ChooserPosition</a></code> | Optional anchor position (in points) for the iOS/iPadOS "Open In" popover menu. Used on iOS when `openWithDefault` is `false` or when QuickLook preview falls back to a menu.                                                                                                                                                                                     |                   |


#### ChooserPosition

Screen coordinates used to anchor the iOS/iPadOS "Open In" popover menu.

| Prop    | Type                | Description                                                       |
| ------- | ------------------- | ----------------------------------------------------------------- |
| **`x`** | <code>number</code> | Horizontal coordinate in points from the left edge of the screen. |
| **`y`** | <code>number</code> | Vertical coordinate in points from the top edge of the screen.    |


#### PluginVersionResult

Plugin version payload.

| Prop          | Type                | Description                                                 |
| ------------- | ------------------- | ----------------------------------------------------------- |
| **`version`** | <code>string</code> | Version identifier returned by the platform implementation. |

</docgen-api>
