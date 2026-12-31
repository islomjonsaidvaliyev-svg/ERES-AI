#!/usr/bin/env python3
"""Prepare generated Flutter Android project for ERES offline background voice."""
from pathlib import Path
import re

ROOT = Path(".")
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
APP_GRADLE = ROOT / "android/app/build.gradle.kts"
APP_GRADLE_GROOVY = ROOT / "android/app/build.gradle"
TEMPLATE_DIR = ROOT / "tool/android"

if not MANIFEST.exists():
    raise SystemExit("Android manifest not found. Run flutter create --platforms=android . first.")

main_candidates = list((ROOT / "android/app/src/main/kotlin").rglob("MainActivity.kt"))
if not main_candidates:
    raise SystemExit("MainActivity.kt not found in generated Android project.")
main_activity = main_candidates[0]
main_text = main_activity.read_text(encoding="utf-8")
match = re.search(r"^package\s+([A-Za-z0-9_.]+)", main_text, re.MULTILINE)
if not match:
    raise SystemExit("Could not detect Android package from MainActivity.kt.")
package = match.group(1)

content = MANIFEST.read_text(encoding="utf-8")
permissions = [
    "android.permission.RECORD_AUDIO",
    "android.permission.INTERNET",
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_MICROPHONE",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.WAKE_LOCK",
    "com.android.alarm.permission.SET_ALARM",
    "android.permission.READ_CONTACTS",
    "android.permission.RECEIVE_BOOT_COMPLETED",
    "android.permission.VIBRATE",
]
for permission in permissions:
    if permission not in content:
        content = content.replace(
            "<application",
            f'    <uses-permission android:name="{permission}" />\n    <application',
            1,
        )

queries = """    <queries>
        <intent>
            <action android:name="android.speech.action.RECOGNIZE_SPEECH" />
        </intent>
        <intent>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LAUNCHER" />
        </intent>
        <intent>
            <action android:name="android.intent.action.WEB_SEARCH" />
        </intent>
        <intent>
            <action android:name="android.intent.action.DIAL" />
            <data android:scheme="tel" />
        </intent>
        <intent>
            <action android:name="android.intent.action.SENDTO" />
            <data android:scheme="smsto" />
        </intent>
        <intent>
            <action android:name="android.intent.action.SET_ALARM" />
        </intent>
        <package android:name="org.telegram.messenger" />
        <package android:name="com.google.android.youtube" />
        <package android:name="com.android.chrome" />
        <package android:name="com.google.android.apps.maps" />
        <package android:name="com.android.settings" />
        <package android:name="com.google.android.gm" />
        <package android:name="com.android.vending" />
        <package android:name="com.android.camera" />
    </queries>
"""
if "<queries>" not in content:
    content = content.replace("<application", queries + "    <application", 1)
else:
    extra_queries = [
        ('android.speech.action.RECOGNIZE_SPEECH', '''        <intent>
            <action android:name="android.speech.action.RECOGNIZE_SPEECH" />
        </intent>'''),
        ('android.intent.action.MAIN', '''        <intent>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LAUNCHER" />
        </intent>'''),
        ('android.intent.action.WEB_SEARCH', '''        <intent>
            <action android:name="android.intent.action.WEB_SEARCH" />
        </intent>'''),
        ('android.intent.action.DIAL', '''        <intent>
            <action android:name="android.intent.action.DIAL" />
            <data android:scheme="tel" />
        </intent>'''),
        ('android.intent.action.SENDTO', '''        <intent>
            <action android:name="android.intent.action.SENDTO" />
            <data android:scheme="smsto" />
        </intent>'''),
        ('android.intent.action.SET_ALARM', '''        <intent>
            <action android:name="android.intent.action.SET_ALARM" />
        </intent>'''),
    ]
    for marker, query_xml in extra_queries:
        if marker not in content:
            content = content.replace("</queries>", query_xml + "\n    </queries>", 1)

# Android 11+ package visibility: expose only the apps shown in ERES App Control.
app_packages = [
    "org.telegram.messenger",
    "com.google.android.youtube",
    "com.android.chrome",
    "com.google.android.apps.maps",
    "com.android.settings",
    "com.google.android.gm",
    "com.android.vending",
    "com.android.camera",
]
for app_package in app_packages:
    package_query = f'<package android:name="{app_package}" />'
    if package_query not in content:
        content = content.replace("</queries>", f"        {package_query}\n    </queries>", 1)

