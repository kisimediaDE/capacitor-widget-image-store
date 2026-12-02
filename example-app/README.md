# Widget Image Store example

The example runs all six plugin methods on Android and iOS. Use Node.js 24 or later and the [Capacitor 9 native toolchain](https://capacitorjs.com/docs/updating/9-0).

From the repository root, build the local plugin, install the example dependencies, and sync its native projects.

```bash
npm ci
npm run build
cd example-app
npm ci
npm run build
npx cap sync
```

The example installs a copy of the local plugin. After changing plugin code, rebuild the plugin at the repository root, then repeat `npm ci`, `npm run build`, and `npx cap sync` from the example directory.

## Android

Run `npx cap open android` and launch the app from Android Studio. To build the minified release APK, run `./gradlew :app:assembleRelease` inside `android/`. Sign the APK before installing it on a device.

## iOS

Run `npx cap open ios` and launch the `App` scheme from Xcode. For a physical device, select a signing team and configure an App Group for that team in **Signing & Capabilities**. Enter the same group in the example's App Group field. The checked-in entitlement uses `group.de.kisimedia.WidgetImageStore`.

## Try the plugin

1. Save the prefilled PNG and check that it appears under **List images**.
2. Select **Check if image exists** and **Get image path** for the saved filename.
3. Save a second PNG with another filename. Select **Delete other images** to keep the second image and remove the first.
4. Delete the remaining image and confirm the list is empty.

To test JPEG, choose the output format and change the filename extension to `.jpg`. On Android you can also choose WebP with a `.webp` filename. `npm start` serves the example interface in a browser. The storage API runs in the native apps.
