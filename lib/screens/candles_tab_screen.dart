part of 'today_screen.dart';

class CandlesScreen extends StatefulWidget {
  const CandlesScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<CandlesScreen> createState() => _CandlesScreenState();
}

class _CandlesScreenState extends State<CandlesScreen>
    with _CandleSections<CandlesScreen> {
  DateTime get _now => widget.now ?? DayClock.instance.now();

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_redraw);
    DayClock.instance.tick.addListener(_redraw);
    MainShell.tabRefresh.addListener(_redraw);
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_redraw);
    DayClock.instance.tick.removeListener(_redraw);
    MainShell.tabRefresh.removeListener(_redraw);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SavedScreen(
      key: const Key('candles-tab-screen'),
      mode: SavedScreenMode.candles,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(S130.t('tabCandles'), style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.gap16),
          CandleSanctuaryHero(now: _now),
          const SizedBox(height: AppSpacing.gap12),
          _intentionsBox(),
          const SizedBox(height: AppSpacing.gap24),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EmailUpdatesPrompt(now: widget.now),
          ValueListenableBuilder<int>(
            valueListenable: EmailUpdates.changes,
            builder: (BuildContext context, int value, Widget? child) {
              if (EmailUpdates.subscribed || EmailUpdates.canShow(_now)) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.gap16),
                child: HubRow(
                  key: const Key('candles-email-updates'),
                  title: EmailStrings.t('title'),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EmailUpdatesScreen(),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
