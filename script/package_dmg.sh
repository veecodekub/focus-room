#!/usr/bin/env bash
set -euo pipefail

APP_NAME="FocusRoom"
DISPLAY_NAME="Focus Room"
BUNDLE_ID="com.veecodekub.FocusRoom"
APP_VERSION="0.0.1"
MIN_SYSTEM_VERSION="14.0"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
INFO_PLIST="$APP_CONTENTS/Info.plist"
APP_ICON="$ROOT_DIR/Resources/AppIcon.icns"
ABOUT_ICON="$ROOT_DIR/Resources/AppIcon.iconset/icon_256x256.png"
DMG_ROOT="$DIST_DIR/dmg-root"
DMG_PATH="$DIST_DIR/FocusRoom-$APP_VERSION.dmg"
RW_DMG_PATH="$DIST_DIR/FocusRoom-$APP_VERSION-rw.dmg"
MOUNT_DIR="/Volumes/$DISPLAY_NAME"

cd "$ROOT_DIR"

EXISTING_RELEASE_BINARY="$(find "$ROOT_DIR/.build" -path "*/release/$APP_NAME" -type f -perm +111 -print -quit)"

if [[ "${FORCE_BUILD:-0}" == "1" || -z "$EXISTING_RELEASE_BINARY" ]]; then
  echo "Building release app..."
  swift build --disable-sandbox -c release
  BUILD_BINARY="$(swift build --disable-sandbox -c release --show-bin-path)/$APP_NAME"
else
  echo "Using existing release binary..."
  BUILD_BINARY="$EXISTING_RELEASE_BINARY"
fi

echo "Staging app bundle..."
rm -rf "$APP_BUNDLE" "$DMG_ROOT" "$DMG_PATH" "$RW_DMG_PATH"
mkdir -p "$APP_MACOS" "$APP_RESOURCES" "$DMG_ROOT"
cp "$BUILD_BINARY" "$APP_BINARY"
chmod +x "$APP_BINARY"

if [[ -f "$APP_ICON" ]]; then
  cp "$APP_ICON" "$APP_RESOURCES/AppIcon.icns"
fi
if [[ -f "$ABOUT_ICON" ]]; then
  cp "$ABOUT_ICON" "$APP_RESOURCES/AboutIcon.png"
fi

cat >"$INFO_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleName</key>
  <string>$DISPLAY_NAME</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleShortVersionString</key>
  <string>$APP_VERSION</string>
  <key>CFBundleVersion</key>
  <string>$APP_VERSION</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>$MIN_SYSTEM_VERSION</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

cp -R "$APP_BUNDLE" "$DMG_ROOT/$DISPLAY_NAME.app"
ln -s /Applications "$DMG_ROOT/Applications"

cleanup_mount() {
  if [[ -d "$MOUNT_DIR" ]]; then
    hdiutil detach "$MOUNT_DIR" >/dev/null 2>&1 || true
  fi
}

cleanup_mount
trap cleanup_mount EXIT

echo "Creating writable DMG..."
hdiutil create \
  -volname "$DISPLAY_NAME" \
  -srcfolder "$DMG_ROOT" \
  -ov \
  -format UDRW \
  "$RW_DMG_PATH"

echo "Mounting DMG to customize Finder layout..."
hdiutil attach "$RW_DMG_PATH" \
  -readwrite \
  -noverify \
  -noautoopen

echo "Applying Finder installer layout..."
osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$DISPLAY_NAME"
    open
    delay 1
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {120, 100, 1040, 700}

    set viewOptions to the icon view options of container window
    set arrangement of viewOptions to not arranged
    set icon size of viewOptions to 128
    set text size of viewOptions to 16
    set background color of viewOptions to {8738, 8738, 8738}

    set position of item "$DISPLAY_NAME.app" of container window to {260, 310}
    set position of item "Applications" of container window to {660, 310}

    update without registering applications
    delay 1
    close
  end tell
end tell
APPLESCRIPT

sync
hdiutil detach "$MOUNT_DIR" || hdiutil detach "$MOUNT_DIR" -force
trap - EXIT

echo "Compressing final DMG..."
hdiutil convert "$RW_DMG_PATH" \
  -format UDZO \
  -imagekey zlib-level=9 \
  -o "$DMG_PATH"

rm -f "$RW_DMG_PATH"

codesign --verify --deep --strict "$APP_BUNDLE" >/dev/null 2>&1 || true

echo "Created $DMG_PATH"
