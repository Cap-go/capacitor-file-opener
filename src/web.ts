import { WebPlugin } from '@capacitor/core';

import type { FileOpenerOptions, FileOpenerPlugin, PluginVersionResult } from './definitions';

export class FileOpenerWeb extends WebPlugin implements FileOpenerPlugin {
  async open(options: FileOpenerOptions): Promise<void> {
    const filePath = options?.filePath?.trim();
    if (!filePath) {
      throw new Error('filePath must be provided.');
    }

    if (typeof window === 'undefined' || typeof window.open !== 'function') {
      throw new Error('Unable to open file: window.open is unavailable in this environment.');
    }

    const openedWindow = window.open(filePath, '_blank', 'noopener,noreferrer');
    if (!openedWindow) {
      throw new Error('Unable to open file: the browser blocked the popup window or could not open the URL.');
    }
  }

  async getPluginVersion(): Promise<PluginVersionResult> {
    return {
      version: 'web',
    };
  }
}
