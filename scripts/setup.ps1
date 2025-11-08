Param(
    [string]$NdkVersion = "27.0.12077973"
)

Write-Host "Running flutter create ."
flutter create .
if ($LASTEXITCODE -ne 0) { throw "flutter create failed" }

Write-Host "Ensuring ndkVersion in android/app/build.gradle"
$gradle = "android/app/build.gradle"
$kts = "android/app/build.gradle.kts"
if (Test-Path $gradle) {
    $content = Get-Content $gradle -Raw
    if ($content -notmatch "ndkVersion") {
        $content = $content -replace "(android\s*\{)","`$1`n    ndkVersion '$NdkVersion'"
        Set-Content $gradle $content -Encoding UTF8
        Write-Host "Patched $gradle with ndkVersion $NdkVersion"
    }
} elseif (Test-Path $kts) {
    $content = Get-Content $kts -Raw
    if ($content -notmatch "ndkVersion") {
        $content = $content -replace "(android\s*\{)","`$1`n    ndkVersion = `"$NdkVersion`""
        Set-Content $kts $content -Encoding UTF8
        Write-Host "Patched $kts with ndkVersion $NdkVersion"
    }
} else {
    Write-Warning "No build.gradle found yet. If your project uses .kts, it will be created by flutter create."
}

Write-Host "Running flutter pub get"
flutter pub get

Write-Host "Done. You can now: flutter run"
