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
  String? add(String name, {DateTime? date}) {
    final String clean = name.trim();
    if (clean.isEmpty) return null;
    final int existing = _indexOf(clean);
    if (existing >= 0) return _items[existing].name;
    _items.add(Intention(name: clean, addedAt: DateTime.now(), date: date));
    notifyListeners();
    return clean;
  }

  void light(String name, {DateTime? at}) {
    final int i = _indexOf(name);
    if (i < 0) return;
    _items[i] = _items[i].lit(at ?? DateTime.now());
    notifyListeners();
  }

  void setDate(String name, DateTime? date) {
    final int i = _indexOf(name);
    if (i < 0) return;
    _items[i] = date == null
        ? _items[i].copyWith(clearDate: true)
        : _items[i].copyWith(date: date);
    notifyListeners();
  }

  void setAnswered(String name, bool answered, {DateTime? at}) {
    final int i = _indexOf(name);
    if (i < 0) return;
    _items[i] = answered
        ? _items[i].copyWith(answeredAt: at ?? DateTime.now())
        : _items[i].copyWith(clearAnswered: true);
    notifyListeners();
  }

  /// Open (not answered) intentions, in the order they were added.
  List<Intention> get open =>
      _items.where((Intention i) => !i.answered).toList(growable: false);

  /// The intention for the "Praying for" line: rotates one per prayer.
  /// Null when there is no open intention (nothing is shown).
  Intention? nextForRibbon({required int index}) {
    final List<Intention> o = open;
    if (o.isEmpty) return null;
    return o[index % o.length];
  }

  /// Replaces the list after an iCloud merge (already stored).
  void replaceAll(List<Intention> items) {
    _items
      ..clear()
      ..addAll(items);
    super.notifyListeners();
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
