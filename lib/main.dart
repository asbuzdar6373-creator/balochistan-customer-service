
name: Build Android APK

on:
  workflow_dispatch:
  push:
    branches:
      - main

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout Repository
        uses: actions/checkout@v4

      - name: Setup Java 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Check Flutter Project
        run: |
          test -f pubspec.yaml

      - name: Create Android Project If Missing
        run: |
          if [ ! -d android ]; then
            flutter create . --platforms=android --org com.example
          fi

      - name: Configure Firebase
        run: |
          python3 - <<'PY'
          from pathlib import Path
          import shutil
          import re

          root_json = Path("google-services.json")
          app_json = Path("android/app/google-services.json")

          if root_json.exists():
              app_json.parent.mkdir(parents=True, exist_ok=True)
              shutil.copy2(root_json, app_json)
          elif not app_json.exists():
              raise SystemExit("Firebase JSON file missing")

          kts = Path("android/settings.gradle.kts")
          groovy = Path("android/settings.gradle")

          if kts.exists():
              settings = kts
              declaration = 'id("com.google.gms.google-services") version "4.4.2" apply false'
          elif groovy.exists():
              settings = groovy
              declaration = "id 'com.google.gms.google-services' version '4.4.2' apply false"
          else:
              raise SystemExit("Settings Gradle missing")

          def add_plugin(path, declaration):
              content = path.read_text()
              if "com.google.gms.google-services" in content:
                  return
              if not re.search(r'plugins\s*\{', content):
                  raise SystemExit("Gradle plugins block missing")
              content = re.sub(
                  r'plugins\s*\{',
                  lambda m: m.group(0) + '\n    ' + declaration,
                  content,
                  count=1
              )
              path.write_text(content)

          add_plugin(settings, declaration)

          app_kts = Path("android/app/build.gradle.kts")
          app_groovy = Path("android/app/build.gradle")

          if app_kts.exists():
              app = app_kts
              plugin = 'id("com.google.gms.google-services")'
          elif app_groovy.exists():
              app = app_groovy
              plugin = "id 'com.google.gms.google-services'"
          else:
              raise SystemExit("App Gradle missing")

          add_plugin(app, plugin)
          print("Firebase configured")
          PY

      - name: Disable Lint Across All Android Modules
        run: |
          python3 - <<'PY'
          from pathlib import Path

          kts = Path("android/build.gradle.kts")
          groovy = Path("android/build.gradle")

          if kts.exists():
              path = kts
              marker = "// DISABLE ALL ANDROID LINT TASKS"
              code = """
          // DISABLE ALL ANDROID LINT TASKS
          subprojects {
              tasks.configureEach {
                  if (name.contains("lint", ignoreCase = true)) {
                      enabled = false
                  }
              }
          }
          """
          elif groovy.exists():
              path = groovy
              marker = "// DISABLE ALL ANDROID LINT TASKS"
              code = """
          // DISABLE ALL ANDROID LINT TASKS
          subprojects {
              tasks.configureEach {
                  if (name.toLowerCase().contains("lint")) {
                      enabled = false
                  }
              }
          }
          """
          else:
              raise SystemExit("Root Android Gradle file missing")

          content = path.read_text()
          if marker not in content:
              path.write_text(content + "\n" + code)

          print("Lint disabled across Android modules")
          PY

      - name: Install Flutter Dependencies
        run: flutter pub get

      - name: Build Release APK
        run: flutter build apk --release

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: Balochistan-Customer-Service-APK
          path: build/app/outputs/flutter-apk/app-release.apk
          if-no-files-found: error
          retention-days: 14
