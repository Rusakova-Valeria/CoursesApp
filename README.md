# CoursesApp

Flutter Web: GetX/Obx, stopwatch with start/pause/reset and an HTTP GET request
to https://httpbin.org/get. Displays timer query, response status, duration,
formatted JSON, loading and error states.

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release --base-href /CoursesApp/
```

GitHub Actions analyzes, tests, builds and deploys on each push to main.
In Settings > Pages select GitHub Actions as source (requires administrator).

Website: https://rusakova-valeria.github.io/CoursesApp/
