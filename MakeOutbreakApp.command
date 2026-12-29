#!/bin/zsh
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

# Ensure Homebrew tools are in PATH
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

APP_DIR="$DIR/build-macos/Outbreak Compiler.app"
APP_BIN="$APP_DIR/Contents/MacOS/OutbreakCompiler"
SWIFT_SRC="$DIR/tools/macos/OutbreakCompilerApp.swift"

if [[ ! -x "$APP_BIN" || "$SWIFT_SRC" -nt "$APP_BIN" || ! -f "$APP_DIR/Contents/Resources/AppIcon.icns" ]]; then
    echo "Building native Swift Outbreak Compiler..."
    mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
    swiftc -parse-as-library -Osize -Xlinker -dead_strip -target arm64-apple-macosx14.0 \
        -framework SwiftUI -framework AppKit -framework CryptoKit -framework UniformTypeIdentifiers \
        "$SWIFT_SRC" -o "$APP_BIN"
    strip -rSTx "$APP_BIN" 2>/dev/null || true

    ICON_PLIST=""
    if xcrun --find actool >/dev/null 2>&1 && [[ -f "$DIR/media/icons/app-icon.png" ]]; then
        ICON_TMP="$(mktemp -d)"
        mkdir -p "$ICON_TMP/AppIcon.icon/Assets"
        sips -s format png -z 1024 1024 "$DIR/media/icons/app-icon.png" --out "$ICON_TMP/AppIcon.icon/Assets/cover.png" >/dev/null
        cat > "$ICON_TMP/AppIcon.icon/icon.json" <<'ICONJSON'
{
  "fill" : {
    "solid" : "extended-srgb:0.11807,0.14138,0.16755,1.00000"
  },
  "groups" : [
    {
      "layers" : [
        {
          "image-name" : "cover.png",
          "name" : "cover"
        }
      ]
    }
  ],
  "supported-platforms" : {
    "circles" : [
      "watchOS"
    ],
    "squares" : "shared"
  }
}
ICONJSON
        xcrun actool "$ICON_TMP/AppIcon.icon" \
            --compile "$APP_DIR/Contents/Resources" \
            --app-icon AppIcon \
            --compress-pngs \
            --include-all-app-icons \
            --enable-on-demand-resources NO \
            --development-region en \
            --target-device mac \
            --minimum-deployment-target 14.0 \
            --platform macosx \
            --output-partial-info-plist "$ICON_TMP/partial.plist" >/dev/null 2>&1 || true
        rm -rf "$ICON_TMP"
        if [[ -f "$APP_DIR/Contents/Resources/Assets.car" && -f "$APP_DIR/Contents/Resources/AppIcon.icns" ]]; then
            ICON_PLIST=$'    <key>CFBundleIconFile</key>\n    <string>AppIcon</string>\n    <key>CFBundleIconName</key>\n    <string>AppIcon</string>'
        fi
    fi

    if [[ -z "$ICON_PLIST" && -f "$DIR/assets/icon_file1_mac.png" ]]; then
        ICON_TMP="$(mktemp -d)"
        mkdir -p "$ICON_TMP/AppIcon.iconset"
        for sz in 16 32 64 128 256 512; do
            sips -z "$sz" "$sz" "$DIR/assets/icon_file1_mac.png" --out "$ICON_TMP/AppIcon.iconset/icon_${sz}x${sz}.png" >/dev/null
            sz2=$(( sz * 2 ))
            if (( sz2 <= 512 )); then
                sips -z "$sz2" "$sz2" "$DIR/assets/icon_file1_mac.png" --out "$ICON_TMP/AppIcon.iconset/icon_${sz}x${sz}@2x.png" >/dev/null
            else
                cp "$DIR/assets/icon_file1_mac.png" "$ICON_TMP/AppIcon.iconset/icon_${sz}x${sz}@2x.png"
            fi
        done
        iconutil -c icns "$ICON_TMP/AppIcon.iconset" -o "$APP_DIR/Contents/Resources/AppIcon.icns" >/dev/null 2>&1 || true
        rm -rf "$ICON_TMP"
        if [[ -f "$APP_DIR/Contents/Resources/AppIcon.icns" ]]; then
            ICON_PLIST=$'    <key>CFBundleIconFile</key>\n    <string>AppIcon</string>'
        fi
    fi

    cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>net.ninjacornix.reo.compiler</string>
    <key>CFBundleName</key>
    <string>Outbreak Compiler</string>
    <key>CFBundleDisplayName</key>
    <string>Outbreak Compiler</string>
    <key>CFBundleExecutable</key>
    <string>OutbreakCompiler</string>
${ICON_PLIST}
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.21</string>
    <key>CFBundleVersion</key>
    <string>1.0.21</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>REORepoRoot</key>
    <string>${DIR}</string>
</dict>
</plist>
PLIST
    codesign -s - --force --deep "$APP_DIR" >/dev/null 2>&1 || true
fi

if (( $# > 0 )); then
    REO_REPO_ROOT="$DIR" exec "$APP_BIN" "$@"
fi

exec /usr/bin/open "$APP_DIR"
