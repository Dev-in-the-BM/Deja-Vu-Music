# Current status

Updated 2026-12-03.

## iOS 10 compatibility work

The project owner confirmed that iOS 5.1 compatibility must remain. The app
still targets armv7, declares `MinimumOSVersion` 5.1, and the package still
depends on firmware 5.1 or later.

`src/ui/GLAppDelegate.m` now implements the iOS 9+ incoming URL delegate
callback and forwards it, along with the iOS 5.1-era callback, to the same URL
handler. This covers both imported file URLs and `groovelet://` commands.

The app built successfully on 2026-12-03 with the existing iOS 9.3 SDK and
armv7 toolchain. The build emitted warnings in the upstream visualizer code;
no build failure occurred.

The iPhone 5c (iOS 10.3.3, armv7s) had the package installed but crashed on
launch. Inspection found the packaged executable was unsigned: the Linux host
had neither `ldid` nor `codesign`, and the package post-install script did not
sign it. The executable's `ldid -e` check failed before signing. The post-
install script now requires `ldid` and signs bundled dylibs and the main app
before running `uicache`; the package declares `ldid` as a dependency. The
corrected deb was reinstalled on the iPhone, and `ldid -e` succeeds. The owner
confirmed that the app opens.

The folder picker initially enumerated the app's sandbox container instead of
the phone's shared `/var/mobile/Media`. The app log showed a zero-file scan,
while the phone's music is under `/var/mobile/Media/Music`. `GLPaths` now uses
`/var/mobile` as its default path root, and the app is signed with
`com.apple.private.security.no-container` for iOS 10 jailbreaks that sandbox
apps in `/Applications`. This package change is built and installed; the owner
still needs to confirm that the picker shows the shared folders and can add
one. Broader iOS 10 playback, import, route, and upload checks remain pending.

## Device and build context

The iPod touch 3,1 on iOS 5.1.1 received the corrected package on 2026-12-03.
The package manager reports `install ok installed`; the app launched, scanned
146 files/tracks, displayed the Folders and Music views, and started playback
from the library. This confirms the iOS 5.1.1 launch, browsing, and playback
smoke check after the compatibility changes. It does not cover the remaining
iOS 10 checks below.

Build and install instructions are in `docs/ios-5.1-backport.md`. The active
compatibility checklist is in `TASKS.md`; existing device verification notes
remain in `status.md` and `TODO.md`.
