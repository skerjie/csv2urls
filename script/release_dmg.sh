#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="CSV2URLs"
PROJECT_PATH="$ROOT_DIR/CSV2URLs.xcodeproj"
RELEASE_ROOT="$ROOT_DIR/build/release"
ARCHIVE_PATH="$RELEASE_ROOT/$APP_NAME.xcarchive"
EXPORT_PATH="$RELEASE_ROOT/export"
DMG_STAGING_PATH="$RELEASE_ROOT/dmg-staging"
DMG_PATH="$RELEASE_ROOT/$APP_NAME.dmg"
EXPORT_OPTIONS_PLIST="$RELEASE_ROOT/ExportOptions.plist"

DEVELOPER_ID_APPLICATION="${DEVELOPER_ID_APPLICATION:-}"
TEAM_ID="${TEAM_ID:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"

die() {
  echo "error: $*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

require_env() {
  local name="$1"
  [[ -n "${!name}" ]] || die "Required environment variable is missing: $name"
}

verify_signing_identity() {
  security find-identity -v -p codesigning | grep -F "$DEVELOPER_ID_APPLICATION" >/dev/null 2>&1 || \
    die "Signing identity not found in keychain: $DEVELOPER_ID_APPLICATION"
}

verify_notary_profile() {
  xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" --output-format json >/dev/null 2>&1 || \
    die "Notary profile is missing or invalid: $NOTARY_PROFILE"
}

require_command xcodebuild
require_command hdiutil
require_command codesign
require_command xcrun
require_command security

require_env DEVELOPER_ID_APPLICATION
require_env TEAM_ID
require_env NOTARY_PROFILE

verify_signing_identity
verify_notary_profile

echo "Using Developer ID identity: $DEVELOPER_ID_APPLICATION"
echo "Using Team ID: $TEAM_ID"
echo "Using notary profile: $NOTARY_PROFILE"
echo "Signing configuration was loaded from environment variables."

rm -rf "$ARCHIVE_PATH" "$EXPORT_PATH" "$DMG_STAGING_PATH" "$DMG_PATH"
mkdir -p "$RELEASE_ROOT" "$EXPORT_PATH" "$DMG_STAGING_PATH"

cat >"$EXPORT_OPTIONS_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>developer-id</string>
  <key>signingStyle</key>
  <string>manual</string>
  <key>signingCertificate</key>
  <string>$DEVELOPER_ID_APPLICATION</string>
  <key>teamID</key>
  <string>$TEAM_ID</string>
</dict>
</plist>
PLIST

/usr/bin/xcodebuild \
  archive \
  -project "$PROJECT_PATH" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -archivePath "$ARCHIVE_PATH" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="$DEVELOPER_ID_APPLICATION" \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  OTHER_CODE_SIGN_FLAGS="--timestamp"

/usr/bin/xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$EXPORT_OPTIONS_PLIST"

[[ -d "$EXPORT_PATH/$APP_NAME.app" ]] || die "Exported app bundle not found at $EXPORT_PATH/$APP_NAME.app"

cp -R "$EXPORT_PATH/$APP_NAME.app" "$DMG_STAGING_PATH/"
ln -s /Applications "$DMG_STAGING_PATH/Applications"

/usr/bin/hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$DMG_STAGING_PATH" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

/usr/bin/codesign \
  --force \
  --timestamp \
  --sign "$DEVELOPER_ID_APPLICATION" \
  "$DMG_PATH"

/usr/bin/xcrun notarytool submit "$DMG_PATH" \
  --keychain-profile "$NOTARY_PROFILE" \
  --wait

/usr/bin/xcrun stapler staple "$DMG_PATH"
/usr/bin/xcrun stapler validate "$DMG_PATH"

echo "Created notarized DMG at: $DMG_PATH"
