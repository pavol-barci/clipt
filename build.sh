#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

IDENTITY="Clipt Local Signing"
APP="build/Clipt.app"
INSTALLED="$HOME/Applications/Clipt.app"

usage() {
  cat <<EOF
Usage: ./build.sh [--install] [--run]
  --install  copy the app to ~/Applications, quitting a running copy first
  --run      open the app after building (the installed copy with --install)
EOF
}

install=false
run=false
for arg in "$@"; do
  case "$arg" in
    --install) install=true ;;
    --run) run=true ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

version=$(tr -d '[:space:]' < VERSION)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  commit=$(git rev-parse --short HEAD)
  if [ -n "$(git status --porcelain)" ]; then
    commit="$commit-dirty"
  fi
else
  commit=unknown
fi

if ! security find-identity -v -p codesigning | grep -q "\"$IDENTITY\""; then
  echo "Signing identity missing: run scripts/make-cert.sh once" >&2
  exit 1
fi

swift build -c release --product Clipt
bin=$(swift build -c release --show-bin-path)

if [ ! -f build/AppIcon.icns ] || [ scripts/make-icon.swift -nt build/AppIcon.icns ]; then
  rm -rf build/AppIcon.iconset
  swift scripts/make-icon.swift build/AppIcon.iconset
  iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$bin/Clipt" "$APP/Contents/MacOS/Clipt"
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
sed -e "s/__VERSION__/$version/g" -e "s/__COMMIT__/$commit/g" Resources/Info.plist > "$APP/Contents/Info.plist"

codesign --force --options runtime --timestamp=none \
  --entitlements Resources/Clipt.entitlements -s "$IDENTITY" "$APP"
codesign --verify --strict "$APP"

target="$PWD/$APP"
if $install; then
  if pgrep -x Clipt >/dev/null; then
    pkill -TERM -x Clipt || true
    for _ in $(seq 1 10); do
      pgrep -x Clipt >/dev/null || break
      sleep 0.5
    done
    pkill -KILL -x Clipt || true
  fi
  mkdir -p "$(dirname "$INSTALLED")"
  rm -rf "$INSTALLED"
  ditto "$APP" "$INSTALLED"
  target="$INSTALLED"
fi

if $run; then
  open "$target"
fi

echo "Clipt $version ($commit): $target"
