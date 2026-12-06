# Architecture

Deja Vu Music (formerly Groovelet and Replay Music) is an Objective-C iOS app
with ARC. It uses UIKit, SQLite, and an audio-only build of FFmpeg.

## The path of a track

```
file -> decoder -> gain -> renderer -> AudioQueue -> speaker, headphones, or AirPlay
```

1. **Decoder.** `GLOpenDecoder` picks the decoder by the extension.
   `GLAppleDecoder` reads MP3, AAC, ALAC, WAV, and AIFF with ExtAudioFile.
   `GLFFmpegDecoder` reads FLAC, Opus, Vorbis, APE, and WavPack. Each decoder
   gives 44100 Hz stereo 16-bit samples, so the resampler of the decoder
   changes the rate and the channels.
2. **Gain.** `GLGainDecoder` multiplies the samples by the ReplayGain factor
   of the track. A track with no gain skips this step.
3. **Renderer.** `GLRenderer` fills the buffers of the output. When the
   current track ends inside a buffer, the next track starts in the same
   buffer. The renderer counts the frames, and keeps the frame where each
   track starts.
4. **Output.** `GLAudioPlayer` runs one AudioQueue with 4 buffers of 8192
   frames. Its clock tells which frame plays now, and the renderer tells
   which track and which time that is.
5. **Playback.** `GLPlayback` joins the play queue and the player. It gives
   the player the next track when a track starts, obeys the remote controls,
   shows the track on the lock screen, counts the plays, and saves the queue.

## The library

```
selected folders under Media -> scan -> tag reader -> SQLite index -> lists
```

1. **Scan.** `GLScanner` walks only the folders selected in Settings under
   `/var/mobile/Media`. `GLPaths` uses this shared Media root explicitly because
   iOS 10 can give an app installed in `/Applications` a private data-container
   home. The package signs with `com.apple.private.security.no-container` so
   the app can access the shared Media tree. Track paths are relative to
   `Media`; the default root is `Groovelet`. It compares file size and
   modification time, and reads only new and changed files. Import and Wi-Fi
   upload still write to `Media/Groovelet`.
   Schema migration 4 moves existing indexed paths under the `Groovelet/`
   prefix so old tracks, playlists, and saved queues continue to resolve.
   A scan treats the chosen roots as the whole library: deselected roots are
   removed from the index, and an empty selection indexes no music.
2. **Tags.** `GLTags` reads ID3v2, ID3v1, MP4, Vorbis comments, APEv2, and the
   chunks of WAV and AIFF. It skips the bytes of a picture during a scan.
3. **Index.** `GLLibrary` keeps one row for each file, the playlists, and the
   play counts. Covering indexes give the long lists in order with no sort.
4. **Art.** `GLArtCache` makes square JPEG copies of the art at the size of
    each view, and keeps them on disk. `GLImageLoader` loads them away from the
    main thread.

## Navigation

`GLSettings.tabBarOrder` stores the owner's order for Artists, Albums, Songs,
Folders, Playlists, and Search. `GLSettings.tabBarItems` stores up to five of
those identifiers, in that order. The Tab Bar settings list uses UIKit's row
reordering controls and checkmarks; tab rebuilding is deferred until leaving
Settings so changing a checkmark does not navigate away from the list.
`GLAppDelegate` reuses navigation stacks for destinations that remain visible.
Omitted destinations stay accessible through the top-right More button. Its
pushed list contains omitted library destinations, Upload, and Settings; the
global Search screen filters tracks by title, artist, or album. The Songs list
header puts a compact Shuffle button beside a narrow Search field. Tapping
Search expands the field across the row. Shuffle starts playback from all
library tracks, independent of the active search.

## Files

```
src/core/      code with no UIKit. The tests run it on the Mac and on the phone.
  GLTags         reads the tags and the art of a file
  GLMP3          reads the length of an MP3 file from its header
  GLLibrary      the SQLite index, the playlists, and the play counts
  GLScanner      makes the index agree with the files
  GLM3U          reads M3U playlists
  GLPlayQueue    the queue, shuffle, and repeat
  GLRenderer     joins the tracks with no gap
  GLReplayGain   the gain factor and the gain decoder
  GLArtCache     the copies of the art
  GLUploadServer the Wi-Fi upload page
  GLImport       moves a file from another app into the library
  GLDelete       deletes files and folders
  GLLink         reads groovelet:// links
src/audio/     the decoders, the AudioQueue player, and the background scan
src/ui/        the screens and the playback controller
src/ffmpeg/    a compiler builtin that FFmpeg needs on iOS 6
tests/         the tests of src/core and src/audio
probe/         tools that run on the phone: screenshot, CPU, and library speed
scripts/       build, test, install, package, toolchain, and sample music
resources/     Info.plist, the icons, the launch images, the tab icons, the font
packaging/     the files of the Cydia package
```

## The SDK

The app targets armv7/iOS 5.1 with the iOS 9.3 SDK. The tested Linux workflow
uses Clang/LLVM 21 and the pinned cctools-port linker produced by
`scripts/toolchain.sh`; see [`ios-5.1-backport.md`](ios-5.1-backport.md) for
recovery and install instructions. `fix-sdk.sh` changes the SDK stubs:

- It removes the simulator architectures, so that the new linker accepts the
  stubs.
- It moves the URL loading classes into the Foundation stub, where iOS 6 has
  them.
- It adds the C string functions to the libsystem_c stub, where iOS 6 has
  them.

`build.sh` stops the build when code uses an API that is newer than iOS 6.

## Adaptive appearance

`GLTheme` owns the Legacy profile for iOS 5–6 and the Modern profile for iOS
7–10. The profiles share controllers, rows, and business logic while using
profile-specific colors. On modern systems the bars are opaque and use
`barTintColor` for their dark surface and `tintColor` for Apple's standard blue
controls; the status bar is light for contrast. Capability checks guard newer
table/search styling. Newer alert UI
is selected by resolving `UIAlertController` at runtime, while `GLPrompt`
retains `UIAlertView` and `UIActionSheet` fallbacks for iOS 5.1.

The app stays frame-based. Now Playing lays out from its view bounds on newer
phones and keeps the compact iOS 5 arrangement. `GLTabBarController` sizes the
selected controller's public view reference around the mini-player, and the
mini-player positions its labels and controls from its own width. The
568-point launch image is declared in `resources/Info.plist` and copied with
the other app resources by `scripts/app.sh`.

On iOS 7–10, shared track rows use roomier vertical spacing, semibold primary
text, and larger album thumbnails; album lists follow the same spacing. A
Settings preference switches the modern palette between Light and Dark, with
Light as the default; the Legacy iOS 5–6 layout remains while action accents
use Apple's standard blue. Songs, album, and playlist actions combine short
labels with vector icons and blue or outlined surfaces. Now Playing uses
smaller artwork, rounded transport icons, optional outer 7-second seek buttons,
and a secondary Shuffle/Queue/Favorites/Repeat/More row. The queue omits artwork
and delete handles, but keeps the native reorder grip present. Long pressing an
upcoming row opens its delete action.
