# Contributing

## Develop and verify

Use Node.js 24 or later. For native builds, install the [Capacitor 9 toolchain](https://capacitorjs.com/docs/updating/9-0), including Android SDK 37 and Xcode 27 or later. Install SwiftLint on macOS with `brew install swiftlint`.

```bash
npm ci
npm run lint
npm run verify
```

- `npm run build` generates the API reference and compiles the ESM, CommonJS, and browser bundles.
- `npm run verify:android` runs the Android library build and tests.
- `npm run verify:ios` builds the Swift package for iOS.
- `npm run fmt` applies the configured TypeScript, Java, and Swift formatting.

See the [example app guide](./example-app/README.md) for running the plugin on a device or simulator.

## Release

1. Update `package.json`, regenerate `package-lock.json`, and record the changes in [CHANGELOG.md](./CHANGELOG.md). In `example-app/`, run `npm install --package-lock-only capacitor-widget-image-store@file:..` to refresh the locked version of the local plugin.
2. Run `npm run build` and inspect `npm pack --dry-run`. Confirm the example builds and exercise the plugin methods in both native apps, including an Android release built with R8.
3. After the release commit lands on `main`, tag it with `v` followed by the package version and push the tag. For 9.0.0, use `git tag v9.0.0` and `git push origin v9.0.0`.

The [Release workflow](./.github/workflows/release.yml) validates the tag version and publishes the tarball tested by CI. Configure an npm trusted publisher for the `kisimediaDE/capacitor-widget-image-store` GitHub repository and the `release.yml` workflow, or provide a granular publish token as the repository's `NPM_TOKEN` secret.
