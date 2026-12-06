<div align="center">

<img src="assets/brand/dejavu-music-icon.png" alt="Deja Vu Music app icon" width="112">

# Deja Vu Music

### A music player for old iPhones

_Native UIKit, gapless, built for 32-bit iPhones_

![iOS 5.1–10](https://img.shields.io/badge/iOS-5.1--10-007aff?style=for-the-badge&logo=apple&logoColor=111111)
![armv7](https://img.shields.io/badge/armv7-007aff?style=for-the-badge&logoColor=111111)
![Objective-C](https://img.shields.io/badge/objective--c-fb7a86?style=for-the-badge&logoColor=111111)
![FFmpeg](https://img.shields.io/badge/ffmpeg_7.1-f472b6?style=for-the-badge&logo=ffmpeg&logoColor=111111)
![Cydia](https://img.shields.io/badge/cydia-3a3a3a?style=for-the-badge&logoColor=111111)
[![MIT licence](https://img.shields.io/badge/mit_licence-fde4ec?style=for-the-badge&logoColor=111111)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Dev-in-the-BM/Groovelet-iOs-5?style=for-the-badge&label=release&labelColor=f5f1ec&color=f5f1ec)](https://github.com/Dev-in-the-BM/Groovelet-iOs-5/releases/latest)
[![Support the original author](https://img.shields.io/badge/ko--fi-support_the_original_author-ffb347?style=for-the-badge&logo=ko-fi&logoColor=111111)](https://ko-fi.com/stivengjekaj)

<p align="center">
  <a href="#overview"><b>Overview</b></a> |
  <a href="#install"><b>Install</b></a> |
  <a href="#put-music-on-the-phone"><b>Music</b></a> |
  <a href="#build"><b>Build</b></a> |
  <a href="docs/architecture.md"><b>Architecture</b></a> |
  <a href="docs/ios-5.1-backport.md"><b>Build and Compatibility</b></a>
</p>

</div>

---

> [!NOTE]
> **Deja Vu Music 1.0.5** plays MP3, AAC, ALAC, WAV, AIFF, FLAC, Opus,
> Vorbis, APE, and WavPack with no gap between the tracks. It has a library
> of artists, albums, and songs, playlists, ReplayGain, and upload over
> Wi-Fi. Current verification status is in [STATUS.md](STATUS.md), and the
> active compatibility checklist is in [TASKS.md](TASKS.md).

Deja Vu Music is a fork of [Groovelet](https://github.com/Stiven-Gjekaj/Groovelet/),
originally created by [Stiven Gjekaj](https://github.com/Stiven-Gjekaj). This
fork builds on his original music player; the original author and project are
credited here, and the MIT license is retained.

---

## Screenshots

These screenshots show the current Deja Vu Music interface. They are stored in
`assets/screenshots/`.

<table>
<tr>
<td width="33%" valign="top">
<img src="assets/screenshots/albums.png" alt="Deja Vu Music Albums screen with a searchable album grid, mini player, and tab bar">
<p align="center"><i>Albums</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/player.png" alt="Deja Vu Music Now Playing screen with album art, track details, seek bar, and playback controls">
<p align="center"><i>Now Playing</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/playlist.png" alt="Deja Vu Music playlist with Play and Shuffle buttons and song rows">
<p align="center"><i>Playlist</i></p>
</td>
</tr>
</table>

The current package targets armv7, with an iOS 5.1 minimum and compatibility
work through iOS 10. The 1.0.5 package is installed on an iPhone 5c running
iOS 10.3.3; package launch and the latest iOS 5.1.1 check are still pending. See
[`STATUS.md`](STATUS.md) and [`docs/ios-5.1-backport.md`](docs/ios-5.1-backport.md).

## Overview

**Deja Vu Music**, previously branded Groovelet and Replay Music in this fork,
is a UIKit player for jailbroken 32-bit iPhones and iPods. It keeps an iOS 5.1
deployment target and includes compatibility work through iOS 10. The
interface retains a legacy appearance on iOS 5–6 and adapts to iOS 7–10 with a
modern layout, standard Apple blue accents, and a Light/Dark appearance setting.

The app plays the files that you put on the phone. It does not read the
iPod library of iTunes, and it uses no network except the upload page on
your own Wi-Fi.

iOS 6 cannot play FLAC, Opus, Vorbis, APE, or WavPack. The app has an
audio-only build of FFmpeg for these formats, and it uses the decoders of
iOS for the others. All formats go through one audio output, so one track
goes into the next with no gap.
[docs/architecture.md](docs/architecture.md) tells how.

## Features

- A customizable, reorderable bottom bar with up to five of Artists, Albums,
  Songs, Folders, Playlists, and Search
- A top-bar More page for unselected library destinations, Upload, and Settings
- A grid of the album art, and a page for each album
- Search across songs, artists, and albums, plus a search box on each list and
  an index of letters
- A compact Shuffle button beside Search in Songs; tapping Search expands it
  across the row
- A refreshed Now Playing screen with smaller album art, rounded playback
  controls, and a compact row for Shuffle, Queue, Favorites, Repeat, and More
- Optional 7-second rewind and forward controls, placed outside the main
  Previous/Play/Next controls
- A Favorites playlist; tap the heart in Now Playing to add or remove the
  current song
- Tap the artist or album name in Now Playing to open its library page
- A mini player above the tabs; modern systems follow the selected Light/Dark
  appearance, while iOS 5–6 retain their legacy look
- Gapless play, shuffle, repeat all, and repeat one
- A queue with Play Next, Add to Queue, always-available reordering, and
  removal from a long-press action
- Playlists that you make, M3U files, and the automatic playlists Recently
  Added, Most Played, and Recently Played
- ReplayGain from the tags, for each track or each album
- A sleep timer: 15, 30, or 45 minutes, 1 hour, or the end of the track
- The lock screen shows the art, and the headphone buttons work
- Play continues when the screen locks, and stops when the headphones come
  out
- AirPlay
- The queue and the place come back after a restart
- Upload over Wi-Fi, and "Open in Deja Vu Music" from other apps
- Delete a track, an album, or a folder from the phone
- Folders, to see the files as they are on disk
- Open `groovelet://` links from other apps or a shell:
  `groovelet://play?path=PATH`, `groovelet://pause`, `groovelet://resume`,
  `groovelet://next`, `groovelet://previous`, `groovelet://seek?t=SECONDS`,
  `groovelet://sleep?t=SECONDS`, and `groovelet://open?name=albums`

The original Groovelet 1.0.0 was checked on an iPhone 4S with iOS 6.1.3.

## Install

You need an armv7 jailbroken iPhone or iPod touch running iOS 5.1 or later.

1. Download the `.deb` file from the
   [latest release](https://github.com/Dev-in-the-BM/Groovelet-iOs-5/releases/latest).
2. Copy it to the phone, for example with `scp` to `/tmp/`.
3. On the phone, as root: `dpkg -i /tmp/quest.devinthebm.dejavu.music_*.deb`.

The Deja Vu Music icon appears on the home screen. To remove the app:
`dpkg -r quest.devinthebm.dejavu.music`.

On iOS 7 or later, or with an APT that has TLS 1.2, you can also add the
Cydia source `https://stiven-gjekaj.github.io/cydia/`. Cydia then shows the
updates. Cydia on iOS 6 cannot read it, because its APT stops at TLS 1.0
and GitHub accepts only TLS 1.2. See
[the repository](https://github.com/Stiven-Gjekaj/cydia).

## Put music on the phone

The music is in `/var/mobile/Media/Groovelet`. Each folder and file there
shows in the app. The app reads the tags and the art in the files, or an
image named `cover`, `folder`, `front`, or `albumart` in the folder.

- **Over Wi-Fi:** open More, then Upload over Wi-Fi. Open the address that
  the screen shows in a browser on a computer on the same network, and drop
  files or folders on the page. The page works only while the screen is
  open.
- **Over USB:** copy the files into `Groovelet` with an AFC tool, for
  example iFunBox, iMazing, 3uTools, or `afcclient` of libimobiledevice.
  iTunes File Sharing does not show an app in `/Applications`.
- **From another app:** use "Open in Groovelet" in Mail, Safari, or another
  app. The file goes into `Imported`.
- **Over SSH:** `scp -r Album iphone4s:/var/mobile/Media/Groovelet/`

An M3U or M3U8 file in the music directory shows as a playlist.

## Build

This iOS 5.1 branch builds on Linux with Clang and cctools-port, and targets
armv7 using the iOS 9.3 SDK. The full reproducible setup and USB install steps
are in [`docs/ios-5.1-backport.md`](docs/ios-5.1-backport.md).

Download `iPhoneOS9.3.sdk.tar.xz` from
[theos/sdks](https://github.com/theos/sdks/releases), unpack it into
`sdks/iPhoneOS9.3.sdk`, and run `./fix-sdk.sh`. Neither the SDK nor generated
toolchain binaries are tracked by Git. On Linux, build the pinned linker once
with `scripts/toolchain.sh`, then build with:

```sh
TOOLCHAIN="$PWD/build/apple-toolchain/bin"
export IOS_LD="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ld"
export IOS_AR="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ar"
export IOS_RANLIB="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ranlib"
scripts/app.sh
```

Available commands:

| Command | Result |
| ------- | ------ |
| `scripts/app.sh` | `build/Deja Vu Music.app`. It builds FFmpeg first when necessary. |
| `scripts/deb.sh` | The Cydia package in `build/` |
| `scripts/test.sh` | The tests, on the Mac |
| `scripts/test.sh --phone` | The tests, on the phone, also the audio tests |
| `scripts/install.sh` | Builds, copies, signs, and registers the app. Set `IOS_DEVICE=ipod` to use the USB SSH tunnel; tap the SpringBoard icon to launch. |
| `scripts/install.sh --debug` | The same, with the debug links of `src/ui/GLDebug.h` |
| `scripts/toolchain.sh` | Builds the pinned cctools-port tools into `build/apple-toolchain/` |
| `scripts/ffmpeg.sh` | The audio decoders of FFmpeg for the phone |
| `scripts/samples.sh` | Sample music in each format, copied to the phone |
| `scripts/bigsamples.py` | A library of many short files, to measure the speed |
| `scripts/icons.sh` | The icon, the launch images, and the tab icons |

The installer defaults to the SSH alias `iphone4s`; override it with
`IOS_DEVICE=ipod`. For the tested USB setup, use `idevice_id -l`, start
`iproxy 2222 22 -u DEVICE_UDID`, and configure the `ipod` SSH alias as
`root@127.0.0.1:2222`. See the backport guide for exact steps. The old device
has no `open` command, so the installer does not attempt to launch the app.

`build.sh` builds one armv7 binary. It compiles with ARC and links without
ARC, and all code is in ARM mode (`-marm`). The new Apple linker makes Thumb
code that crashes on iOS 6 before `main` starts.

To run a tool on the phone:

```
./build.sh build/X probe/X.m -framework Foundation
scp build/X iphone4s:/tmp/
ssh iphone4s 'ldid -S /tmp/X && /tmp/X'
```

`probe/` holds three tools: `shot.m` saves a screenshot, `cpu.m` measures
the CPU use of a process, and `library.m` measures the queries of the
library. To play from a shell on the phone, use the `groovelet://` links
with `uiopen`.

## Support

To support the original Groovelet author, visit his Ko-fi page.

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/stivengjekaj)

## Licence

MIT. See [LICENSE](LICENSE). Groovelet uses FFmpeg under the LGPL 2.1 and the
Inter font under the SIL Open Font License 1.1. The texts are in
[licenses/](licenses).
