import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../widgets/app_segmented_control.dart';
import 'find_screen.dart';
import 'main_shell.dart';
import 'saved_screen.dart';

/// 1.3.0: saved prayers and the prayer library in one tab.
class SavedFindScreen extends StatelessWidget {
  const SavedFindScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('saved-find-tab-screen'),
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: MainShell.savedFindShowsLibrary,
          builder: (BuildContext context, bool library, Widget? child) {
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    AppSpacing.scrollTopPadding,
                    AppSpacing.pagePadding,
                    AppSpacing.gap8,
                  ),
                  child: AppSegmentedControl(
                    key: const Key('saved-find-switch'),
                    labels: <String>[AppStrings.tabSaved, AppStrings.tabFind],
                    selectedIndex: library ? 1 : 0,
                    onChanged: (int i) =>
                        MainShell.savedFindShowsLibrary.value = i == 1,
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: library ? 1 : 0,
                    children: const <Widget>[
                      SavedScreen(mode: SavedScreenMode.savedOnly),
                      FindScreen(showTitle: false),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
