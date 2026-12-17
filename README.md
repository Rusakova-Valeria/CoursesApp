# CoursesApp

Flutter Web: GetX/Obx, stopwatch with start/pause/reset and an HTTP GET request
to https://httpbin.org/get. Displays timer query, response status, duration,
formatted JSON, loading and error states.

Courses screen: the list is loaded with FutureBuilder, a course opens with Navigator.

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release --base-href /CoursesApp/
```

GitHub Actions analyzes, tests, builds and deploys on each push to main.
`apk.yml` builds the Android APK and publishes it under Releases (`apk`).
In Settings > Pages select GitHub Actions as source (requires administrator).

Website: https://rusakova-valeria.github.io/CoursesApp/
