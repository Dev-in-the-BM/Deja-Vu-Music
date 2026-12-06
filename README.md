<div align="center">

<img src="assets/brand/dejavu-music-icon.png" alt="Deja Vu Music app icon" width="112">

# Deja Vu Music

### A music player for old iPhones and iPods.

_Native UIKit, gapless, built for 32-bit devices_

[![Release](https://img.shields.io/github/v/release/Dev-in-the-BM/Groovelet-iOs-5?style=for-the-badge&label=release&labelColor=f5f1ec&color=f5f1ec)](https://github.com/Dev-in-the-BM/Groovelet-iOs-5/releases/latest)
[![Support the Groovelet dev](https://img.shields.io/badge/ko--fi-support_the_Groovelet_dev-ffb347?style=for-the-badge&logo=ko-fi&logoColor=111111)](https://ko-fi.com/stivengjekaj)


---

Deja Vu Music is a fork of [Groovelet](https://github.com/Stiven-Gjekaj/Groovelet/), originally created by [Stiven Gjekaj](https://github.com/Stiven-Gjekaj). This fork builds on an older version of his music player that was MIT licensed.

---

## Screenshots

This is how Groovelet currently looks on the iPhone 5c:

<table>
<tr>
<td width="33%" valign="top">
<img src="assets/screenshots/playlists-view.png" alt="Deja Vu Music Playlists screen with a search field, user and automatic playlists, mini player, and tab bar">
<p align="center"><i>Playlists</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/songs-view.png" alt="Deja Vu Music Songs screen with search and Shuffle controls, alphabetical index, song rows, mini player, and tab bar">
<p align="center"><i>Songs</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/nowplaying.png" alt="Deja Vu Music Now Playing screen with album art, track details, seek bar, rounded transport controls, and a compact action bar">
<p align="center"><i>Now Playing</i></p>
</td>
</tr>
</table>

This is how Deja Vu Music looks on the iPod touch 3rd generation running iOS 5.1.1:

<table>
<tr>
<td width="33%" valign="top">
<img src="assets/screenshots/ipod-artists.png" alt="Deja Vu Music Artists screen on iPod touch 3rd generation running iOS 5.1.1">
<p align="center"><i>Artists</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/ipod-folders.png" alt="Deja Vu Music Folders screen on iPod touch 3rd generation running iOS 5.1.1">
<p align="center"><i>Folders</i></p>
</td>
<td width="33%" valign="top">
<img src="assets/screenshots/ipod-now-playing.png" alt="Deja Vu Music Now Playing screen on iPod touch 3rd generation running iOS 5.1.1">
<p align="center"><i>Now Playing</i></p>
</td>
</tr>
</table>

---

The current package targets armv7, with an iOS 5.1 minimum and compatibility
work through iOS 10.
It was tested on an iPhone 5c and iPod touch 3rd Generation.

## Overview

**Deja Vu Music**, is a music player for jailbroken 32-bit iPhones and iPods.
It keeps an iOS 5.1 deployment target and includes compatibility work through iOS 10.
The interface retains a legacy appearance on iOS 5–6 and adapts to iOS 7–10 with a modern layout, standard Apple blue accents, and a Light/Dark appearance setting.

The app plays the files that you put on the phone. It does not read the
iPod library of iTunes, and it uses no network except the upload page on
your own Wi-Fi.

iOS 6 cannot play FLAC, Opus, Vorbis, APE, or WavPack. The app has an
audio-only build of FFmpeg for these formats, and it uses the decoders of
iOS for the others.

## Features

- A customizable, reorderable bottom bar with up to five of Artists, Albums, Songs, Folders, Playlists, and Search
- A top-bar More page for unselected library destinations, Upload, and Settings
- A grid of the album art, and a page for each album
- Search across songs, artists, and albums, plus a search box on each list and an index of letters
- A compact Shuffle button beside Search in Songs; tapping Search expands it across the row
- A refreshed Now Playing screen with smaller album art, rounded playback
  controls, and a compact row for Shuffle, Queue, Favorites, Repeat, and More
- Optional 7-second rewind and forward controls, placed outside the main
  Previous/Play/Next controls
- A Favorites playlist; tap the heart in Now Playing to add or remove the current song
- Tap the artist or album name in Now Playing to open its library page
- A mini player above the tabs; modern systems follow the selected Light/Dark appearance, while iOS 5–6 retain their legacy look
- Gapless play, shuffle, repeat all, and repeat one
- A queue with Play Next, Add to Queue, always-available reordering, and removal from a long-press action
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
Cydia source `https://stiven-gjekaj.github.io/cydia/`. Cydia or Zebra then shows the updates. Cydia on iOS 6 cannot read it, because its APT stops at TLS 1.0 and GitHub accepts only TLS 1.2. See
[the repository](https://github.com/Stiven-Gjekaj/cydia).


## Support

To support the original Groovelet author, visit his Ko-fi page.

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/stivengjekaj)

## Licence

GPLv2. See [LICENSE](LICENSE). Deja Vu Music uses FFmpeg under the LGPL 2.1 and the
Inter font under the SIL Open Font License 1.1. The texts are in
[licenses/](licenses).

