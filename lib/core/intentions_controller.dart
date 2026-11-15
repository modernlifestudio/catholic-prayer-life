import 'package:flutter/material.dart';

import '../models/intention.dart';

class IntentionsController extends ChangeNotifier {
  IntentionsController({
    List<Intention> initial = const <Intention>[],
    this.onChanged,
  }) : _items = List<Intention>.of(initial);

  final List<Intention> _items;

  /// Called after every change, so the list can be kept on the device.
  final void Function(List<Intention> items)? onChanged;

  List<Intention> get items => List<Intention>.unmodifiable(_items);

  @override
  void notifyListeners() {
    onChanged?.call(items);
    super.notifyListeners();
  }

  int _indexOf(String name) => _items.indexWhere(
    (Intention i) => i.name.toLowerCase() == name.trim().toLowerCase(),
  );

  /// Adds a new name. Returns the stored name, or null if it was blank.
  /// A name that is already on the list is reused, not duplicated.
  String? add(String name) {
    final String clean = name.trim();
    if (clean.isEmpty) return null;
    final int existing = _indexOf(clean);
    if (existing >= 0) return _items[existing].name;
    _items.add(Intention(name: clean));
    notifyListeners();
    return clean;
  }

  void light(String name, {DateTime? at}) {
    final int i = _indexOf(name);
    if (i < 0) return;
    _items[i] = _items[i].lit(at ?? DateTime.now());
    notifyListeners();
  }

  void remove(String name) {
    final int before = _items.length;
    _items.removeWhere((Intention i) => i.name == name);
    if (_items.length != before) notifyListeners();
  }
}

class IntentionsScope extends InheritedNotifier<IntentionsController> {
  const IntentionsScope({
    super.key,
    required IntentionsController controller,
    required super.child,
  }) : super(notifier: controller);

  static IntentionsController of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<IntentionsScope>()
          ?.notifier ??
      _fallback;

  static IntentionsController _fallback = IntentionsController();

  @visibleForTesting
  static void debugReset() => _fallback = IntentionsController();
}
