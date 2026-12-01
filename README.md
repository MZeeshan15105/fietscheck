# FietsCheck for Android

A small Android app that opens the live FietsCheck web app
(https://mzeeshan15105.github.io/fietscheck/). Updates on the website show up
in the app automatically, with no new APK needed.

It adds: back button support, camera and gallery for the photo upload,
external links (maps, WhatsApp, mail) opening in their own apps, and a
"no internet" screen.

Only `lib/`, `assets/` and `pubspec.yaml` live in git. GitHub Actions runs
`flutter create` to add the Android files, then builds the APK.

Newest APK: https://github.com/MZeeshan15105/fietscheck/releases/download/flutter-latest/FietsCheck-flutter.apk

The earlier native Flutter test lives on the `backup/flutter-native` branch.
