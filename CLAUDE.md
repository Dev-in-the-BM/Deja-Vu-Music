# Project notes

Deja Vu Music is a fork of [Groovelet](https://github.com/Stiven-Gjekaj/Groovelet/),
originally created by Stiven Gjekaj; Replay Music was an intermediate name in
this checkout. It is a native Objective-C music player for jailbroken, 32-bit
iPhones and iPods. This checkout keeps the
iOS 5.1 minimum while improving behavior on newer supported runtimes, including
iOS 10. It installs as a system app under `/Applications`; package scripts use
the device's jailbreak tools for signing and registration. Its bundle and
package ID is `quest.devinthebm.dejavu.music`; the package replaces
the former `quest.devinthebm.replaymusic` and
`io.github.stivengjekaj.groovelet` packages.

## Current UI work

- `src/ui/GLTheme.h/.m` owns the Legacy iOS 5–6 palette and Modern iOS 7–10
  Light/Dark palettes. The accent is Apple's standard iOS blue in both profiles.
- `src/ui/GLNowPlayingViewController.m` owns the compact player layout, footer
  actions, optional 7-second skip buttons, Favorites heart, and tappable artist
  and album labels. AirPlay is opened from the More menu, and optional skip
  controls flank the standard Previous/Play/Next controls. Favorites are a
  normal user playlist in `GLLibrary`, so no database schema change is needed.
  Skip visibility is a saved `GLSettings` preference.
- `src/ui/GLSongsViewController.m` puts a compact Shuffle button beside the
  Search field; tapping Search expands it across the row. `GLListViewController`
  provides the subclass header, width, and initial-offset hooks.
- `src/ui/GLMiniPlayer.m` and the Now Playing controller both observe theme
  changes and repaint, including when the player is already presented.
- `src/core/GLSettings.m` imports appearance, ReplayGain, skip-button, folder,
  and tab preferences from the Replay Music and Groovelet preference domains
  once when Deja Vu Music first launches. Keep that migration before
  `GLApplyTheme()` in the app launch sequence.
- `src/core/GLLink.m` accepts `dejavumusic://` plus the prior `replaymusic://`
  and `groovelet://` links. Keep all three URL schemes in `resources/Info.plist`.

The 2026-12-05 Deja Vu Music package builds for armv7/iOS 5.1. The latest UI
changes include rounded player glyphs, double-triangle 7-second seek controls,
a compact Songs Shuffle/Search row, a redesigned app icon with the reversed
arrow, and standard Apple blue. Version 1.0.5 with
bundle/package ID `quest.devinthebm.dejavu.music` is installed on the iPhone 5c;
visual confirmation is pending. See
`STATUS.md` and `TASKS.md` for the exact state.

`assets/brand/dejavu-music-icon.png` is the current icon source. Regenerate the
legacy and modern app icons, launch images, and no-art cover with
`scripts/icons.sh`; it writes the generated PNGs under `resources/`. The modern
Now Playing layout keeps the artist and album buttons close beneath the title.

## Compatibility policy

- Preserve iOS 5.1 support unless the project owner changes that requirement.
- The app is built for armv7 with the iOS 9.3 SDK. The bundle's
  `MinimumOSVersion` and Debian firmware dependency are both 5.1.
- Add newer delegate/API entry points alongside legacy ones when that keeps
  both OS ranges working. Share implementation between the entry points.
- A successful cross-compile is not proof of runtime compatibility. Record
  device checks separately and do not claim iOS 10 behavior is verified until
  it has been exercised on an iOS 10 device.

## Cydia distribution

- The app source repository is `Dev-in-the-BM/Deja-Vu-Music`; the package source is the separate `Dev-in-the-BM/Cydia` repository.
- The Cydia source URL is `https://dev-in-the-bm.github.io/Cydia/`. `packaging/control` supplies the package metadata; `scripts/deb.sh` builds the `.deb`.
- The Cydia repository generator publishes both flat root indexes and standard `dists/stable/main/binary-<architecture>/` indexes. Keep both layouts: Cydia may request the distribution path implied by the `Release` fields.
- Publish packages with a new, higher Debian version and retain previous package files. Do not replace the bytes for a published version. The 1.0.5 installer retains its old `Homepage` field; the source control file now uses the current app repository URL for a future package build.
- GitHub Pages requires modern TLS. Older stock Cydia clients may need a TLS fix or a newer APT client to fetch the source.

## Code map

- `src/ui/GLAppDelegate.m`: app lifecycle, tabs, deep links, and imported files.
  Incoming URL entry points should forward to `handleOpenURL:`.
- `src/audio/GLAudioPlayer.m`, `src/core/GLRenderer.m`, and
  `src/core/GLDecoder.h`: audio session, AudioQueue output, rendering, and
  decoder interface.
- `src/core/`: library, scanning, tags, persistence, playlists, file paths,
  and other model behavior.
- `src/ui/`: UIKit screens and navigation.
- `src/ui/GLTheme.h/.m`: Legacy (iOS 5–6) and Modern (iOS 7–10) appearance
  profiles, persistent Light/Dark styling, Apple's standard blue accent, and
  reusable table/search styling. Modern list cells add room around artwork and
  text; key actions use explicit icon-and-label controls.
- `src/ui/GLIcons.h/.m`: shared vector icons for playback and modern bar actions.
- `src/ui/GLPrompt.h/.m`: shared alert, action-sheet, and text-prompt API. Newer
  alert classes are resolved dynamically so the iOS 5.1 runtime can load the
  same executable.
- `resources/Info.plist`: Deja Vu Music app identity, URL/document declarations,
  background audio mode, and minimum OS. The executable is `ReplayMusic` in
  `Deja Vu Music.app`; deployment remains iOS 5.1.
- `packaging/` and `scripts/`: jailbroken-device package and build/install
  workflow. `packaging/postinst` signs the installed app with device-side
  `ldid` and `resources/Groovelet.entitlements.plist` before asking SpringBoard
  to register it; Linux hosts may lack a usable Apple code-signing tool. The
  no-container entitlement and explicit `/var/mobile` paths address shared
  Media access on iOS 10 jailbreaks that sandbox `/Applications` apps; confirm
  folder enumeration on-device after changing either path or entitlement.

See `docs/architecture.md` for design details,
`docs/ios-5.1-backport.md` for build and install recovery, `TASKS.md` for the
active checklist, and `STATUS.md` for current device verification.
