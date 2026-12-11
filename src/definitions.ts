/**
 * Screen coordinates used to anchor the iOS/iPadOS "Open In" popover menu.
 */
export interface ChooserPosition {
  /**
   * Horizontal coordinate in points from the left edge of the screen.
   */
  x: number;

  /**
   * Vertical coordinate in points from the top edge of the screen.
   */
  y: number;
}

/**
 * Options for opening a file with the native viewer or app chooser.
 */
export interface FileOpenerOptions {
  /**
   * Path or URI of the file to open.
   *
   * - On iOS: accepts local filesystem paths or `file://` URLs.
   * - On Android: accepts `content://` URIs, `file://` URLs, or local filesystem paths.
   * - On Web: accepts an HTTP(S), `blob:`, or `data:` URL.
   */
  filePath: string;

  /**
   * Optional MIME type of the file (for example `application/pdf`, `image/png`, or `application/vnd.android.package-archive`).
   *
   * When omitted, the MIME type / UTI is automatically inferred from the file extension on iOS and Android.
   */
  contentType?: string;

  /**
   * Whether to open the file directly with the default application or previewer.
   *
   * - When `true` (default): iOS presents a QuickLook preview (falling back to the "Open In" menu if unsupported),
   *   and Android launches `Intent.ACTION_VIEW` directly.
   * - When `false`: iOS presents the "Open In" / options menu, and Android presents an `Intent.createChooser` dialog.
   *
   * @default true
   */
  openWithDefault?: boolean;

  /**
   * Optional anchor position (in points) for the iOS/iPadOS "Open In" popover menu.
   *
   * Used on iOS when `openWithDefault` is `false` or when QuickLook preview falls back to a menu.
   */
  chooserPosition?: ChooserPosition;
}

/**
 * Plugin version payload.
 */
export interface PluginVersionResult {
  /**
   * Version identifier returned by the platform implementation.
   */
  version: string;
}

/**
 * Capacitor plugin for opening local files (PDF, DOCX, images, videos, APKs, and more)
 * with the default native viewer on iOS and Android.
 */
export interface FileOpenerPlugin {
  /**
   * Open a local file (or URL on Web) using the platform's default viewer or app chooser.
   *
   * Rejects if the file path is missing, the file does not exist, or no application can handle the file.
   */
  open(options: FileOpenerOptions): Promise<void>;

  /**
   * Returns the native or web plugin version string.
   */
  getPluginVersion(): Promise<PluginVersionResult>;
}
