# arcus_flutter_server

This is Testsigma's Flutter recorder package. It embeds an Appium-compatible HTTP server within a Flutter application, enabling test execution without relying on Flutter semantics.

The following driver is required to enable communication between Appium and the HTTP server embedded within the Flutter application. [Appium Flutter Integration Driver](https://github.com/AppiumTestDistribution/appium-flutter-integration-driver).


## Install

```yaml
dev_dependencies:
  arcus_flutter_server: ^0.0.35
```

## Usage

Create `integration_test/appium_test.dart`:

```dart
import 'package:arcus_flutter_server/arcus_flutter_server.dart';
import 'package:your_app/main.dart';

void main() {
  initializeTest(app: const MyApp());
}
```

For a detailed integration guide, we highly recommend following the
[driver's usage guide](https://github.com/AppiumTestDistribution/appium-flutter-integration-driver?tab=readme-ov-file#how-to-use-appium-flutter-integration-driver).

## Migrating from appium_flutter_server

1. In `pubspec.yaml`, replace the `appium_flutter_server` dependency with `arcus_flutter_server`.
2. In your test entry file, change the import to `package:arcus_flutter_server/arcus_flutter_server.dart`.

## License

MIT. Based on work copyright (c) 2024 AppiumTestDistribution. See [LICENSE](LICENSE).
