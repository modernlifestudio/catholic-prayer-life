import 'need.dart';

class Section {
  const Section({
    required this.numeral,
    required this.name,
    required this.subtitle,
    this.needs = const <Need>[],
  });

  final String numeral;

  final String name;

  final String subtitle;

  final List<Need> needs;

  int get prayersInNeeds =>
      needs.fold(0, (int sum, Need n) => sum + n.prayerCount);

  int get count => prayersInNeeds;

  @override
  bool operator ==(Object other) =>
      other is Section && other.numeral == numeral;

  @override
  int get hashCode => numeral.hashCode;
}
