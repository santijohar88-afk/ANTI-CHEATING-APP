$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

function Require-Command($Name, $Hint) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "$Name was not found. $Hint"
  }
}

Require-Command node 'Install Node.js 20 or newer, then reopen PowerShell.'
Require-Command npm 'Install Node.js 20 or newer, then reopen PowerShell.'
Require-Command java 'Install Android Studio and use its bundled JBR, or install JDK 21.'

$nodeMajor = [int]((node -p "process.versions.node.split('.')[0]").Trim())
if ($nodeMajor -lt 20) { throw "Node.js 20+ is required. Detected: $(node --version)" }

if (-not $env:ANDROID_HOME -and -not $env:ANDROID_SDK_ROOT) {
  $defaultSdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
  if (Test-Path $defaultSdk) { $env:ANDROID_HOME = $defaultSdk; $env:ANDROID_SDK_ROOT = $defaultSdk }
}
if (-not $env:ANDROID_HOME -and -not $env:ANDROID_SDK_ROOT) {
  throw 'Android SDK not found. Install Android Studio and Android SDK Platform 35, then set ANDROID_HOME (normally %LOCALAPPDATA%\Android\Sdk).'
}

Write-Host '1/5 Installing Capacitor dependencies...' -ForegroundColor Cyan
npm install

if (-not (Test-Path (Join-Path $ProjectRoot 'android'))) {
  Write-Host '2/5 Creating native Android project...' -ForegroundColor Cyan
  npx cap add android
} else {
  Write-Host '2/5 Existing android project found; keeping it.' -ForegroundColor Cyan
}

Write-Host '3/5 Applying Android 8.0 minimum and camera permission...' -ForegroundColor Cyan
python scripts/configure-android.py

Write-Host '4/5 Syncing bundled offline web assets...' -ForegroundColor Cyan
npx cap sync android

Write-Host '5/5 Building debug APK...' -ForegroundColor Cyan
Push-Location (Join-Path $ProjectRoot 'android')
try {
  if (Test-Path '.\gradlew.bat') { .\gradlew.bat assembleDebug }
  else { throw 'Gradle wrapper not found in android folder.' }
} finally { Pop-Location }

$apk = Join-Path $ProjectRoot 'android\app\build\outputs\apk\debug\app-debug.apk'
if (-not (Test-Path $apk)) { throw 'Gradle finished but the expected APK was not found.' }
$dist = Join-Path $ProjectRoot 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$target = Join-Path $dist 'EKII_EKIII_Examination_System-debug.apk'
Copy-Item $apk $target -Force
Write-Host "SUCCESS: APK created at $target" -ForegroundColor Green
Write-Host 'This is a debug APK for testing. Generate a signed release APK in Android Studio before public distribution.' -ForegroundColor Yellow