service_declaration = f"""        <service
            android:name="{package}.voice.EresVoiceService"
            android:exported="false"
            android:stopWithTask="false"
            android:foregroundServiceType="microphone" />
"""
if "EresVoiceService" not in content:
    content = content.replace("</application>", service_declaration + "    </application>", 1)

notification_receivers = """        <receiver
            android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver
            android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
            </intent-filter>
        </receiver>
"""
if "ScheduledNotificationReceiver" not in content:
    content = content.replace("</application>", notification_receivers + "    </application>", 1)
MANIFEST.write_text(content, encoding="utf-8")

gradle = APP_GRADLE if APP_GRADLE.exists() else APP_GRADLE_GROOVY
if not gradle.exists():
    raise SystemExit("app/build.gradle(.kts) not found.")
gradle_text = gradle.read_text(encoding="utf-8")

# Keep Android builds aligned with current notification plugin requirements.
if gradle.name.endswith(".kts"):
    gradle_text = re.sub(
        r"compileSdk\s*=\s*(?:flutter\.compileSdkVersion|[0-9]+)",
        "compileSdk = 37",
        gradle_text,
        count=1,
    )
    if "isCoreLibraryDesugaringEnabled" not in gradle_text:
        gradle_text = re.sub(
            r"(compileOptions\s*\{)",
            r"\1\n        isCoreLibraryDesugaringEnabled = true",
            gradle_text,
            count=1,
        )
    required_dependencies = [
        '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")',
        '    implementation("com.alphacephei:vosk-android:0.3.75")',
    ]
else:
    gradle_text = re.sub(
        r"compileSdkVersion\s+(?:flutter\.compileSdkVersion|[0-9]+)",
        "compileSdkVersion 37",
        gradle_text,
        count=1,
    )
    if "coreLibraryDesugaringEnabled true" not in gradle_text:
        gradle_text = re.sub(
            r"(compileOptions\s*\{)",
            r"\1\n        coreLibraryDesugaringEnabled true",
            gradle_text,
            count=1,
        )
    required_dependencies = [
        "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'",
        "    implementation 'com.alphacephei:vosk-android:0.3.75'",
    ]

dependency_block = re.search(r"dependencies\s*\{", gradle_text)
if dependency_block is None:
    # Flutter's generated Kotlin DSL template may omit this block entirely.
    dependency_lines = "\n".join(required_dependencies)
    gradle_text = gradle_text.rstrip() + "\n\ndependencies {\n" + dependency_lines + "\n}\n"
else:
    for dependency in required_dependencies:
        marker = "coreLibraryDesugaring" if "coreLibraryDesugaring" in dependency else "com.alphacephei:vosk-android"
        if marker not in gradle_text:
            gradle_text = re.sub(
                r"(dependencies\s*\{)",
                lambda match: match.group(1) + "\n" + dependency,
                gradle_text,
                count=1,
            )

if "coreLibraryDesugaring" not in gradle_text or "desugar_jdk_libs" not in gradle_text:
    raise SystemExit("Core library desugaring dependency was not configured.")
if "com.alphacephei:vosk-android" not in gradle_text:
    raise SystemExit("Vosk Android dependency was not configured.")

# Always write the Gradle changes. The previous code only wrote inside the
# Vosk fallback branch, so desugaring could be enabled without its dependency.
gradle.write_text(gradle_text, encoding="utf-8")

voice_dir = ROOT / "android/app/src/main/kotlin" / Path(*package.split(".")) / "voice"
voice_dir.mkdir(parents=True, exist_ok=True)
service_template = (TEMPLATE_DIR / "EresVoiceService.kt.tpl").read_text(encoding="utf-8")
(voice_dir / "EresVoiceService.kt").write_text(
    service_template.replace("__PACKAGE__", package), encoding="utf-8"
)

activity_template = (TEMPLATE_DIR / "MainActivity.kt.tpl").read_text(encoding="utf-8")
main_activity.write_text(activity_template.replace("__PACKAGE__", package), encoding="utf-8")

print(f"ERES Android voice service configured for package {package}.")
