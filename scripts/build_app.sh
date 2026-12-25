#!/bin/bash
set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_DIR="$( cd "$SCRIPT_DIR/.." && pwd )"

cd "$PROJECT_DIR"

echo "🔨 Building NotchPet (Release binary via SwiftPM)..."
swift build -c release

BUILD_BIN=""
for candidate in \
  "$PROJECT_DIR/.build/release/NotchPet" \
  "$PROJECT_DIR/.build/out/Products/Release/NotchPet" \
  "$PROJECT_DIR/.build/arm64-apple-macosx/release/NotchPet"
do
  if [ -f "$candidate" ]; then
    BUILD_BIN="$candidate"
    break
  fi
done

if [ -z "$BUILD_BIN" ]; then
  echo "❌ Error: Could not find built binary!"
  exit 1
fi

APP_DIR="$PROJECT_DIR/NotchPet.app"

echo "📦 Packaging NotchPet.app bundle..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp "$BUILD_BIN" "$APP_DIR/Contents/MacOS/NotchPet"

# Copy NotchPet_NotchPet.bundle if present
find "$PROJECT_DIR/.build" -name "NotchPet_NotchPet.bundle" -exec cp -R {} "$APP_DIR/Contents/Resources/" \; 2>/dev/null || true

if [ -d "$PROJECT_DIR/Sources/NotchPet/Resources" ]; then
    cp -r "$PROJECT_DIR/Sources/NotchPet/Resources/"* "$APP_DIR/Contents/Resources/" 2>/dev/null || true
fi

cat << 'EOF' > "$APP_DIR/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.plist">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>NotchPet</string>
    <key>CFBundleIdentifier</key>
    <string>com.antigravity.NotchPet</string>
    <key>CFBundleName</key>
    <string>NotchPet</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSCameraUsageDescription</key>
    <string>NotchPet uses the camera for the Notch Mirror Glance vanity check.</string>
    <key>NSRemindersFullAccessUsageDescription</key>
    <string>NotchPet syncs with Apple Reminders so you can view, add, and complete your tasks directly from the notch.</string>
    <key>NSRemindersUsageDescription</key>
    <string>NotchPet syncs with Apple Reminders so you can view, add, and complete your tasks directly from the notch.</string>
    <key>NSAppleEventsUsageDescription</key>
    <string>NotchPet connects with Apple Notes, Music, and Spotify to display and edit your notes and media seamlessly.</string>
    <key>NSBluetoothAlwaysUsageDescription</key>
    <string>NotchPet displays connected Spidey accessories and paired Apple devices on the Multiverse Radar.</string>
    <key>NSBluetoothPeripheralUsageDescription</key>
    <string>NotchPet displays connected Spidey accessories and paired Apple devices on the Multiverse Radar.</string>
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>NotchPet displays your local hero sector coordinates on the Spidey Radar.</string>
    <key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
    <string>NotchPet displays your local hero sector coordinates on the Spidey Radar.</string>
</dict>
</plist>
EOF

chmod +x "$APP_DIR/Contents/MacOS/NotchPet"

codesign --force --deep -s - "$APP_DIR" 2>/dev/null || true

echo "✅ NotchPet.app built successfully at: $APP_DIR"
