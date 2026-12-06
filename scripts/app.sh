#!/bin/sh
# Build Deja Vu Music.app into build/.
# Usage: scripts/app.sh [--debug]
# With --debug, the app has the debug links of src/ui/GLDebug.h.
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
APP="$ROOT/build/Deja Vu Music.app"
FFMPEG="$ROOT/build/ffmpeg"
if [ ! -f "$FFMPEG/lib/libavformat.a" ]; then
    "$ROOT/scripts/ffmpeg.sh" >/dev/null
fi
DEBUG=""
if [ "$1" = "--debug" ]; then DEBUG="-DGL_DEBUG"; fi
rm -rf "$APP"
mkdir -p "$APP"

# shellcheck disable=SC2046
"$ROOT/build.sh" "$APP/ReplayMusic" $DEBUG -I"$ROOT/src/core" -I"$ROOT/src/audio" -I"$ROOT/src/ui" -I"$FFMPEG/include" \
    $(ls "$ROOT"/src/core/*.m "$ROOT"/src/audio/*.m "$ROOT"/src/ui/*.m 2>/dev/null) \
    "$ROOT/src/ffmpeg/builtins.c" \
    -Wl,-all_load "$FFMPEG/lib/libavformat.a" "$FFMPEG/lib/libavcodec.a" \
    "$FFMPEG/lib/libswresample.a" "$FFMPEG/lib/libavutil.a" -lsqlite3 \
    -framework Foundation -framework UIKit -framework CoreGraphics -framework QuartzCore \
    -framework MediaPlayer -framework AVFoundation -framework AudioToolbox -framework ImageIO \
    >"$ROOT/build/app-build.log" 2>&1 || { cat "$ROOT/build/app-build.log" >&2; exit 1; }
cat "$ROOT/build/app-build.log" >&2
[ -f "$APP/ReplayMusic" ]

cp "$ROOT/resources/Info.plist" "$APP/Info.plist"
cp "$ROOT/resources/Groovelet.entitlements.plist" "$APP/"
cp "$ROOT"/resources/*.png "$APP/" 2>/dev/null || true
cp "$ROOT"/resources/*.ttf "$APP/" 2>/dev/null || true
cp "$ROOT"/licenses/*.txt "$APP/"
printf 'APPL????' > "$APP/PkgInfo"
echo "$APP"
