# Tasks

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
- [x] Install and launch on the iPhone 5c running iOS 10.3.3.
- [ ] Exercise incoming file imports, `groovelet://` links, playback, lock-screen
  controls, route changes, and upload on iOS 10.
- [ ] Recheck launch, library browsing, and playback on iOS 5.1 after changes.
- [ ] Confirm that the folder picker shows directories from `/var/mobile/Media`
  on the iPhone 5c and can add one to the library.

## Existing verification backlog

See `TODO.md` and `status.md` for prior iOS 5/6 device checks that are still
pending, including tab interactions, shuffle controls, audio routes, and
imports from other apps.
