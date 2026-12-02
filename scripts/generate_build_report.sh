#!/usr/bin/env bash
set -euo pipefail

OUTPUT_DIR="${1:-DOWNLOAD}"
IPA_DIR="${OUTPUT_DIR}/03_IOS_IPA"
ARCHIVE_DIR="${OUTPUT_DIR}/04_IOS_ARCHIVE"
SCHEME_NAME=$(basename "$(find iosApp -maxdepth 1 -name '*.xcodeproj' | head -n 1)" .xcodeproj)
IPA_FILE="${IPA_DIR}/${SCHEME_NAME}.ipa"
ARCHIVE_ZIP="${ARCHIVE_DIR}/${SCHEME_NAME}.xcarchive.zip"
NOW_UTC=$(date -u +"%Y-%m-%d %H:%M:%S UTC")

file_size() {
    if [ -f "$1" ]; then
        du -h "$1" | awk '{print $1}'
    else
        echo "Tidak ditemukan"
    fi
}

file_sha256() {
    if [ -f "$1" ]; then
        if command -v shasum >/dev/null 2>&1; then
            shasum -a 256 "$1" | awk '{print $1}'
        elif command -v sha256sum >/dev/null 2>&1; then
            sha256sum "$1" | awk '{print $1}'
        else
            echo "N/A"
        fi
    else
        echo "N/A"
    fi
}

IPA_STATUS="GAGAL"
ARCHIVE_STATUS="GAGAL"
[ -f "${IPA_FILE}" ] && IPA_STATUS="TERSEDIA"
[ -f "${ARCHIVE_ZIP}" ] && ARCHIVE_STATUS="TERSEDIA"

cat << EOF
# Laporan Build Apple iOS — ${SCHEME_NAME}

**UNIVERSAL MOBILE APP FACTORY — BY: FAIZ_FAHMI_ID**

- **Nama Aplikasi:** Glitch Mail (\`${SCHEME_NAME}\`)
- **Bundle Identifier:** \`com.glitchmods.glitchmail\`
- **Versi:** \`3.0\` (Build \`3\`)
- **Minimum iOS:** \`16.0\`
- **Signing Mode:** Ad-Hoc Unsigned (\`CODE_SIGN_IDENTITY="-"\`, \`AD_HOC_CODE_SIGNING_ALLOWED=YES\`)
- **Waktu Build:** ${NOW_UTC}

---

## Ringkasan Artefak Distribusi

| Artefak | Lokasi | Status | Ukuran | SHA-256 |
| :--- | :--- | :--- | :--- | :--- |
| Apple iOS IPA | \`${IPA_FILE}\` | ${IPA_STATUS} | $(file_size "${IPA_FILE}") | \`$(file_sha256 "${IPA_FILE}")\` |
| Apple iOS XCArchive | \`${ARCHIVE_ZIP}\` | ${ARCHIVE_STATUS} | $(file_size "${ARCHIVE_ZIP}") | \`$(file_sha256 "${ARCHIVE_ZIP}")\` |

---

## Panduan Instalasi & Distribusi

### 1. Instalasi IPA (Sideloading / Pengujian Perangkat)
Karena berkas \`${SCHEME_NAME}.ipa\` dirakit dengan penandatanganan Ad-Hoc tanpa sertifikat berbayar Apple Developer, pilih salah satu metode berikut untuk memasang ke iPhone/iPad:
- **Sideloadly (Windows / macOS):** Buka Sideloadly, hubungkan iPhone via USB, seret \`${SCHEME_NAME}.ipa\`, masukkan Apple ID Anda, lalu klik **Start**. Setelah terpasang, buka *Settings > General > VPN & Device Management* untuk memercayai profil pengembang.
- **AltStore / SideStore:** Kirim \`${SCHEME_NAME}.ipa\` ke iPhone melalui AirDrop/Files, buka di aplikasi AltStore untuk menandatangani dan memasang langsung.
- **TrollStore (Perangkat yang didukung):** Impor \`${SCHEME_NAME}.ipa\` langsung untuk instalasi permanen tanpa batas 7 hari.

### 2. Distribusi App Store / TestFlight via XCArchive
1. Ekstrak \`${SCHEME_NAME}.xcarchive.zip\` di komputer macOS yang sudah terpasang Xcode.
2. Klik dua kali \`${SCHEME_NAME}.xcarchive\` untuk membukanya di **Xcode Organizer** (*Window > Organizer*).
3. Pilih **Distribute App** > **App Store Connect** (atau **Ad Hoc** / **Release Testing**), lalu pilih Tim Apple Developer berbayar Anda untuk melakukan re-signing dan mengunggah ke App Store Connect / TestFlight.
EOF
