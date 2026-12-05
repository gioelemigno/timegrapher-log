# Prompt: recreate the Flutter → Android APK build environment

You are a coding agent in a clean **Linux x86_64 cloud container** (Ubuntu 24.04, root user, no Android Studio, no GUI). Your job: recreate **exactly** the environment below, build the included "Hello World" Flutter app into a release APK, and verify it. Work step by step, run every command, and check the result of each step against the "Expected" lines. If a result differs, stop and report the difference instead of improvising.

All paths are absolute and must be kept as written (`/home/claude/...`), because several files (`local.properties`, Flutter settings) record them.

## 0. The target environment (reference)

| Component | Exact version |
|---|---|
| OS | Linux x86_64, Ubuntu 24.04, running as **root** |
| Java | OpenJDK **21.0.x** (`/usr/lib/jvm/java-21-openjdk-amd64`), `JAVA_HOME` set to it. Code is compiled for Java 17 target by the project |
| Flutter | **3.47.9**, channel `stable`, commit `c197ca5199e9ee5661e865596c9c07294dfab51c`, cloned from https://github.com/flutter/flutter.git into `/home/claude/flutter` |
| Dart | 3.13.7 (bundled with Flutter) |
| Android command-line tools | **12.0** (`cmdline-tools;12.0`), from `commandlinetools-linux-11076708_latest.zip` (153,607,504 bytes), installed at `/home/claude/android-sdk/cmdline-tools/latest` |
| Android SDK root | `/home/claude/android-sdk` |
| SDK packages | `platform-tools` 37.0.1 · `platforms;android-34` · `platforms;android-35` · `platforms;android-36` · `platforms;android-37.0` · `build-tools;36.0.0` · `ndk;28.2.13676358` · `cmake;3.22.1` |
| Gradle | **9.3.1** (`gradle-9.3.1-all`, downloaded by the project's Gradle wrapper, not installed by hand) |
| Android Gradle Plugin | **9.1.0** · Kotlin Gradle plugin **2.4.0** (set by the Flutter template) |
| Python | 3.13 (only for helper scripts), `git`, `unzip`, `curl`, `wget` available |

Note: the original install commands were not saved, so section 2 is a faithful reconstruction. The versions above were read from the working machine and are the source of truth.

### Environment variables (set them in every shell that builds)

```bash
export ANDROID_HOME=/home/claude/android-sdk
export ANDROID_SDK_ROOT=/home/claude/android-sdk
export PATH=/home/claude/flutter/bin:$PATH:/home/claude/android-sdk/cmdline-tools/latest/bin
export CI=true          # silences Flutter's interactive/telemetry prompts
```

`JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64` must also be set.

### Network facts

Outbound traffic goes through an allowlist proxy that is already configured (`HTTPS_PROXY`, Java `JAVA_TOOL_OPTIONS` with proxy and trust store). Never disable TLS verification or unset the proxy. Hosts confirmed reachable: `github.com`, `dl.google.com`, `maven.google.com` (`dl.google.com/dl/android/maven2`), `services.gradle.org`, `pub.dev`, `storage.googleapis.com`, `repo.maven.apache.org`. The very first Gradle build sometimes fails on a network hiccup while downloading; **a retry succeeds**, so always build with the retry loop in section 4.

## 1. Flutter SDK

```bash
mkdir -p /home/claude && cd /home/claude
git clone --branch stable https://github.com/flutter/flutter.git flutter
cd flutter && git checkout c197ca5199e9ee5661e865596c9c07294dfab51c   # = Flutter 3.47.9
```

Expected: `git rev-parse HEAD` prints `c197ca5199e9ee5661e865596c9c07294dfab51c`. (The working machine stays on the `stable` branch at that commit.)

Then let Flutter fetch Dart and the engine, and point it at the SDK:

```bash
flutter --version                 # Expected: Flutter 3.47.9 • Dart 3.13.7 • DevTools 2.60.0
flutter config --android-sdk /home/claude/android-sdk
flutter precache --android
```

Expected: `~/.config/flutter/settings` contains `{ "android-sdk": "/home/claude/android-sdk" }`. A warning that Flutter is being run as root is normal; ignore it.

## 2. Android SDK (reconstruction)

```bash
mkdir -p /home/claude/android-sdk-dl /home/claude/android-sdk/cmdline-tools
cd /home/claude/android-sdk-dl
curl -fL -o cmdline-tools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
ls -l cmdline-tools.zip                      # Expected: 153607504 bytes
unzip -q cmdline-tools.zip -d /home/claude/android-sdk/cmdline-tools
mv /home/claude/android-sdk/cmdline-tools/cmdline-tools /home/claude/android-sdk/cmdline-tools/latest
cat /home/claude/android-sdk/cmdline-tools/latest/source.properties   # Expected: Pkg.Revision=12.0

export ANDROID_HOME=/home/claude/android-sdk ANDROID_SDK_ROOT=/home/claude/android-sdk
export PATH=$PATH:/home/claude/android-sdk/cmdline-tools/latest/bin
yes | sdkmanager --licenses
sdkmanager "platform-tools" "build-tools;36.0.0" \
  "platforms;android-34" "platforms;android-35" "platforms;android-36" "platforms;android-37.0" \
  "ndk;28.2.13676358" "cmake;3.22.1"
sdkmanager --list_installed
```

Expected: `--list_installed` shows exactly the eight packages of the table in section 0 (a warning "SDK XML version 4 ... only understands up to 3" is normal). `/home/claude/android-sdk/licenses/` holds eight files: `android-googletv-license`, `android-googlexr-license`, `android-sdk-arm-dbt-license`, `android-sdk-license`, `android-sdk-preview-license`, `google-gdk-license`, `microxr-sysimage-license`, `mips-android-sysimage-license`.

Then:

```bash
flutter doctor -v
```

Expected on the working machine: Flutter ✓ (3.47.9, Dart 3.13.7), Android toolchain ✓ ("Android SDK version 36.0.0", "Platform android-37.0, build-tools 36.0.0", Java 21.0.x from JAVA_HOME, "All Android licenses accepted"), Network resources ✓. The Linux toolchain shows ✗ (GTK 3 missing) and Chrome may or may not be present: both are irrelevant for building APKs. There is no Android Studio.

## 3. The Hello World app

Create the project exactly like this, then overwrite two files.

```bash
cd /home/claude
flutter create hello_app --org com.example --platforms android
rm -f /home/claude/hello_app/test/widget_test.dart   # the template test refers to the old counter app
```

Result: package/applicationId `com.example.hello_app`, project at `/home/claude/hello_app`, `.metadata` records revision `c197ca5199e9ee5661e865596c9c07294dfab51c`, and `android/local.properties` contains `sdk.dir=/home/claude/android-sdk` and `flutter.sdk=/home/claude/flutter`.

**`/home/claude/hello_app/lib/main.dart`** (replace the whole file):

```dart
import 'package:flutter/material.dart';

void main() => runApp(const HelloApp());

class HelloApp extends StatelessWidget {
  const HelloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hello World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HelloScreen(),
    );
  }
}

class HelloScreen extends StatefulWidget {
  const HelloScreen({super.key});

  @override
  State<HelloScreen> createState() => _HelloScreenState();
}

class _HelloScreenState extends State<HelloScreen> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My First App')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Hello, World!',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('You tapped the button $_taps times'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => _taps++),
              child: const Text('Tap me'),
            ),
          ],
        ),
      ),
    );
  }
}
```

**`/home/claude/hello_app/pubspec.yaml`** (comments of the template removed; keep this content):

```yaml
name: hello_app
description: "A new Flutter project."
publish_to: 'none' # Remove this line if you wish to publish to pub.dev
version: 1.0.0+1
environment:
  sdk: ^3.13.7
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
flutter:
  uses-material-design: true
  # see https://flutter.dev/to/font-from-package
```

Then run `cd /home/claude/hello_app && flutter pub get`.

`analysis_options.yaml` is the template one (`include: package:flutter_lints/flutter.yaml`, `analyzer: exclude: [build/**, android/**]`). Do not change it.

### Android files generated by the template (check, do not edit)

`android/settings.gradle.kts`:

```kotlin
pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.1.0" apply false
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
}

include(":app")
```

`android/app/build.gradle.kts`:

```kotlin
plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.hello_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.hello_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
```

`android/gradle.properties`:

```properties
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError
android.useAndroidX=true
# This newDsl flag was added by the Flutter template
android.newDsl=false
# This builtInKotlin flag was added by the Flutter template
android.builtInKotlin=false
```

`android/gradle/wrapper/gradle-wrapper.properties`:

```properties
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-9.3.1-all.zip
```

If any of these differ from what `flutter create` produced on your machine, tell me which and why (it would mean a different Flutter version was installed).

The release build is signed with the **debug key** (`signingConfig = signingConfigs.getByName("debug")`); Gradle creates `~/.android/debug.keystore` by itself. This is intended: the APKs are for sideloading, not for the Play Store.

## 4. Build the APK

```bash
cd /home/claude/hello_app
export ANDROID_HOME=/home/claude/android-sdk ANDROID_SDK_ROOT=/home/claude/android-sdk \
       PATH=/home/claude/flutter/bin:$PATH:/home/claude/android-sdk/cmdline-tools/latest/bin CI=true
flutter analyze
rm -f build/app/outputs/flutter-apk/app-release.apk
for i in 1 2 3 4 5; do
  flutter build apk --release > /tmp/build.log 2>&1 && break
  sleep 90
done
tail -4 /tmp/build.log
ls -l build/app/outputs/flutter-apk/app-release.apk
```

The first build downloads Gradle 9.3.1, AGP, Kotlin and many Maven artifacts and takes **several minutes (about 4 to 8)**. Run it in the background (or with a long timeout) and poll the log; do not start a second build while one is running. After a failed first attempt, check the last lines of `/tmp/build.log`: a network error means retry, any other error means stop and report it.

Expected:
- `flutter analyze` prints `No issues found!`
- the log ends with `✓ Built build/app/outputs/flutter-apk/app-release.apk (~42 MB)`; the reference APK is **43,980,544 bytes** (the size may differ by a few KB; the MaterialIcons font is tree-shaken, this is normal)
- Optional checks: `apkanalyzer manifest application-id build/app/outputs/flutter-apk/app-release.apk` → `com.example.hello_app`; `apkanalyzer manifest permissions ...` → no permissions at all.

Copy the result to `/home/claude/hello-world.apk` and hand it over.

## 5. Habits of the original workflow (keep them)

- Long commands (full builds, `flutter test`) run in the **background**, writing to a log file that is polled; a foreground command is limited to about 10 minutes.
- When running tests, never kill Flutter's test process with a `pkill -f ...` command whose own text contains the process name: it kills your own shell.
- After changing database schemas that use code generation (Drift), run `dart run build_runner build --delete-conflicting-outputs`.
- `flutter format lib test` works; `dart format` is not on the PATH.
- `pip` installs, if ever needed, require `--break-system-packages`.
- Android permissions of a built APK are checked with `apkanalyzer manifest permissions <apk>`.
- Keep a numbered copy of every APK in `/home/claude/` (for example `timegrapher-log-m5e.apk`) so earlier versions remain available.

## 6. What to report back

1. The output of `flutter --version`, `java -version` and `sdkmanager --list_installed`.
2. The result of every "Expected" check, marking any that failed.
3. The size and `md5sum` of `/home/claude/hello-world.apk`, and how many build attempts were needed.
4. Any command you had to change, and why.

## 7. Out of scope for now

The second app, "Timegrapher Log" (package `com.example.timegrapher_log`, project `/home/claude/timegrapher_log`), will be exported later; it needs more packages from pub.dev (Riverpod, Drift, camera, sensors_plus, share_plus and others) but no other tool beyond the ones above. Do not create or look for it now.
