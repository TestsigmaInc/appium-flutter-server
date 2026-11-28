# arcus_flutter_server

Testsigma's fork of [appium-flutter-server](https://github.com/AppiumTestDistribution/appium-flutter-server).
It embeds an Appium-compatible HTTP server in a Flutter app through the `integration_test` package. Tests drive
the app with the [Appium Flutter Integration Driver](https://github.com/AppiumTestDistribution/appium-flutter-integration-driver).

On top of upstream, this fork adds the Testsigma recorder endpoints (`/ts/recorder/...`).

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

Build the app against that target the same way as with the upstream package. See the
[driver's usage guide](https://github.com/AppiumTestDistribution/appium-flutter-integration-driver?tab=readme-ov-file#how-to-use-appium-flutter-integration-driver).

## Migrating from appium_flutter_server

1. In `pubspec.yaml`, replace the `appium_flutter_server` dependency with `arcus_flutter_server`.
2. In your test entry file, change the import to `package:arcus_flutter_server/arcus_flutter_server.dart`.

## License

MIT. Based on work copyright (c) 2024 AppiumTestDistribution. See [LICENSE](LICENSE).
