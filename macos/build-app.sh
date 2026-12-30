#!/bin/sh
# Builds build/macos.noindex/awaken.app. With --install, copies it to ~/Applications.
# Spotlight skips folders named .noindex: it only finds the installed app.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"

APP=../build/macos.noindex/awaken.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
blood build awaken.main --release -o "$APP/Contents/MacOS/awaken"
cp awaken.icns bar/*.svg "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>local.awaken</string>
    <key>CFBundleName</key><string>awaken</string>
    <key>CFBundleExecutable</key><string>awaken</string>
    <key>CFBundleIconFile</key><string>awaken</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleLocalizations</key><array><string>en</string><string>fr</string></array>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"

if [ "${1:-}" = "--install" ]; then
    mkdir -p "$HOME/Applications"
    pkill -x awaken || true
    rm -rf "$HOME/Applications/awaken.app"
    cp -R "$APP" "$HOME/Applications/"
    echo "Installed in $HOME/Applications/awaken.app"
fi
