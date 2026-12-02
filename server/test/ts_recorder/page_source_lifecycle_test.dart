// ----- TESTSIGMA CHANGES START -----
import 'package:arcus_flutter_server/src/driver.dart';
import 'package:arcus_flutter_server/src/ts_recorder/page_source/page_source_handler.dart';
import 'package:arcus_flutter_server/src/ts_recorder/page_source/screen.dart';
import 'package:arcus_flutter_server/src/ts_recorder/page_source/tree_walker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'page_source_test_utils.dart';

PageSource readWithLifecycle(WidgetTester tester, AppLifecycleState? state) =>
    TreeWalker(screen: Screen.fromView(tester.view), lifecycle: state)
        .walk(tester.binding.rootElement!);

void main() {
  // The same binding as the app under test, whose pump waits for a real frame.
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('lifecycle in the page source', () {
    testWidgets('sends the lifecycle name', (tester) async {
      await tester.pumpWidget(page(const Text("Hello")));

      expect(
          readWithLifecycle(tester, AppLifecycleState.paused)
              .toJson(settled: true)["lifecycle"],
          "paused");
      expect(readWithLifecycle(tester, null).toJson(settled: true)["lifecycle"],
          isNull);
    });

    testWidgets('keeps the API 2 hash while the app is resumed',
        (tester) async {
      await tester.pumpWidget(page(const Text("Hello")));

      final nodesOnly = readWithLifecycle(tester, null);
      final resumed = readWithLifecycle(tester, AppLifecycleState.resumed);
      expect(resumed.hash, nodesOnly.hash);
      expect(resumed.toJson(settled: true)["hash"], nodesOnly.hash);
    });

    testWidgets('changes the hash when the app is covered', (tester) async {
      await tester.pumpWidget(page(const Text("Hello")));

      final resumed = readWithLifecycle(tester, AppLifecycleState.resumed);
      final inactive = readWithLifecycle(tester, AppLifecycleState.inactive);
      final paused = readWithLifecycle(tester, AppLifecycleState.paused);
      expect(inactive.hash, isNot(resumed.hash));
      expect(paused.hash, isNot(resumed.hash));
      expect(paused.hash, isNot(inactive.hash));
      expect(paused.toJson(settled: true)["hash"], paused.hash);
    });
  });

  group('readPageSourceBody', () {
    testWidgets('reads a paused app without waiting for a frame',
        (tester) async {
      FlutterDriver.instance.initialize(
        tester: tester,
        binding: binding,
        appInfo: PackageInfo(
            appName: 'test',
            packageName: 'test',
            version: '1',
            buildNumber: '1'),
        serverVersion: 'test',
      );
      await tester.pumpWidget(page(const Text("Hello")));

      // A native screen covers the app: the engine sends paused, and frames stop.
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      addTearDown(() =>
          binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
      expect(binding.framesEnabled, isFalse);

      // On a device a pump now never returns. The test binding still pumps, so count the frames instead.
      int frames = 0;
      bool counting = true;
      binding.addPersistentFrameCallback((_) {
        if (counting) frames++;
      });
      addTearDown(() => counting = false);

      final body = await readPageSourceBody(maxNodes: 600)
          .timeout(const Duration(seconds: 5));

      expect(frames, 0, reason: "the read must not pump a paused app");
      expect(body["lifecycle"], "paused");
      final nodes = (body["nodes"] as List).cast<Map<String, dynamic>>();
      expect(nodes.any((node) => node["text"] == "Hello"), isTrue);
    });

    testWidgets('sends resumed for an app in front', (tester) async {
      FlutterDriver.instance.initialize(
        tester: tester,
        binding: binding,
        appInfo: PackageInfo(
            appName: 'test',
            packageName: 'test',
            version: '1',
            buildNumber: '1'),
        serverVersion: 'test',
      );
      await tester.pumpWidget(page(const Text("Hello")));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

      final body = await readPageSourceBody(maxNodes: 600)
          .timeout(const Duration(seconds: 5));

      expect(body["lifecycle"], "resumed");
    });
  });
}
// ----- TESTSIGMA CHANGES END -----
