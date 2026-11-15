import 'prayer.dart';

class Need {
  const Need({
    required this.name,
    required this.description,
    this.prayers = const <Prayer>[],
  });

  final String name;

  final String description;

  final List<Prayer> prayers;

  int get prayerCount => prayers.length;

  @override
  bool operator ==(Object other) => other is Need && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
