# 🖼️ capacitor-widget-image-store

[![npm](https://img.shields.io/npm/v/capacitor-widget-image-store)](https://www.npmjs.com/package/capacitor-widget-image-store)
[![bundle size](https://img.shields.io/bundlephobia/minzip/capacitor-widget-image-store)](https://bundlephobia.com/result?p=capacitor-widget-image-store)
[![License: MIT](https://img.shields.io/npm/l/capacitor-widget-image-store)](./LICENSE)
[![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-orange)](#-platform-behavior)
[![Capacitor](https://img.shields.io/badge/capacitor-9.x-blue)](https://capacitorjs.com/)

A Capacitor plugin that saves base64-encoded images as local files your iOS and Android widgets can read. The API also supports resizing, listing, looking up, and deleting images.

## Compatibility

| Plugin version | Capacitor | iOS | Android |
| --- | --- | --- | --- |
| `9.x` | `9.x` | iOS 16 or later | API 26 or later |
| `8.x` | `8.x` | iOS 15 or later | API 24 or later |

For a Capacitor 9 project, use Node.js 24 or later, Xcode 27 or later for iOS, and Android SDK 37 with Android Studio 2026.1.4 or later for Android. See the [Capacitor 9 upgrade guide](https://capacitorjs.com/docs/updating/9-0).

## 🚀 Install

```bash
npm install capacitor-widget-image-store@^9
npx cap sync
```

For Capacitor 8 projects, install `capacitor-widget-image-store@^8`. See [CHANGELOG.md](./CHANGELOG.md) for release history.

## 📱 Platform Behavior

### iOS

- Enable the **App Groups** capability on the app and widget targets. Assign both the same group, such as `group.com.example.app`, and pass it as `appGroup` in every call.
- The plugin writes to that App Group container. In your widget, resolve the group with `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:)` and append the filename.
- Swift Package Manager is used by the example. Existing Capacitor 9 CocoaPods apps can install the plugin from `node_modules` through the Capacitor CLI.

### Android

- The plugin writes to the app's internal `filesDir`. An Android widget in the same app can access those files without an external storage permission.
- Pass an `appGroup` string for the shared TypeScript API. Android ignores its value.

Both platforms limit `list` and `deleteExcept` to files with `.jpg`, `.jpeg`, `.png`, or `.webp` extensions. `deleteExcept` removes matching files in the storage directory unless their filenames are in `keep`.

Android supports WebP output. On iOS, WebP output depends on the system's ImageIO encoder and returns `Image conversion failed` when the encoder is unavailable. Use PNG or JPEG output on iOS for broad compatibility.

## Usage

```ts
import { WidgetImageStore } from 'capacitor-widget-image-store';

const appGroup = 'group.com.example.app';
const filename = 'widget.png';
const { path } = await WidgetImageStore.save({
  appGroup,
  filename,
  base64: imageBase64,
  format: 'png',
  resize: true,
});

const { exists } = await WidgetImageStore.exists({ appGroup, filename });
```

Use a plain filename with an extension that matches the output format. The [example app](./example-app) exercises all six methods on iOS and Android.

## 📘 API

<docgen-index>

* [`save(...)`](#save)
* [`delete(...)`](#delete)
* [`deleteExcept(...)`](#deleteexcept)
* [`list(...)`](#list)
* [`exists(...)`](#exists)
* [`getPath(...)`](#getpath)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

Capacitor plugin interface for saving, deleting and listing images.

### save(...)

```typescript
save(options: WidgetImageStoreSaveOptions) => Promise<{ path: string; }>
```

Saves a base64 image to storage.

| Param         | Type                                                                                |
| ------------- | ----------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestoresaveoptions">WidgetImageStoreSaveOptions</a></code> |

**Returns:** <code>Promise&lt;{ path: string; }&gt;</code>

--------------------


### delete(...)

```typescript
delete(options: WidgetImageStoreFileOptions) => Promise<void>
```

Deletes a previously saved image.

| Param         | Type                                                                                |
| ------------- | ----------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestorefileoptions">WidgetImageStoreFileOptions</a></code> |

--------------------


### deleteExcept(...)

```typescript
deleteExcept(options: WidgetImageStoreDeleteExceptOptions) => Promise<void>
```

Deletes all images from storage except for the ones explicitly listed in `keep`.

This is useful for cleaning up unused images after refreshing or regenerating widget data.

| Param         | Type                                                                                                |
| ------------- | --------------------------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestoredeleteexceptoptions">WidgetImageStoreDeleteExceptOptions</a></code> |

--------------------


### list(...)

```typescript
list(options: WidgetImageStoreListOptions) => Promise<{ files: string[]; }>
```

Lists all saved image filenames.

| Param         | Type                                                                                |
| ------------- | ----------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestorelistoptions">WidgetImageStoreListOptions</a></code> |

**Returns:** <code>Promise&lt;{ files: string[]; }&gt;</code>

--------------------


### exists(...)

```typescript
exists(options: WidgetImageStoreFileOptions) => Promise<{ exists: boolean; }>
```

Checks if the given image exists.

| Param         | Type                                                                                |
| ------------- | ----------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestorefileoptions">WidgetImageStoreFileOptions</a></code> |

**Returns:** <code>Promise&lt;{ exists: boolean; }&gt;</code>

--------------------


### getPath(...)

```typescript
getPath(options: WidgetImageStoreFileOptions) => Promise<{ path: string; }>
```

Returns the full path to the image file.

| Param         | Type                                                                                |
| ------------- | ----------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#widgetimagestorefileoptions">WidgetImageStoreFileOptions</a></code> |

**Returns:** <code>Promise&lt;{ path: string; }&gt;</code>

--------------------


### Interfaces


#### WidgetImageStoreSaveOptions

Options for saving an image to storage.

| Prop           | Type                                                                                | Description                                                                                                                                                                                                                                                                                                                                                                                                      |
| -------------- | ----------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`base64`**   | <code>string</code>                                                                 | Base64 encoded image string, optionally with data URL prefix                                                                                                                                                                                                                                                                                                                                                     |
| **`filename`** | <code>string</code>                                                                 | Filename to store the image under (e.g. `example.jpg`)                                                                                                                                                                                                                                                                                                                                                           |
| **`appGroup`** | <code>string</code>                                                                 | App Group ID (iOS), ignored on Android                                                                                                                                                                                                                                                                                                                                                                           |
| **`resize`**   | <code>boolean</code>                                                                | Whether to resize image to max 1024px before saving (optional)                                                                                                                                                                                                                                                                                                                                                   |
| **`format`**   | <code><a href="#widgetimagestoreimageformat">WidgetImageStoreImageFormat</a></code> | Output format strategy. - Omitted or `auto`: chooses based on explicit source type when available and preserves alpha when needed - `jpeg` / `jpg`, `png`, `webp`: forces a concrete format If `filename` includes an extension, it must match the resolved output format. Filenames without an extension are allowed. WebP output depends on the platform encoder. Use PNG or JPEG for broad iOS compatibility. |
| **`quality`**  | <code>number</code>                                                                 | Compression quality between 0 and 1. Used by lossy formats (`jpeg` and lossy `webp`), ignored by `png`. Defaults to `0.85`.                                                                                                                                                                                                                                                                                      |


#### WidgetImageStoreFileOptions

Options for deleting an image.

| Prop           | Type                | Description                            |
| -------------- | ------------------- | -------------------------------------- |
| **`filename`** | <code>string</code> | Filename of the image to delete        |
| **`appGroup`** | <code>string</code> | App Group ID (iOS), ignored on Android |


#### WidgetImageStoreDeleteExceptOptions

Options for deleting all images except specific ones.

| Prop           | Type                  | Description                                                  |
| -------------- | --------------------- | ------------------------------------------------------------ |
| **`keep`**     | <code>string[]</code> | List of filenames to keep. All other images will be deleted. |
| **`appGroup`** | <code>string</code>   | App Group ID (iOS), ignored on Android.                      |


#### WidgetImageStoreListOptions

Options for listing all saved images.

| Prop           | Type                | Description                            |
| -------------- | ------------------- | -------------------------------------- |
| **`appGroup`** | <code>string</code> | App Group ID (iOS), ignored on Android |


### Type Aliases


#### WidgetImageStoreImageFormat

<code>'auto' | 'jpeg' | 'jpg' | 'png' | 'webp'</code>

</docgen-api>
