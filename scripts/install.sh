#!/bin/sh
# Build Deja Vu Music.app and copy it to the phone at "ssh iphone4s".
# Usage: scripts/install.sh [--debug]
# With --debug, the app has the debug links of src/ui/GLDebug.h.
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
DEVICE=${IOS_DEVICE:-iphone4s}
"$ROOT/scripts/app.sh" "$@" >/dev/null

ssh "$DEVICE" 'killall ReplayMusic >/dev/null 2>&1; rm -rf "/Applications/Deja Vu Music.app" "/Applications/Replay Music.app" "/Applications/Groovelet.app"'
# The sftp server of the phone cannot make a new directory, so copy with tar.
# COPYFILE_DISABLE stops macOS tar from adding "._" files.
COPYFILE_DISABLE=1 tar --no-xattrs -C "$ROOT/build" -cf - "Deja Vu Music.app" | ssh "$DEVICE" 'tar -C /Applications -xf -'
# uicache must run as the mobile user, so that SpringBoard sees the new icon.
ssh "$DEVICE" 'cd "/Applications/Deja Vu Music.app" && for f in *.dylib; do [ -f "$f" ] && ldid -S "$f"; done; ldid -SGroovelet.entitlements.plist ReplayMusic &&
    chown -R root:admin "/Applications/Deja Vu Music.app" &&
    chmod 755 ReplayMusic &&
    su mobile -c uicache'
echo "Installed on $DEVICE. Launch Deja Vu Music from the SpringBoard icon."
