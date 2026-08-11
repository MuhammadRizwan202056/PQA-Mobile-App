# Run on Chrome

Open terminal in the project folder and run:

```bash
flutter config --enable-web
flutter pub get
flutter run -d chrome
```

If Flutter still says the project does not support web, run this once:

```bash
flutter create .
flutter pub get
flutter run -d chrome
```
