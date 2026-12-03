#!/usr/bin/env bash
set -euo pipefail

echo "=== MEMULAI PROSES BUILD APPLE IOS (BY: FAIZ_FAHMI_ID) ==="

OUTPUT_DIR="${1:-DOWNLOAD}"
CONFIGURATION="${2:-${BUILD_CONFIGURATION:-Release}}"
ARCHIVE_DIR="${OUTPUT_DIR}/04_IOS_ARCHIVE"
IPA_DIR="${OUTPUT_DIR}/03_IOS_IPA"

mkdir -p "${ARCHIVE_DIR}"
mkdir -p "${IPA_DIR}"
mkdir -p build_ios/DerivedData

PROJECT_PATH=$(find iosApp -maxdepth 1 -name "*.xcodeproj" | head -n 1)
if [ -z "${PROJECT_PATH}" ] || [ ! -d "${PROJECT_PATH}" ]; then
    echo "ERROR: Berkas .xcodeproj tidak ditemukan di folder iosApp/!"
    exit 1
fi
SCHEME_NAME=$(basename "${PROJECT_PATH}" .xcodeproj)

echo "Target Project : ${PROJECT_PATH}"
echo "Scheme         : ${SCHEME_NAME}"
echo "Configuration  : ${CONFIGURATION}"

APP_BUNDLE=$(find build_ios -type d -name "${SCHEME_NAME}.app" 2>/dev/null | head -n 1 || true)

if [ -z "$APP_BUNDLE" ] || [ ! -d "$APP_BUNDLE" ]; then
    echo "Menjalankan kompilasi xcodebuild build untuk iphoneos..."
    set +e
    xcodebuild build \
      -project "${PROJECT_PATH}" \
      -scheme "${SCHEME_NAME}" \
      -sdk iphoneos \
      -configuration "${CONFIGURATION}" \
      -destination 'generic/platform=iOS' \
      -derivedDataPath "$PWD/build_ios/DerivedData" \
      CODE_SIGN_IDENTITY="-" \
      CODE_SIGNING_REQUIRED=NO \
      CODE_SIGNING_ALLOWED=YES \
      AD_HOC_CODE_SIGNING_ALLOWED=YES \
      COMPILER_INDEX_STORE_ENABLE=NO 2>&1 | tee build_ios/xcodebuild.log
    XCODE_STATUS=${PIPESTATUS[0]}
    set -e
    if [ "${XCODE_STATUS}" -ne 0 ]; then
        echo "=== RINGKASAN ERROR XCODEBUILD (EXIT ${XCODE_STATUS}) ==="
        grep -nE "error:|fatal error:|BUILD FAILED" build_ios/xcodebuild.log | head -n 80 || true
        exit "${XCODE_STATUS}"
    fi

    APP_BUNDLE=$(find build_ios -type d -name "${SCHEME_NAME}.app" 2>/dev/null | head -n 1 || true)
fi

if [ -z "$APP_BUNDLE" ] || [ ! -d "$APP_BUNDLE" ]; then
    APP_BUNDLE=$(find build_ios -type d -name "*.app" 2>/dev/null | head -n 1 || true)
fi

if [ -z "$APP_BUNDLE" ] || [ ! -d "$APP_BUNDLE" ]; then
    echo "ERROR: Bundle .app tidak ditemukan!"
    exit 1
fi

echo "SUKSES: .app bundle ditemukan di: ${APP_BUNDLE}"

BUNDLE_ID="com.glitchmods.glitchmail"
SHORT_VER="6.0"
BUILD_VER="6"
if [ -x /usr/libexec/PlistBuddy ] && [ -f "${APP_BUNDLE}/Info.plist" ]; then
    BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "${APP_BUNDLE}/Info.plist" 2>/dev/null || echo "${BUNDLE_ID}")
    SHORT_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "${APP_BUNDLE}/Info.plist" 2>/dev/null || echo "${SHORT_VER}")
    BUILD_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "${APP_BUNDLE}/Info.plist" 2>/dev/null || echo "${BUILD_VER}")
fi

ARCHIVE_PATH="$PWD/build_ios/${SCHEME_NAME}.xcarchive"
rm -rf "${ARCHIVE_PATH}"
mkdir -p "${ARCHIVE_PATH}/Products/Applications"
cp -R "${APP_BUNDLE}" "${ARCHIVE_PATH}/Products/Applications/${SCHEME_NAME}.app"

if [ -d "build_ios/DerivedData/Build/Intermediates.noindex" ] || ls "${APP_BUNDLE}.dSYM" >/dev/null 2>&1; then
    DSYM_PATH=$(find build_ios -type d -name "${SCHEME_NAME}.app.dSYM" 2>/dev/null | head -n 1 || true)
    if [ -n "${DSYM_PATH}" ] && [ -d "${DSYM_PATH}" ]; then
        mkdir -p "${ARCHIVE_PATH}/dSYMs"
        cp -R "${DSYM_PATH}" "${ARCHIVE_PATH}/dSYMs/"
    fi
fi

NOW_ISO=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
cat << EOF > "${ARCHIVE_PATH}/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>ApplicationProperties</key>
    <dict>
        <key>ApplicationPath</key>
        <string>Applications/${SCHEME_NAME}.app</string>
        <key>CFBundleIdentifier</key>
        <string>${BUNDLE_ID}</string>
        <key>CFBundleShortVersionString</key>
        <string>${SHORT_VER}</string>
        <key>CFBundleVersion</key>
        <string>${BUILD_VER}</string>
        <key>SigningIdentity</key>
        <string>-</string>
    </dict>
    <key>ArchiveVersion</key>
    <integer>2</integer>
    <key>CreationDate</key>
    <date>${NOW_ISO}</date>
    <key>Name</key>
    <string>${SCHEME_NAME}</string>
    <key>SchemeName</key>
    <string>${SCHEME_NAME}</string>
</dict>
</plist>
EOF

rm -f "${ARCHIVE_DIR}/${SCHEME_NAME}.xcarchive.zip"
rm -rf "${ARCHIVE_DIR}/${SCHEME_NAME}.xcarchive"
(cd build_ios && zip -r -y -q "../${ARCHIVE_DIR}/${SCHEME_NAME}.xcarchive.zip" "${SCHEME_NAME}.xcarchive")
cp -R "${ARCHIVE_PATH}" "${ARCHIVE_DIR}/" 2>/dev/null || true

rm -rf build_ios/Payload "${IPA_DIR}/${SCHEME_NAME}.ipa"
mkdir -p build_ios/Payload
cp -R "${APP_BUNDLE}" "build_ios/Payload/${SCHEME_NAME}.app"
(cd build_ios && zip -r -y -q "../${IPA_DIR}/${SCHEME_NAME}.ipa" "Payload")

echo "=== ARTEFAK SELESAI DIRAKIT (BY: FAIZ_FAHMI_ID) ==="
ls -lh "${IPA_DIR}/"
ls -lh "${ARCHIVE_DIR}/"
