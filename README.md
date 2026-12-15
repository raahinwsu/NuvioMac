<div align="center">

  <img src="composeApp/src/desktopMain/resources/icons/nuvio-app-icon-transparent.png" alt="MowooTv" width="160" />

  <h1>MowooTv</h1>

  <p>
    A cooler, battery-friendlier build of the open-source Nuvio media app, made only for Macs with Apple Silicon.
  </p>

  [Download](https://github.com/raahinwsu/NuvioMac/releases/latest) · [What's improved](#whats-improved) · [MowooTv vs. official Nuvio](#mowootv-vs-official-nuvio) · [Build from source](#build-from-source)

</div>

## Download

Get the latest DMG from [Releases](https://github.com/raahinwsu/NuvioMac/releases/latest).

- **Apple Silicon Macs only (M1 or newer).** There are no Intel, Windows, or Linux builds.
- MowooTv isn't notarized by Apple, so macOS blocks the first launch. Drag **MowooTv** into Applications, then right-click it and choose **Open**, or run:

  ```bash
  xattr -dr com.apple.quarantine /Applications/MowooTv.app
  ```

- Sign in with your existing Nuvio account. MowooTv keeps its own settings, separate from the official app.

## What's improved

| Change | What it fixes | Where |
|---|---|---|
| **Battery-aware video rendering** | On battery or in Low Power Mode, the mpv video engine switches to cheaper scaling and dithering (close to mpv's `fast` profile), then goes back to full quality when you plug in. This is the main reason the GPU works about half as hard. | `composeApp/src/desktopMain/native/macos/player_bridge.mm` |
| **Hardware-accelerated stream decryption** | The bundled nettle 3.9.1 crypto library couldn't detect Apple Silicon's AES and PMULL instructions on macOS, so it decrypted every HTTPS stream in plain C. A small patch makes it ask macOS which instructions the chip has. | [`native-patches/`](native-patches/) |
| **HDR only for HDR video** | The player asked macOS for HDR (EDR) output for every video. On MacBook Pro XDR screens that keeps the display in a brighter, more power-hungry mode even for normal videos. Now it only asks for HDR content. | `player_bridge.mm` |
| **Smaller memory reserves** | The Java heap no longer keeps a 256 MB minimum (the app uses about 40 MB of it), the interface's GPU texture cache is capped at 96 MB instead of 256 MB, and the poster image cache at 128 MB instead of 256 MB. | `composeApp/build.gradle.kts`, `PlatformImageLoader.desktop.kt` |
| **Shared class archive (AppCDS)** | The release build records the ~17,000 Java classes the app loads at startup into an archive inside the app, and maps it at launch instead of loading each class into private memory. Together with Java 25's compact object headers, this takes about 80 MB off Java's memory. The 0.1.42 download included an archive too, but packaging changed the file times and Java ignored it; the build now checks that the packaged app accepts it. | `composeApp/build.gradle.kts`, `Main.kt`, `scripts/restore-macos-dmg-jar-times.sh` |
| **Calmer home banner** | Each slide of the home banner redraws much of the window. It now slides every 16 seconds on battery and every 12 plugged in (it was 8), and pauses while another app is in front. | `HomeHeroSection.kt` |
| **Less work during playback** | The player reports progress four times a second, and each report used to rebuild every control label, source, and episode list. The player screen now ignores reports where only the position changed. | `PlayerScreenRuntimeUi.kt` |
| **Fewer timer wakeups** | The player-controls refresh timer can now drift slightly, so macOS can group it with other wakeups. | `player_bridge.mm` |
| **Apple Silicon only** | Only an arm64 DMG is built; Intel, Windows, Linux, and mobile packaging are gone. | `scripts/build-macos-release-dmgs.sh` |

## MowooTv vs. official Nuvio

All apps played the same stream on an **M1 MacBook Air (8 GB) on battery**, with Low Power Mode off and only one app open at a time. Each figure is from about 30 seconds of sampling with `top`, `ioreg`, `footprint`, and `sample`, a few minutes after launch. This table compares official Nuvio 0.1.42-alpha with MowooTv 0.1.42-alpha.

| Measurement | Official Nuvio 0.1.42-alpha | **MowooTv** | Change vs. Nuvio | Harbor (for reference) |
|---|---|---|---|---|
| App CPU (% of one core) | 50–56% | **30–38%** | about **⅓ less** | 77–90% |
| Energy Impact (Activity Monitor) | 51–57 | **34–40** | about **⅓ less** | 77–90 |
| GPU busy | 51–53% | **17–18%** | about **⅔ less** | 49–54% |
| Memory while playing | ~1.35 GB | **~1.0–1.2 GB** | about **20% less** | ~0.9 GB |
| Time spent decrypting the stream (profile samples) | ~1,290 | **~10–25** | practically gone | — |
| WindowServer CPU | ~26% | ~19–26% | no real change | ~22% |
| Thermal throttling | none | none | — | none |

Notes:

- This is a rough comparison, not a lab benchmark. The runs sampled different points in the video, so treat the numbers as approximate. Every MowooTv measurement moved in the same direction.
- MowooTv's CPU is a few points higher for about the first minute after launch, while Java compiles the app's most-used code, then settles.
- Activity Monitor's Energy Impact mostly reflects CPU, so it understates the GPU savings. On a fanless MacBook Air, GPU load turns directly into heat.
- Plugged in, MowooTv switches back to full-quality video scaling, so GPU load and memory rise to about official Nuvio's level (about 50% GPU and 1.4 GB).
- Video decoding is on Apple's hardware decoder in all three apps.
- Harbor's CPU includes a separate background process that generates seek-bar thumbnails. Harbor is built in Rust on macOS's own web view, with no Java runtime, which is why it uses less memory.
- The HDR change doesn't affect the MacBook Air, which has no HDR display, so it isn't part of these numbers.

## 0.1.44-beta vs. 0.1.42-alpha

MowooTv 0.1.44-beta includes Nuvio Desktop 0.1.44-beta. These runs alternated between the two MowooTv releases on the same M1 MacBook Air.

| Measurement | 0.1.42-alpha | **0.1.44-beta** |
|---|---|---|
| Home screen on battery, CPU | 3.9–4.1% | **1.2–1.9%** ¹ |
| Home screen on battery, app in the background, CPU | 3.9% | **1.3%** ¹ |
| Home screen plugged in, CPU | 4.3–5.3% | 4.7–4.9% |
| Home screen plugged in, memory | 690–732 MB | **626–664 MB** |
| Movie on battery, CPU | 37% | 34% ² |
| Movie on battery, GPU | 22% | 23–26% ² |
| Movie on battery, memory | ~1.23 GB | **~1.07 GB** ² |

¹ Measured on a build from just before the class archive fix.

² Two samples of the published release in one sitting, taken separately from the 0.1.42-alpha run and not matched to the same scene. The lower GPU figure is from an earlier build with the same player code, matched to the same scene. Treat CPU and GPU as about the same; the memory drop is larger than the usual variation.

## Build from source

Requirements: an Apple Silicon Mac, Xcode Command Line Tools, JDK 17+, and the repository's Git LFS files.

```bash
git clone https://github.com/raahinwsu/NuvioMac.git
cd NuvioMac
```

Create `local.properties` (it's ignored by git) with the backend settings the app should use:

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

To get the decryption speed-up in your own build, rebuild `libnettle.8.dylib` with the patch, following [`native-patches/README.md`](native-patches/README.md).

## Credits and license

MowooTv is a fork of [Nuvio Desktop](https://github.com/NuvioMedia/NuvioDesktop) by Nuvio Media. It isn't affiliated with or endorsed by them. Accounts, sync, and supporter membership are Nuvio's services.

Licensed under the [GNU General Public License v3.0](./LICENSE).
