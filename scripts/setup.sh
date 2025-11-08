#!/usr/bin/env bash
set -e
NDK_VERSION="${1:-27.0.12077973}"

echo "Running flutter create ."
flutter create .

echo "Ensuring ndkVersion in android/app/build.gradle(.kts)"
GRADLE="android/app/build.gradle"
KTS="android/app/build.gradle.kts"
if [ -f "$GRADLE" ]; then
  if ! grep -q "ndkVersion" "$GRADLE"; then
    awk -v ndk="$NDK_VERSION" '
      BEGIN{patched=0}
      {print}
      /android[[:space:]]*{/ && !patched { print "    ndkVersion '\''" ndk "'\''"; patched=1 }
    ' "$GRADLE" > "$GRADLE.tmp" && mv "$GRADLE.tmp" "$GRADLE"
    echo "Patched $GRADLE with ndkVersion $NDK_VERSION"
  fi
elif [ -f "$KTS" ]; then
  if ! grep -q "ndkVersion" "$KTS"; then
    awk -v ndk="$NDK_VERSION" '
      BEGIN{patched=0}
      {print}
      /android[[:space:]]*{/ && !patched { print "    ndkVersion = \"" ndk "\""; patched=1 }
    ' "$KTS" > "$KTS.tmp" && mv "$KTS.tmp" "$KTS"
    echo "Patched $KTS with ndkVersion $NDK_VERSION"
  fi
fi

echo "Running flutter pub get"
flutter pub get

echo "Done. Try: flutter run -d chrome"
