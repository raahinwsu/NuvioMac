#!/usr/bin/env bash
# Gives the jars inside a release DMG the timestamps they had when app.jsa was recorded.
#
# jpackage copies the app into the DMG with new file times. The JVM compares each jar's
# time with the one stored in app.jsa, and on a mismatch ignores the whole archive and
# loads every class into private memory (about 80 MB more). File times are not part of
# the code signature, so restoring them leaves the signature valid.
#
# Usage: restore-macos-dmg-jar-times.sh <built MowooTv.app> <dmg>
set -euo pipefail

app="$1"
dmg="$2"
work="$(mktemp -d)"
mount="$work/mount"
cleanup() {
  [[ -d "$mount/MowooTv.app" ]] && hdiutil detach "$mount" -quiet -force || true
  rm -rf "$work"
}
trap cleanup EXIT

mkdir "$mount"
hdiutil convert "$dmg" -format UDRW -o "$work/rw.dmg" -quiet
hdiutil attach "$work/rw.dmg" -readwrite -nobrowse -noautoopen -mountpoint "$mount" -quiet

packed="$mount/MowooTv.app"
count=0
for jar in "$app"/Contents/app/*.jar; do
  touch -r "$jar" "$packed/Contents/app/$(basename "$jar")"
  count=$((count + 1))
done

# The same options the launcher passes; -Xshare:auto logs a warning when it rejects the archive.
app_dir="$packed/Contents/app"
classpath="$(sed -n "s|^app.classpath=\$APPDIR|$app_dir|p" "$app_dir/MowooTv.cfg" | paste -sd: -)"
log="$("$packed/Contents/runtime/Contents/Home/bin/java" -XX:+UseCompactObjectHeaders \
  -XX:SharedArchiveFile="$app_dir/app.jsa" -Xlog:cds -cp "$classpath" -version 2>&1)"
if ! grep -q "Mapped dynamic" <<<"$log" || grep -qE "timestamp has changed|paths mismatch|Unable to" <<<"$log"; then
  echo "The packaged app does not accept its class archive:" >&2
  grep -E "warning|error" <<<"$log" >&2 || true
  exit 1
fi

codesign --verify --deep --strict "$packed"
hdiutil detach "$mount" -quiet
hdiutil convert "$work/rw.dmg" -format UDZO -imagekey zlib-level=9 -o "$work/final.dmg" -quiet
mv "$work/final.dmg" "$dmg"
echo "Restored $count jar times in $(basename "$dmg"); the class archive is accepted."
