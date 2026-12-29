import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;

import '../core/app_colors.dart';
import '../widgets/app_tab_bar.dart';
import '../data/email_updates.dart';
import 'saved_find_screen.dart';
import 'candles_tab_screen.dart';
import 'pray_tab_screen.dart';
import 'search_screen.dart';
import 'today_screen.dart';

class ShellScope extends InheritedWidget {
  const ShellScope({
    super.key,
    required this.selectTab,
    required this.openSearch,
    required super.child,
  });

  final void Function(int index) selectTab;

  final void Function(String query) openSearch;

  static ShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static const int todayTab = 0;
  static const int prayTab = 1;
  static const int candlesTab = 2;
  static const int savedTab = 3;

  /// Opens Find inside the Saved/Find tab; not a separate bottom tab.
  static const int findTab = 4;

  static final ValueNotifier<bool> savedFindShowsLibrary = ValueNotifier<bool>(
    false,
  );

  /// Redraws tabs after navigation, so candles and prayers are current.
  static final ValueNotifier<int> tabRefresh = ValueNotifier<int>(0);

  /// Deep links ask for a tab here (e.g. catholicprayerlife://saved).
  static final ValueNotifier<int?> tabRequest = ValueNotifier<int?>(null);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = MainShell.todayTab;
  int get _index => _selectedIndex;
  set _index(int value) {
    _selectedIndex = value;
    final bool visible = value == MainShell.candlesTab;
    if (EmailUpdates.todayTabVisible != visible) {
      EmailUpdates.todayTabVisible = visible;
      EmailUpdates.changed();
    }
  }

  @override
  void initState() {
    super.initState();
    EmailUpdates.todayTabVisible = false;
    MainShell.savedFindShowsLibrary.value = false;
    MainShell.tabRequest.addListener(_onTabRequest);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onTabRequest());
  }

  @override
  void dispose() {
    MainShell.tabRequest.removeListener(_onTabRequest);
    super.dispose();
  }

  int _resolve(int requested) {
    if (requested == MainShell.findTab) {
      MainShell.savedFindShowsLibrary.value = true;
      return MainShell.savedTab;
    }
    if (requested == MainShell.savedTab) {
      MainShell.savedFindShowsLibrary.value = false;
    }
    return requested;
  }

  void _onTabRequest() {
    final int? tab = MainShell.tabRequest.value;
    if (tab == null || !mounted) return;
    MainShell.tabRequest.value = null;
    final int target = _resolve(tab);
    if (target < 0 || target >= _navigators.length) return;
    _navigators[target].currentState?.popUntil((Route<void> r) => r.isFirst);
    setState(() => _index = target);
    MainShell.tabRefresh.value++;
  }

  final List<GlobalKey<NavigatorState>> _navigators =
      List<GlobalKey<NavigatorState>>.generate(
        4,
        (_) => GlobalKey<NavigatorState>(),
      );

  void _selectTab(int requested) => _select(_resolve(requested));

  void _select(int index) {
    if (index == _index) {
      _navigators[index].currentState?.popUntil((Route<void> r) => r.isFirst);
      return;
    }
    setState(() => _index = index);
    MainShell.tabRefresh.value++;
  }

  void _openSearch(String query) {
    setState(() => _index = MainShell.prayTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigators[MainShell.prayTab].currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => SearchScreen(initialQuery: query),
        ),
      );
    });
  }

  void _handleBack(bool didPop) {
    if (didPop) return;

    final NavigatorState? nested = _navigators[_index].currentState;
    if (nested != null && nested.canPop()) {
      nested.pop();
      return;
    }
    if (_index != MainShell.todayTab) {
      setState(() => _index = MainShell.todayTab);
      MainShell.tabRefresh.value++;
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      selectTab: _selectTab,
      openSearch: _openSearch,
      child: PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? _) => _handleBack(didPop),
        child: Scaffold(
          backgroundColor: AppColors.paper,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    children: <Widget>[
                      _tab(MainShell.todayTab, const TodayScreen()),
                      _tab(MainShell.prayTab, const PrayScreen()),
                      _tab(MainShell.candlesTab, const CandlesScreen()),
                      _tab(MainShell.savedTab, const SavedFindScreen()),
                    ],
                  ),
                ),
                AppTabBar(currentIndex: _index, onTap: _select),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, Widget root) {
    return Navigator(
      key: _navigators[index],
      onGenerateRoute: (RouteSettings settings) =>
          MaterialPageRoute<void>(builder: (_) => root, settings: settings),
    );
  }
}
