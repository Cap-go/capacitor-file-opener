import './style.css';

import { Capacitor } from '@capacitor/core';
import { FileOpener } from '@capgo/capacitor-file-opener';

// @capgo/capacitor-updater has no Capacitor 9 release yet. No-op stand-in for the example app until it does.
const CapacitorUpdater = {
  notifyAppReady: async () => undefined,
};

const output = document.getElementById('plugin-output');
const filePathInput = document.getElementById('file-path');
const contentTypeInput = document.getElementById('content-type');
const openDefaultButton = document.getElementById('open-default');
const openChooserButton = document.getElementById('open-chooser');
const versionButton = document.getElementById('get-version');

const setOutput = (value) => {
  output.textContent = typeof value === 'string' ? value : JSON.stringify(value, null, 2);
};

if (Capacitor.isNativePlatform()) {
  void CapacitorUpdater.notifyAppReady().catch((error) => {
    console.error('CapacitorUpdater.notifyAppReady failed', error);
  });
}

const openFile = async (openWithDefault, event) => {
  try {
    const filePath = filePathInput.value.trim();
    const contentType = contentTypeInput.value.trim() || undefined;
    const chooserPosition = event ? { x: Math.round(event.clientX), y: Math.round(event.clientY) } : undefined;
    await FileOpener.open({
      filePath,
      contentType,
      openWithDefault,
      chooserPosition,
    });
    setOutput({ status: 'opened', filePath, contentType: contentType ?? 'auto', openWithDefault });
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
};

openDefaultButton.addEventListener('click', (event) => {
  void openFile(true, event);
});

openChooserButton.addEventListener('click', (event) => {
  void openFile(false, event);
});

versionButton.addEventListener('click', async () => {
  try {
    const result = await FileOpener.getPluginVersion();
    setOutput(result);
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});
