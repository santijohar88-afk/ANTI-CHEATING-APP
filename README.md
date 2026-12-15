# EKII / EKIII Examination System — Offline Android project

This project wraps the existing recovery/mobile-improved examination HTML in a Capacitor Android app. Both student and teacher features are retained in the bundled `www/index.html`.

## What is included

- The exact examination HTML source used for this conversion (`www/index.html`).
- The original embedded PNG favicon extracted as `resources/icon.png` and `www/icon-192.png`.
- Local web manifest and service worker files referenced by the HTML.
- Capacitor configuration using the secure local Android WebView origin (`https://localhost`).
- Android configuration helper to add camera permission and set minimum Android API 26 (Android 8.0).

## Build on Windows

Install **Node.js 20+**, **Android Studio**, Android SDK Platform 35 (or the platform required by the installed Capacitor release), and a compatible JDK (Android Studio's bundled JBR is recommended).

Open PowerShell in this folder and run:

```powershell
npm install
npx cap add android
python scripts/configure-android.py
npx cap sync android
npx cap open android
```

In Android Studio, wait for Gradle sync, then choose **Build > Build Bundle(s) / APK(s) > Build APK(s)**. For a distributable release, create/sign an APK using **Build > Generate Signed Bundle / APK**. The debug APK is normally under `android/app/build/outputs/apk/debug/`.

After changing `www/index.html`, run `npx cap sync android` again before rebuilding.

## Offline behavior and caveats

- The examination HTML and its inline JavaScript/CSS are packaged inside the app. The app does not need a web server, Wi-Fi, or mobile data to launch.
- The current HTML includes localStorage/sessionStorage progress snapshots, a backup snapshot, resume logic, QR generation, QR decoding, live camera scanning, and image-upload scanning. Those features were preserved; they have **not** been certified by a real-device test as part of this project packaging.
- Android camera scanning requires the CAMERA permission. On first use, grant camera access. If live scanning is unavailable, use the in-app image/screenshot upload path.
- Local progress can still be lost if the user clears app storage, uninstalls the app, or the OS/storage fails. This wrapper does not add cloud backup.
- Android 8.0 is the configured minimum (API 26). Test on the actual Android versions and camera hardware used by the school.
- The HTML has print/export features that may open a new window; test these in the Android WebView before relying on them. Some browser-specific export/print behavior may need native handling.

## Security notes

The app is designed to work offline, but a locally installed APK cannot prevent a technically capable user from inspecting or modifying their own device/app data. Do not treat client-side exam controls as tamper-proof. Use teacher-side verification and secure operational procedures for high-stakes examinations.

## Project status

This is a prepared Capacitor source project. It is **not a compiled or signed APK**. APK compilation/signing requires Android SDK/Gradle components and a signing key on the build machine.

## One-click build helper (Windows)

1. Install Android Studio and its Android SDK (Platform 35), Node.js 20+, Python 3, and use Android Studio's bundled JDK 21 (or install JDK 21).
2. Open/extract this project folder on your Windows PC.
3. Double-click `BUILD-APK-WINDOWS.bat` and allow the first-time dependency download and Gradle setup to finish. Internet is needed on the build computer for first-time setup; the resulting exam app is designed to run offline.
4. The debug APK will be copied to `dist\EKII_EKIII_Examination_System-debug.apk`.
5. For distribution, open the Android project in Android Studio and use **Build > Generate Signed Bundle / APK > APK** to create a signed release APK. Keep the keystore and passwords private and backed up.

The helper requires the Android SDK and downloads Capacitor/Gradle dependencies during the first build. This ZIP is a build kit, not a precompiled APK.

## Build without Android Studio (recommended for low-spec laptops)

This project includes a GitHub Actions cloud build workflow at `.github/workflows/build-apk.yml`. It builds on a GitHub-hosted computer, so Android Studio and the Android SDK do not need to be installed on your Celeron laptop.

1. Create a GitHub account and a new repository (a private repository is recommended).
2. Upload the contents of this project folder to the repository, keeping the `.github/workflows/build-apk.yml` file at exactly that path.
3. In the repository, open **Actions** and allow workflows if GitHub asks.
4. Select **Build EKII-EKIII Android APK**, choose **Run workflow**, and run it on the default branch.
5. Wait for the workflow to finish successfully. Open that run and download the artifact named **EKII-EKIII-Examination-System-debug-APK**.
6. Extract the downloaded artifact ZIP. It contains `app-debug.apk`. Transfer it to an Android phone and install it (allow installation from that file manager if Android asks).

This produces a debug APK for testing, not a signed release APK for public distribution. Do not share a debug APK as a trusted official release. A signed release needs a protected signing key and a separate release workflow.

The cloud build requires internet access and a GitHub account. The resulting app's bundled examination content is intended to run offline; validate airplane-mode behavior and camera/QR features on your actual devices before distributing it.
