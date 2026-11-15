import 'package:flutter/foundation.dart';

/// Bumps the root widget when appearance or UI language changes.
class AppRefresh {
  const AppRefresh._();

  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static void bump() => tick.value++;
}
