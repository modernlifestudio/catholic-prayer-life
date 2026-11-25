import 'app_storage.dart';

/// Private, on-device extras for an intention: a category and a reflection.
/// Stored by intention name; nothing leaves the phone.
class IntentionExtras {
  const IntentionExtras._();

  /// Category keys (S12 string keys), in the order offered.
  static const List<String> categories = <String>[
    'catPersonal', 'catFamily', 'catFriends', 'catSick', 'catDeparted',
    'catThanks', 'catOther',
  ];

  static String _catKey(String name) => 'icat:$name';
  static String _reflKey(String name) => 'irefl:$name';

  static String? category(String name) {
    final String? c = AppStorage.getStr(_catKey(name));
    return categories.contains(c) ? c : null;
  }

  static void setCategory(String name, String? category) =>
      AppStorage.setStr(_catKey(name), category);

  static String? reflection(String name) {
    final String? r = AppStorage.getStr(_reflKey(name));
    return (r == null || r.trim().isEmpty) ? null : r;
  }

  static void setReflection(String name, String? text) => AppStorage.setStr(
    _reflKey(name),
    (text == null || text.trim().isEmpty) ? null : text.trim(),
  );

  /// Remove everything stored for [name] (when the intention is deleted).
  static void forget(String name) {
    AppStorage.setStr(_catKey(name), null);
    AppStorage.setStr(_reflKey(name), null);
  }
}
