import { Capacitor } from '@capacitor/core';
import { WidgetImageStore } from 'capacitor-widget-image-store';

const form = document.getElementById('image-form');
const result = document.getElementById('result');
const { appGroup, base64, filename, format, quality, resize } = form.elements;

base64.value =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAIAAADTED8xAAADMElEQVR4nOzVwQnAIBQFQYXff81RUkQCOyDj1YOPnbXWPmeTRef+/3O/OyBjzh3CD95BfqICMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMK0CMO0TAAD//2Anhf4QtqobAAAAAElFTkSuQmCC';

if (!Capacitor.isNativePlatform()) {
  result.textContent = 'Open the iOS or Android app to test image storage.';
}

const fileOptions = () => ({ filename: filename.value.trim(), appGroup: appGroup.value.trim() });

async function run(action) {
  try {
    result.textContent = await action();
  } catch (error) {
    result.textContent = `Error: ${error.message}`;
  }
}

form.addEventListener('submit', (event) => {
  event.preventDefault();
  void run(async () => {
    const { path } = await WidgetImageStore.save({
      ...fileOptions(),
      base64: base64.value.trim(),
      format: format.value,
      quality: quality.value === '' ? undefined : quality.valueAsNumber,
      resize: resize.checked,
    });
    return `Saved to ${path}`;
  });
});

const actions = {
  delete: async () => {
    const options = fileOptions();
    await WidgetImageStore.delete(options);
    return `Deleted ${options.filename}`;
  },
  'delete-except': async () => {
    const options = fileOptions();
    await WidgetImageStore.deleteExcept({ appGroup: options.appGroup, keep: [options.filename] });
    return `Deleted other images, kept ${options.filename} if present.`;
  },
  list: async () => {
    const { files } = await WidgetImageStore.list({ appGroup: appGroup.value.trim() });
    return files.length ? files.join('\n') : 'No images found.';
  },
  exists: async () => {
    const options = fileOptions();
    const { exists } = await WidgetImageStore.exists(options);
    return exists ? `Found ${options.filename}` : `No image named ${options.filename}`;
  },
  'get-path': async () => {
    const { path } = await WidgetImageStore.getPath(fileOptions());
    return path;
  },
};

for (const button of form.querySelectorAll('[data-action]')) {
  button.addEventListener('click', () => void run(actions[button.dataset.action]));
}
