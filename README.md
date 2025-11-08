# Flutter Finance Tracker — Android + iOS + Web (Option D)

This package includes **code + one-click setup scripts** to generate platform folders and patch Android NDK automatically.
Tested for **Flutter 3.22+**.

## Quick Start (Windows PowerShell)

```powershell
cd flutter_finance_tracker_fullD
./scripts/setup.ps1
flutter run -d chrome   # or -d <your-android-device-id>
```

## Quick Start (macOS/Linux)

```bash
cd flutter_finance_tracker_fullD
bash scripts/setup.sh
flutter run -d chrome   # or -d ios / android device
```

### What the script does
1) `flutter create .` → generates android/ios/web folders
2) Patches **android/app/build.gradle** to add:
```
android {
    ndkVersion "27.0.12077973"
}
```
3) `flutter pub get`

If you already have the platform folders, you can skip scripts and just do:
```
flutter pub get
flutter run
```

### Notes
- Logout takes you to Login screen and keeps onboarding **seen** (Option A).
- Short Indian currency: `₹1.5L`, `₹2.3Cr` enabled.
- Wrap-based cards prevent overflow; charts labels trimmed/reduced.
