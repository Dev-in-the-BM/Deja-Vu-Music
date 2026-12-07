# Current status

Updated 2026-12-06.

## Adaptive UI modernization

The app is now branded Deja Vu Music and bundles/packages as
`quest.devinthebm.dejavu.music`. The new package replaces the earlier
`quest.devinthebm.replaymusic` and `io.github.stivengjekaj.groovelet` packages.
The README identifies this as a fork of Groovelet by Stiven Gjekaj and uses
the original screenshots from `assets/screenshots/` with clear captions.
The `groovelet://` and `replaymusic://` URL schemes remain available, and
`dejavumusic://` is added. On first launch, saved appearance, skip-button,
library-folder, and tab preferences are imported from the previous app domains.

`GLTheme` now selects a Legacy profile on iOS 5–6 and a Modern profile on
iOS 7–10. The modern bars are opaque and follow the selected Light/Dark
palette; Apple's standard iOS blue is used for controls, selected tabs, and interaction
accents. Search bars, section indexes, table separators, selection backgrounds,
and keyboards follow the selected palette. `GLPrompt` centralizes alert,
action-sheet, and text-prompt presentation, resolving `UIAlertController` by
runtime class name so the iOS 5 binary does not require that class.

Now Playing uses the available view height on modern systems and keeps the
original fixed layout in the iOS 5 profile. The mini-player resizes its labels
and controls from its actual width, and tab content is sized through
`selectedViewController.view` rather than UIKit subview ordering. The upload
screen uses the additional height on newer iPhones. `Default-568h@2x.png` is a
640×1136 launch image and is included in the app bundle.

The modern profile now has a persistent Light/Dark appearance preference in
Settings, defaulting to Light and applying the palette throughout the app. The
accent now uses Apple's standard iOS blue in both modern and legacy profiles.
Other legacy colors remain intact. Library rows have more spacing and semibold
titles; Songs shows artist only as its secondary line and hides duration on
modern systems. The alphabet index uses the theme's muted secondary-text gray
across lists. High-use actions use icon-and-label buttons.

The latest Now Playing layout reduces album artwork to about 200 points on the
iPhone 5c, keeps Previous/Play/Next as the primary row, and places Shuffle,
Queue, Favorite, Repeat, and More below as compact icon buttons. Favorite
toggles the current song in a persistent Favorites playlist. Artist and album
names open their library pages. The optional 7-second controls sit at the
outside edges of the transport row and use simple double-triangle icons.
Play/Pause uses a rounded player glyph without a colored button background.
AirPlay is available from More. Songs has a compact Shuffle button beside a
collapsed Search field; tapping Search expands it across the row. The new app
icon uses the blue repeat-record mark with a counterclockwise arrow in
`assets/brand/dejavu-music-icon.png`.
The sleep timer stays under More. The queue keeps its reorder handle
continuously available while long-press handles removal.

The old Groovelet artwork in the app bundle has been replaced: icons, launch
images, and fallback album art now use the Deja Vu Music icon. `scripts/icons.sh`
regenerates these resources, including the 4-inch launch image. The modern Now
Playing artist and album labels have been moved closer to the song title; the
layout change has not yet been checked on-device.
The splash icon now has rounded corners, the shared search-field text boxes use
rounded corners, and the Now Playing heading text is hidden.

The Deja Vu Music app and Cydia package build with the existing iOS 9.3 SDK and
armv7 toolchain as version 1.0.5, package `quest.devinthebm.dejavu.music`, and
bundle `Deja Vu Music.app/ReplayMusic`. The minimum remains iOS 5.1. The package
replaces both earlier package IDs and imports saved preferences from either
prior app domain. Version 1.0.5 is installed on the iPhone 5c running iOS
10.3.3; dpkg reports `install ok installed`, and `ldid -e` reads the executable
entitlements. The app still needs to be opened for visual confirmation. The
iPod touch 3G was not connected for this build, so the iOS 5.1.1 check remains
open.

