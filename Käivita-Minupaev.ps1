$ErrorActionPreference = "Stop"
Write-Host "=== Minu päev - Androidi emulaatoris käivitamine ===" -ForegroundColor Cyan
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "Flutterit ei leitud PATH-ist." -ForegroundColor Red
  exit 1
}
flutter --version
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter create --platforms=android .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$emulatorJson = flutter emulators --machine
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$emulators = @()
try { $emulators = @($emulatorJson | ConvertFrom-Json) } catch {}
if ($emulators.Count -eq 0) {
  Write-Host "Emulaatorit ei leitud. Loo see Android Studio Device Manageris ja käivita flutter run."
  exit 0
}
$androidEmulator = $emulators | Where-Object { $_.platform -eq "android" } | Select-Object -First 1
if ($null -eq $androidEmulator) {
  Write-Host "Androidi emulaatorit ei leitud."
  exit 0
}
flutter emulators --launch $androidEmulator.id
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
flutter run
exit $LASTEXITCODE
