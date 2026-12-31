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
network_source = Path("platform/android/eres_network_security_config.xml")
network_target = Path("android/app/src/main/res/xml/eres_network_security_config.xml")
if not network_source.exists():
    raise SystemExit("Missing platform/android/eres_network_security_config.xml")
network_target.parent.mkdir(parents=True, exist_ok=True)
shutil.copyfile(network_source, network_target)

service_source = Path("platform/android/EresCompanionService.kt")
service_target = target.parent / "EresCompanionService.kt"
if not service_source.exists():
    raise SystemExit("Missing platform/android/EresCompanionService.kt")
shutil.copyfile(service_source, service_target)

manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text()
if 'android:networkSecurityConfig=' not in text:
    text = text.replace("<application", '<application android:networkSecurityConfig="@xml/eres_network_security_config"', 1)
permissions = [
    '    <uses-permission android:name="android.permission.INTERNET" />',
    '    <uses-permission android:name="android.permission.RECORD_AUDIO" />',
    '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
    '    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />',
    '    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />',
    '    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />',
]
for permission in permissions:
    if permission not in text:
        text = text.replace("<application", permission + "\n    <application", 1)
service = """        <service
            android:name="ai.eres.eres.EresCompanionService"
            android:exported="false"
            android:stopWithTask="false"
            android:foregroundServiceType="specialUse">
            <property
                android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
                android:value="User-started ERES assistant companion session with visible controls" />
        </service>
"""
if "ai.eres.eres.EresCompanionService" not in text:
    text = text.replace("</application>", service + "    </application>")
manifest.write_text(text)
print("ERES Android native bridge installed.")
