# Project notes

Groovelet is a native Objective-C music player for jailbroken, 32-bit iPhones
and iPods. This checkout keeps the iOS 5.1 minimum while improving behavior on
newer supported runtimes, including iOS 10. It installs as a system app under
`/Applications`; package scripts use the device's jailbreak tools for signing
and registration.

## Compatibility policy

- Preserve iOS 5.1 support unless the project owner changes that requirement.
- The app is built for armv7 with the iOS 9.3 SDK. The bundle's
  `MinimumOSVersion` and Debian firmware dependency are both 5.1.
- Add newer delegate/API entry points alongside legacy ones when that keeps
  both OS ranges working. Share implementation between the entry points.
- A successful cross-compile is not proof of runtime compatibility. Record
  device checks separately and do not claim iOS 10 behavior is verified until
  it has been exercised on an iOS 10 device.

## Code map

- `src/ui/GLAppDelegate.m`: app lifecycle, tabs, deep links, and imported files.
  Incoming URL entry points should forward to `handleOpenURL:`.
- `src/audio/GLAudioPlayer.m`, `src/core/GLRenderer.m`, and
  `src/core/GLDecoder.h`: audio session, AudioQueue output, rendering, and
  decoder interface.
- `src/core/`: library, scanning, tags, persistence, playlists, file paths,
  and other model behavior.
- `src/ui/`: UIKit screens and navigation.
- `resources/Info.plist`: app identity, URL/document declarations, background
  audio mode, and minimum OS.
- `packaging/` and `scripts/`: jailbroken-device package and build/install
  workflow. `packaging/postinst` signs the installed app with device-side
  `ldid` and `resources/Groovelet.entitlements.plist` before asking SpringBoard
  to register it; Linux hosts may lack a usable Apple code-signing tool. The
  no-container entitlement and explicit `/var/mobile` paths address shared
  Media access on iOS 10 jailbreaks that sandbox `/Applications` apps; confirm
  folder enumeration on-device after changing either path or entitlement.

See `docs/architecture.md` for design details, `docs/decisions.md` for settled
product choices, `docs/ios-5.1-backport.md` for build and install recovery, and
`claude.progress.md` for historical implementation context.
