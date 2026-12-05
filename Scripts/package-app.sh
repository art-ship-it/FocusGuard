#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/build/FocusGuard.app"
CONTENTS="$APP/Contents"
ICONSET="$ROOT/build/FocusGuard.iconset"
SOURCE_ICON="$ROOT/build/FocusGuard-1024.png"

cd "$ROOT"
swift build -c release

rm -rf "$APP" "$ICONSET"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources" "$CONTENTS/Library/LaunchAgents" "$ICONSET"

cp "$ROOT/.build/release/FocusGuard" "$CONTENTS/MacOS/FocusGuard"
cp "$ROOT/.build/release/FocusGuardMonitor" "$CONTENTS/MacOS/FocusGuardMonitor"
cat > "$CONTENTS/Library/LaunchAgents/com.arthurandco.focusguard.monitor.plist" <<AGENT
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.arthurandco.focusguard.monitor</string>
    <key>BundleProgram</key>
    <string>Contents/MacOS/FocusGuardMonitor</string>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>ProcessType</key>
    <string>Background</string>
</dict>
</plist>
AGENT
swift "$ROOT/Scripts/GenerateIcon.swift" "$SOURCE_ICON"

make_icon() {
    local pixels="$1"
    local filename="$2"
    sips -z "$pixels" "$pixels" "$SOURCE_ICON" --out "$ICONSET/$filename" >/dev/null
}

make_icon 16 icon_16x16.png
make_icon 32 icon_16x16@2x.png
make_icon 32 icon_32x32.png
make_icon 64 icon_32x32@2x.png
make_icon 128 icon_128x128.png
make_icon 256 icon_128x128@2x.png
make_icon 256 icon_256x256.png
make_icon 512 icon_256x256@2x.png
make_icon 512 icon_512x512.png
cp "$SOURCE_ICON" "$ICONSET/icon_512x512@2x.png"

iconutil -c icns "$ICONSET" -o "$CONTENTS/Resources/AppIcon.icns"

cat > "$CONTENTS/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en-GB</string>
    <key>CFBundleExecutable</key>
    <string>FocusGuard</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.arthurandco.focusguard</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>FocusGuard</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$CONTENTS/Info.plist" >/dev/null
plutil -lint "$CONTENTS/Info.plist" "$CONTENTS/Library/LaunchAgents/com.arthurandco.focusguard.monitor.plist"
/usr/libexec/PlistBuddy -c "Print :BundleProgram" "$CONTENTS/Library/LaunchAgents/com.arthurandco.focusguard.monitor.plist" >/dev/null
codesign --force --sign - "$CONTENTS/MacOS/FocusGuardMonitor"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
echo "Created signed (ad-hoc) $APP"
