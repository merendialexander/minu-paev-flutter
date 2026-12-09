# Minu päev – Flutter

Rakendus on kujundatud kasutaja saadetud ekraanipildi järgi. Funktsioonid: ülesannete lisamine, tehtuks märkimine, kustutamine, kolm alumist vaadet ning ülesannete salvestamine seadmes.

## Ava projekt
Paki projekt alla ja ava kaust Visual Studio Code'is.

## Loo Androidi platvormifailid
```bash
flutter create --platforms=android .
```

## Paigalda paketid ja kontrolli keskkonda
```bash
flutter doctor
flutter pub get
```
Kui Androidi litsentside teade ilmub:
```bash
flutter doctor --android-licenses
```

## Käivita emulaator
Android Studios vali Tools > Device Manager > Create Device, loo näiteks Pixel-seade, laadi süsteemipilt alla ja käivita emulaator.

## Käivita rakendus
```bash
flutter devices
flutter run
```

## Loo APK
```bash
flutter build apk --release
```
APK asub asukohas `build/app/outputs/flutter-apk/app-release.apk`.

Vajalikud tööriistad: Flutter SDK, Android Studio koos Android SDK ja Android Emulatoriga ning VS Code'i Flutter/Dart laiendused.
