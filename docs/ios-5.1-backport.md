# iOS 5.1 backport: build, install, and recovery

This branch targets armv7 and iOS 5.1, using the iOS 9.3 SDK. The SDK is not
tracked by Git. This document and `scripts/toolchain.sh` are the durable build
instructions; do not rely on binaries under `/tmp`, which may disappear between
sessions.

## One-time prerequisites

- Linux x86_64 with Clang, LLVM 21 development files, GNU make, autoconf,
  automake, libtool, Git, Python 3, and the usual C/C++ build tools.
- The iOS 9.3 SDK at `sdks/iPhoneOS9.3.sdk`. Download the SDK archive from
  [theos/sdks](https://github.com/theos/sdks/releases) and unpack it there.
- A jailbroken armv7 iPhone/iPod running iOS 5.1 or later for installation.

Apply the SDK compatibility edits once after unpacking or restoring the SDK:

```sh
./fix-sdk.sh
```

## Build on Linux

LLVM 21's bundled `ld64.lld` rejects `-arch armv7`; do not point `IOS_LD` at
`ld64.lld`. Rebuild the pinned, armv7-capable cctools-port linker instead:

```sh
scripts/toolchain.sh
```

The script pins upstream tag `cctools-877.8-ld64-253.9-1`, builds into the
ignored `build/` directory, and applies the small Linux compatibility fixes
needed by this old linker source. It produces the linker, archiver, and ranlib
there. It was verified on the current Ubuntu 26.04/Clang 21 host. If LLVM's
installed header locations differ, adjust `CPPFLAGS` in the script; the tested
paths are `/usr/include/llvm-c-21` and `/usr/lib/llvm-21/include`.

Build the app (FFmpeg is built automatically if its static libraries are
missing):

```sh
TOOLCHAIN="$PWD/build/apple-toolchain/bin"
export IOS_LD="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ld"
export IOS_AR="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ar"
export IOS_RANLIB="$TOOLCHAIN/x86_64-apple-darwin13.4.0-ranlib"
scripts/app.sh
```

Other build commands: `scripts/deb.sh` creates the Cydia package;
`scripts/ffmpeg.sh` rebuilds the static audio decoders; `scripts/test.sh` runs
the core tests on macOS, and `scripts/test.sh --phone` builds/runs tests on the
device. The ordinary `scripts/test.sh` is not runnable on Linux because it
links macOS Foundation/CoreGraphics/ImageIO frameworks.

## Install over USB

The SSH alias `ipod` is a workstation-local name for the USB-forwarded SSH
endpoint (`root@127.0.0.1`, port 2222); it does not identify the physical
device. In the 2026-12-05 audio investigation, this alias reached an iPhone
5,3 running iOS 10.3.3. That is separate from the iPod touch 3,1 check recorded
below. Verify the attached hardware after connecting:

```sh
idevice_id -l
```

Choose the UDID for the intended device from the list. Start the USB tunnel
with that UDID and leave `iproxy` running in its terminal. If port 2222 is
already in use, inspect the listener before starting another tunnel; it may
already be forwarding a device:

```sh
lsof -nP -iTCP:2222 -sTCP:LISTEN
```

If no tunnel is listening, start one and keep it running:

```sh
iproxy 2222 22 -u DEVICE_UDID
```

From another terminal, connect and verify which device answered:

```sh
ssh ipod 'uname -a'
```

Check the `uname` output to confirm the model and iOS version. The `ipod` alias
may point to a different device on another workstation. On the workstation
used for the 2026-12-05 audio investigation, `iphone4s` did not resolve and
`ipod` was the working USB alias.

If SSH reports that the host key changed, stop and verify the device and
fingerprint through a trusted channel. After confirming the change, remove only
the stale entry for this forwarded endpoint and reconnect:

```sh
ssh-keygen -f ~/.ssh/known_hosts -R '[127.0.0.1]:2222'
ssh ipod 'uname -a'
```

Do not disable SSH host-key checking to work around a mismatch.

Install using the existing tunnel and toolchain. `IOS_DEVICE` selects the SSH
alias; the script defaults to `iphone4s`, while this workstation uses `ipod`
for its USB-forwarded endpoint. The install script builds, copies, signs with
on-device `ldid`, fixes ownership/mode, and runs `uicache` as mobile:

```sh
IOS_LD="$PWD/build/apple-toolchain/bin/x86_64-apple-darwin13.4.0-ld" \
IOS_DEVICE=ipod scripts/install.sh
```

The old iOS device has no `open` command. After installation, launch Replay
Music by tapping its SpringBoard icon. The script deliberately reports this instead
of failing while trying to launch it.

## Current device state

At the time of this historical check (2026-11-11), the app was built and installed on an iPod touch 3,1
(iOS 5.1.1, armv7) over USB. The installed bundle was signed with `ldid` and
registered with `uicache`. At that point Songs had **Shuffle** beside **More**
in the navigation bar. The later Deja Vu Music layout moved Shuffle into the
Songs header beside Search. Current package and device verification are tracked
in [`STATUS.md`](../STATUS.md) and `TASKS.md`.

The package and app outputs are under `build/`, which is ignored and can be
regenerated. For project architecture, see [`CLAUDE.md`](../CLAUDE.md); for
current verification state, see [`STATUS.md`](../STATUS.md) and
[`TASKS.md`](../TASKS.md).
