from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]/'android'
manifest=root/'app/src/main/AndroidManifest.xml'
if not manifest.exists(): raise SystemExit('Android project not found. Run: npx cap add android')
s=manifest.read_text()
if 'android.permission.CAMERA' not in s:
    s=s.replace('<manifest ', '<manifest xmlns:tools="http://schemas.android.com/tools" ',1) if 'xmlns:tools=' not in s else s
    s=s.replace('<application', '    <uses-permission android:name="android.permission.CAMERA" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />\n    <application',1)
manifest.write_text(s)
# Capacitor 7 generated projects define minSdkVersion in variables.gradle.
vp=root/'variables.gradle'
if vp.exists():
    v=vp.read_text()
    v2=re.sub(r'minSdkVersion\s*=\s*\d+', 'minSdkVersion = 26', v)
    if v2==v and 'minSdkVersion' not in v: print('WARNING: minSdkVersion not found in variables.gradle; set it to 26 in Android Studio.')
    vp.write_text(v2)
print('Configured CAMERA permission and minimum Android API 26 (Android 8.0).')
