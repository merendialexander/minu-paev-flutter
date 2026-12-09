@echo off
chcp 65001 >nul
setlocal
title Minu päev - Flutteri käivitamine
where flutter >nul 2>nul
if errorlevel 1 (
  echo VIGA: Flutter ei ole PATH-is leitav.
  pause
  exit /b 1
)
flutter --version || goto error
flutter create --platforms=android . || goto error
flutter pub get || goto error
flutter devices
echo Kui virtuaaltelefon pole avatud, käivita see Android Studio Device Managerist.
pause
flutter run
if errorlevel 1 goto error
pause
exit /b 0
:error
echo KAIVITAMINE EBAONNESTUS. Tee veateatest ekraanipilt.
pause
exit /b 1