The screen-by-screen acceptance items are tracked in `TASKS.md`.

## iOS 10 compatibility work

The project owner confirmed that iOS 5.1 compatibility must remain. The app
still targets armv7, declares `MinimumOSVersion` 5.1, and the package still
depends on firmware 5.1 or later.

`src/ui/GLAppDelegate.m` implements the iOS 9+ incoming URL delegate
callback and forwards it, along with the iOS 5.1-era callback, to the same URL
handler. This covers imported file URLs and `groovelet://` commands; Deja Vu
Music also accepts `replaymusic://` and `dejavumusic://`.

The app built successfully on 2026-12-03 with the existing iOS 9.3 SDK and
armv7 toolchain. The build emitted warnings in the upstream visualizer code;
no build failure occurred.

The earlier Groovelet package on iPhone 5c (iOS 10.3.3, armv7s) crashed on
launch. Inspection found that package's executable was unsigned: the Linux host
had neither `ldid` nor `codesign`, and the package post-install script did not
sign it. The executable's `ldid -e` check failed before signing. The post-
install script now requires `ldid` and signs bundled dylibs and the main app
before running `uicache`; the package declares `ldid` as a dependency. The
corrected Groovelet deb was reinstalled on the iPhone, `ldid -e` succeeded, and
the owner confirmed that version opened. Replay Music 1.0.2 was installed on
2026-12-05 and its signature check passed. On 2026-12-05, the updated Deja Vu
Music 1.0.5 app was rebuilt and installed on the iPhone 5,3 (iOS 10.3.3) via
the USB `ipod` SSH alias; the install script signed it and ran `uicache`
successfully. Launch confirmation for this build remains pending.

The folder picker initially enumerated the app's sandbox container instead of
the phone's shared `/var/mobile/Media`. The app log showed a zero-file scan,
while the phone's music is under `/var/mobile/Media/Music`. `GLPaths` now uses
`/var/mobile` as its default path root, and the app is signed with
`com.apple.private.security.no-container` for iOS 10 jailbreaks that sandbox
apps in `/Applications`. This package change is built and installed; the owner
still needs to confirm that the picker shows the shared folders and can add
one. Broader iOS 10 playback, import, route, and upload checks remain pending.

## Cydia repository

The live Deja Vu Music Cydia source is `https://dev-in-the-bm.github.io/Cydia/`, published from the separate `Dev-in-the-BM/Cydia` repository. The repository contains the 1.0.5 `iphoneos-arm` package and is configured to deploy its generated `site/` through GitHub Pages Actions.

The initial source showed no package in Cydia because the generator advertised `Suite: stable` and `Components: main` in `Release`, but only wrote package indexes at the source root. The standard path `dists/stable/main/binary-iphoneos-arm/Packages.bz2` therefore returned 404. The generator now writes both root indexes and the standard distribution indexes. The user confirmed Deja Vu Music appeared in Cydia after refreshing the source. The build and verification workflow passed, and the live `Release`, package indexes, and `.deb` download returned 200.

The app README now points to the Cydia Pages URL. App source links and `packaging/control` use `https://github.com/Dev-in-the-BM/Deja-Vu-Music`; the existing 1.0.5 `.deb` still has its previous Homepage metadata, which only affects the details link. Keep the published 1.0.5 bytes unchanged and include the updated Homepage in a future version. Stock Cydia on older iOS may still need a TLS fix to connect to GitHub Pages.

## Device and build context

The iPod touch 3,1 on iOS 5.1.1 received the corrected package on 2026-12-03.
The package manager reports `install ok installed`; the app launched, scanned
146 files/tracks, displayed the Folders and Music views, and started playback
from the library. This confirms the iOS 5.1.1 launch, browsing, and playback
smoke check after the compatibility changes. It does not cover the remaining
iOS 10 checks below.

Build and install instructions are in `docs/ios-5.1-backport.md`. The active
compatibility checklist and current device verification notes are in
`TASKS.md` and `STATUS.md`.
