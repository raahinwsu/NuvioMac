<div align="center">

  <img src="composeApp/src/desktopMain/resources/icons/nuvio-app-icon-transparent.png" alt="MowooTv" width="160" />

  <h1>MowooTv</h1>

  <p>
    A power-efficient Apple Silicon (M-series) port of the open-source Nuvio desktop media app for macOS.
  </p>

</div>

## Download

Get the latest DMG from [Releases](https://github.com/raahinwsu/NuvioMac/releases/latest).

- **Mac with Apple Silicon (M1 or newer) only.** There are no Intel, Windows, or Linux builds.
- The app is not notarized by Apple, so the first launch is blocked by Gatekeeper. Drag **MowooTv** to Applications, then either right-click it and choose **Open**, or run:

  ```bash
  xattr -dr com.apple.quarantine /Applications/MowooTv.app
  ```

## What's different from upstream Nuvio

- **Battery-aware video rendering.** On battery or in Low Power Mode, mpv switches to cheaper scaling and dithering (close to its `fast` profile) and restores full quality on AC power.
- **HDR (EDR) only for HDR video.** Upstream requested HDR output for every video, which keeps XDR displays in a more power-hungry mode.
- **Hardware-accelerated stream decryption.** The bundled nettle 3.9.1 could not detect Apple Silicon crypto instructions on macOS and decrypted HTTPS streams in plain C. See [`native-patches/`](native-patches/).
- **Fewer timer wakeups** in the player controls.

On an M1 MacBook Air playing the same stream on battery, this cut the app's CPU use from about 50–56% to 34–38% of one core and GPU load from about 52% to 22–30%.

## Build from source

Requirements: an Apple Silicon Mac, Xcode Command Line Tools, JDK 17+, and the repository's Git LFS files.

```bash
git clone https://github.com/raahinwsu/NuvioMac.git
cd NuvioMac
```

Create `local.properties` (it is git-ignored) with the backend settings the app should use:

```properties
NUVIO_SUPABASE_URL=...
NUVIO_SUPABASE_ANON_KEY=...
```

Run the app:

```bash
./gradlew :composeApp:run
```

Package the DMG:

```bash
./scripts/build-macos-release-dmgs.sh
```

### Accelerated nettle

The runtime `libnettle.8.dylib` must be rebuilt with [`native-patches/nettle-3.9.1-darwin-arm64-detect.patch`](native-patches/nettle-3.9.1-darwin-arm64-detect.patch) to get hardware AES/GCM. Steps are in [`native-patches/README.md`](native-patches/README.md).

## Credits and license

MowooTv is a fork of [Nuvio Desktop](https://github.com/NuvioMedia/NuvioDesktop) by Nuvio Media and is not affiliated with or endorsed by them.

Licensed under the [GNU General Public License v3.0](./LICENSE).
