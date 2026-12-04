#!/bin/bash

# Configuration
CONFIG_FILE="../Shared/Config.xcconfig"
PROJECT_NAME="Orbot"
PROJECT_NAME_MAC="Orbot Mac"
BUILD_DIR="../build"
DEST_DIR="$HOME/Desktop"

BASE=$(dirname "$0")
cd "$BASE"

get_cfg() {
    grep "^$1 =" "$CONFIG_FILE" | cut -d'=' -f2 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}


BUNDLE_ID=$(get_cfg "APP_BUNDLE_ID\[config=Release\]")

if [ -z "$BUNDLE_ID" ]; then
    echo "- Error: BUNDLE_ID not found in $CONFIG_FILE";
    exit 1
fi


# Derived paths
PAYLOAD_DIR="$BUILD_DIR/Payload"
ZIP_NAME="$PROJECT_NAME.ipa"
IPA_PATH="$DEST_DIR/$ZIP_NAME"
ROOT_DIR="$BUILD_DIR/root"
APP_INSTALL_DIR="$ROOT_DIR/Applications"
PKG_NAME="$PROJECT_NAME.pkg"
PKG_PATH="$DEST_DIR/$PKG_NAME"


echo "- Searching for latest archive…"

# Search recursively in the Xcode Archives folder for anything matching "OnionBrowser*.xcarchive"
# stat -f %m gets the modification time, sort -rn sorts numerically reverse, head -1 gets the newest
LATEST_ARCHIVE=$(find "$HOME/Library/Developer/Xcode/Archives" -name "${PROJECT_NAME}*.xcarchive" -print0 | xargs -0 stat -f "%m %N" | sort -rn | head -1 | cut -f2- -d' ')

if [ -z "$LATEST_ARCHIVE" ]; then
    echo "- Error: No .xcarchive found for $PROJECT_NAME in ~/Library/Developer/Xcode/Archives"
    exit 1
fi

APP_PATH=$(find "$LATEST_ARCHIVE" -name "$PROJECT_NAME.app" -type d)

if [ -z "$APP_PATH" ]; then
    echo "- Error: Could not find $PROJECT_NAME.app inside the archive $LATEST_ARCHIVE."
    exit 1
fi

echo "- Found latest archive: $APP_PATH"


echo "- Prepare build environment…"

rm -rf "$BUILD_DIR"
mkdir -p "$PAYLOAD_DIR"

cp -a "$APP_PATH" "$PAYLOAD_DIR/"


echo "- Stripping code signature…"

strip() {
	codesign --remove-signature "$1"
	rm -f "$1/embedded.mobileprovision"
	rm -f "$1/Contents/embedded.provisionprofile"

}

strip "$PAYLOAD_DIR/$PROJECT_NAME.app"
strip "$PAYLOAD_DIR/$PROJECT_NAME.app/PlugIns/ContentBlocker.appex"
strip "$PAYLOAD_DIR/$PROJECT_NAME.app/PlugIns/StatusWidget.appex"
strip "$PAYLOAD_DIR/$PROJECT_NAME.app/PlugIns/TorVPN.appex"

echo "- Prepare IPA…"

cd "$BUILD_DIR"
zip -r -9 "$ZIP_NAME" "Payload"

mv "$ZIP_NAME" "$DEST_DIR"


echo "- Done. IPA ready at: '$IPA_PATH'"


cd -


echo "- Searching for latest archive…"

LATEST_ARCHIVE=$(find "$HOME/Library/Developer/Xcode/Archives" -name "${PROJECT_NAME_MAC}*.xcarchive" -print0 | xargs -0 stat -f "%m %N" | sort -rn | head -1 | cut -f2- -d' ')

if [ -z "$LATEST_ARCHIVE" ]; then
    echo "- Error: No .xcarchive found for $PROJECT_NAME_MAC"
    exit 1
fi

# macOS archives usually have the app in Products/Applications
APP_PATH=$(find "$LATEST_ARCHIVE" -name "$PROJECT_NAME.app" -type d)

if [ -z "$APP_PATH" ]; then
    echo "- Error: Could not find $PROJECT_NAME.app inside the archive $LATEST_ARCHIVE."
    exit 1
fi

echo "- Found latest archive: $APP_PATH"


echo "- Prepare build environment…"

mkdir -p "$APP_INSTALL_DIR"

cp -a "$APP_PATH" "$APP_INSTALL_DIR/"


echo "- Stripping code signature…"

strip "$APP_INSTALL_DIR/$PROJECT_NAME.app"
strip "$APP_INSTALL_DIR/$PROJECT_NAME.app/Contents/PlugIns/TorVPN Mac.appex"


echo "- Creating macOS Package (.pkg)…"

# pkgbuild creates the installer.
# --root: the folder containing the files to be installed
# --identifier: the bundle ID of the package
# --version: the version of the package
# --install-location: where the root folder should be mapped to on the user's Mac
pkgbuild --root "$ROOT_DIR" \
         --identifier "$BUNDLE_ID" \
         --version "1.0" \
         --install-location "/" \
         "$PKG_PATH"

if [ $? -eq 0 ]; then
    echo "- Done. Package ready at: '$PKG_PATH'"
else
    echo "- Error: pkgbuild failed."
    exit 1
fi
