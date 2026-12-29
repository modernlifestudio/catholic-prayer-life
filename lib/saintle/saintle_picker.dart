part of 'saintle_screen.dart';

class _SaintPicker extends StatefulWidget {
  const _SaintPicker({required this.daily, required this.game});

  final SaintleDaily daily;
  final SaintleGame game;

  @override
  State<_SaintPicker> createState() => _SaintPickerState();
}

class _SaintPickerState extends State<_SaintPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<SaintleSaint> found = widget.daily
        .search(_query, language: UiCopy.code)
        .where((SaintleSaint s) => !widget.game.alreadyGuessed(s.id))
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                key: const Key('saintle-search'),
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: SaintleText.t('search'),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (String value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? Center(child: Text(SaintleText.t('noResults')))
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (BuildContext context, int i) {
                        final SaintleSaint s = found[i];
                        final String name = _saintleName(s);
                        return ListTile(
                          key: Key('saintle-option-${s.id}'),
                          title: Text(name),
                          subtitle: name == s.name ? null : Text(s.name),
                          onTap: () => Navigator.of(context).pop(s),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
