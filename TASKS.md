# Tasks

## Adaptive iOS 7–10 appearance while preserving iOS 5.1

- [x] Identify Deja Vu Music as a Groovelet fork and credit original author
  Stiven Gjekaj in the README.
- [x] Add centralized Legacy (iOS 5–6) and Modern (iOS 7–10) appearance
  selection in `GLTheme`, including opaque dark bars, correct tint semantics,
  readable status content, and restrained table styling.
- [x] Centralize alerts, action sheets, and text prompts. Use
  `UIAlertController` when it exists and the legacy UIKit classes otherwise,
  without a static iOS 8 class reference.
- [x] Adapt Now Playing to view bounds on modern iOS, including status-bar
  spacing and larger artwork on the 4-inch screen; preserve the prior fixed
  player layout on iOS 5.
- [x] Lay out the mini-player and tab content from public controller/view
  references and actual bounds.
- [x] Add the 640×1136 iPhone 5 launch image and launch-image declaration.
- [x] Apply the shared dark search, keyboard, separator, and selection styling
  to the library and secondary list screens.
- [x] Give modern list rows more spacing and larger album art, and style
  high frequency actions as clear icon-and-label controls with colored surfaces.
- [x] Add a modern Light/Dark appearance preference in Settings, defaulting
  to Light, while retaining the original iOS 5–6 appearance.
- [x] Reduce modern Now Playing artwork and place Shuffle, Queue, Favorites,
  Repeat, and More in a compact row below the transport controls.
- [x] Add an optional Sound setting for 7-second rewind and forward controls.
- [x] Place the 7-second controls outside Previous/Play/Next, tune their icons,
  and use rounded standard-style playback icons.
- [x] Use rounded double-triangle seek controls and remove the Play button's
  colored circle.
- [x] Move AirPlay into Now Playing's More menu and move Songs Shuffle All
  out of the navigation bar into the list header beside Search.
- [x] Put the Songs Shuffle button beside a compact Search field and expand
  Search to the full row while editing.
- [x] Make the Now Playing artist and album names open their library pages.
- [x] Refresh Now Playing and mini-player colors when Light/Dark changes.
- [x] Use Apple's standard iOS blue accent and rename the app and package to
  Deja Vu Music (`quest.devinthebm.dejavu.music`), retaining old URL links.
- [x] Replace Groovelet icon, launch, and fallback-art assets with Deja Vu Music
  branding for legacy and modern iOS.
- [x] Tighten the Now Playing title-to-metadata spacing.
- [x] Use a muted gray for alphabet section indexes across library lists.
- [x] Draw main Previous/Next as a single triangle with a stop bar; keep the
  optional 7-second controls as double triangles.
- [x] Round the splash icon and library search fields; remove the Now Playing
  header text.
- [x] Simplify the modern queue rows, keep reordering available at all times,
  and move removal into a long-press action.
- [x] Reduce repeated metadata and improve search spacing on library lists.
- [ ] Finish a visual pass over every secondary screen on iOS 10 and confirm
  the legacy appearance on iOS 5.1.
- [ ] Verify launch/navigation, library scrolling, search, Now Playing,
  mini-player, queue, playlist actions, settings, and upload on iPhone 5c
  (iOS 10.3.3) and iPod touch 3G (iOS 5.1.1).
- [ ] Recheck folder selection and add-to-library behavior on iOS 10.
- [x] Install Deja Vu Music 1.0.5 on iPhone 5c and verify dpkg state and
  executable entitlements.
- [ ] Confirm Deja Vu Music launches and inspect modern screens on the iPhone
  5c; install and check the package on the iPod touch 3G.

## iOS 10 compatibility while keeping iOS 5.1

- [x] Keep the minimum OS and Cydia firmware dependency at iOS 5.1.
- [x] Add the iOS 9+ `application:openURL:options:` callback and share URL
  handling with the legacy callback.
- [x] Build the app with the existing iOS 9.3 SDK and armv7 toolchain.
- [x] Sign the app on-device during package installation when host signing is
  unavailable; require the `ldid` package.
- [x] Use `/var/mobile/Media` instead of the iOS 10 app container, and sign with
  the no-container entitlement for the jailbroken app.
- [ ] Audit UIKit, audio-session, background-playback, and document-import
  behavior on iOS 10; fix issues while preserving iOS 5.1 compatibility.
- [x] Install the Deja Vu Music package on iPhone 5c running iOS 10.3.3;
  verify dpkg status and on-device executable entitlements.
- [ ] Confirm Deja Vu Music launches on the unlocked iPhone 5c.
- [ ] Exercise incoming file imports, `groovelet://` links, playback, lock-screen
  controls, route changes, and upload on iOS 10.
- [x] Recheck launch, library browsing, and playback on iOS 5.1 after the
  earlier compatibility changes; test the renamed package on iOS 5.1 again.
- [ ] Confirm that the folder picker shows directories from `/var/mobile/Media`
  on the iPhone 5c and can add one to the library.

## Existing verification backlog

The remaining device checks are listed here and summarized in `STATUS.md`.


## Cydia distribution

- [x] Set up `Dev-in-the-BM/Cydia` as the Deja Vu Music Cydia repository.
- [x] Publish Deja Vu Music 1.0.5 with the repository branding and icon.
- [x] Generate flat indexes and `dists/stable/main/binary-iphoneos-arm/` indexes so Cydia can resolve the advertised `stable/main` distribution.
- [x] Enable GitHub Pages with GitHub Actions, deploy the repository, and confirm the package appears in Cydia after refresh.
- [x] Point the app README and app source links to the current repositories.
- [ ] Include the corrected app `Homepage` metadata in the next package version; do not replace the existing 1.0.5 installer under the same version.
- [ ] Check why pushes to `main` did not start the Pages workflow during setup; manual workflow dispatch deployed the current source successfully.
