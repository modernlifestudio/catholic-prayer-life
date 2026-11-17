import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/app_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('startup completes even when every platform channel fails', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const List<String> channels = <String>[
      'plugins.flutter.io/shared_preferences',
      'dexterous.com/flutter/local_notifications',
      'flutter_timezone',
    ];
    for (final String name in channels) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (MethodCall call) async =>
            throw PlatformException(code: 'boom', message: 'simulated'),
      );
    }
    await expectLater(AppBootstrap.prepare(), completes);
    for (final String name in channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });
}
