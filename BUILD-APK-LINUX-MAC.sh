#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v node >/dev/null || { echo 'Install Node.js 20+'; exit 1; }
command -v npm >/dev/null || { echo 'Install npm'; exit 1; }
command -v java >/dev/null || { echo 'Install JDK 21 / Android Studio JBR'; exit 1; }
node -e "if (+process.versions.node.split('.')[0] < 20) process.exit(1)" || { echo 'Node.js 20+ required'; exit 1; }
npm install
[ -d android ] || npx cap add android
python3 scripts/configure-android.py
npx cap sync android
(cd android && ./gradlew assembleDebug)
mkdir -p dist
cp android/app/build/outputs/apk/debug/app-debug.apk dist/EKII_EKIII_Examination_System-debug.apk
echo 'APK created: dist/EKII_EKIII_Examination_System-debug.apk'
