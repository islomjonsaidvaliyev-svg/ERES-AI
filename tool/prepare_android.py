from pathlib import Path
import shutil

source = Path("platform/android/MainActivity.kt")
target = Path("android/app/src/main/kotlin/ai/eres/eres/MainActivity.kt")
if not source.exists():
    raise SystemExit("Missing platform/android/MainActivity.kt")
if not Path("android/app/src/main/AndroidManifest.xml").exists():
    raise SystemExit("Android platform scaffold is missing; run flutter create --platforms=android --org ai.eres . first")
target.parent.mkdir(parents=True, exist_ok=True)
shutil.copyfile(source, target)

manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text()
permissions = [
    '    <uses-permission android:name="android.permission.RECORD_AUDIO" />',
    '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
]
for permission in permissions:
    if permission not in text:
        text = text.replace("<application", permission + "\n    <application", 1)
manifest.write_text(text)
print("ERES Android native bridge installed.")
