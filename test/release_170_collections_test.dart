import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/strings_170.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/prayer_collections.dart';
import 'package:catholic_prayer/models/saved_prayer.dart';
import 'package:catholic_prayer/screens/prayer_collections_screen.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/data/library_migration.dart';

import 'helpers/h170.dart';

void main() {
  setup170();

  SavedPrayersController favourites() {
    final SavedPrayersController s = SavedPrayersController(
      onChanged: AppStorage.saveSaved,
    );
    s.toggle(book170('cpl-0007'));
    s.toggle(book170('cpl-0004'));
    s.toggle(book170('cpl-0011'));
    return s;
  }

  test('collections persist, validate names and keep saved prayers', () {
    final SavedPrayersController s = favourites();
    final PrayerCollection a = PrayerCollections.create(
      '  Morning   prayers ',
    )!;
    expect(a.name, 'Morning prayers');
    expect(PrayerCollections.create('morning prayers'), isNull);
    expect(PrayerCollections.create('   '), isNull);
    expect(PrayerCollections.create('x' * 61), isNull);
    final PrayerCollection b = PrayerCollections.create('Family')!;
    PrayerCollections.setPrayers(a.id, <SavedPrayer>[
      s.saved[0],
      s.saved[1],
      s.saved[0],
    ]);
    expect(PrayerCollections.byId(a.id)!.prayers.length, 2);
    PrayerCollections.toggle(b.id, s.saved[0]);
    PrayerCollections.move(a.id, s.saved[1], -1, s.saved);
    expect(
      PrayerCollections.byId(a.id)!.prayers.first.identity,
      s.saved[1].identity,
    );
    expect(PrayerCollections.rename(a.id, 'Family'), isFalse);
    expect(PrayerCollections.rename(a.id, 'Dawn'), isTrue);

    final SavedPrayer removed = s.saved[0];
    s.removeSaved(removed);
    expect(PrayerCollections.byId(b.id)!.prayers, isEmpty);
    expect(PrayerCollections.byId(a.id)!.prayers.length, 1);
    PrayerCollections.delete(a.id);
    expect(s.saved.length, 2);
    expect(AppStorage.loadSaved().length, 2);

    AppStorage.setStr(PrayerCollections.storageKey, 'not json');
    expect(PrayerCollections.load(), isEmpty);
  });

  test('deep links open new and existing pages', () {
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://collections')),
      const DeepLink(LinkKind.page, 'collections'),
    );
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://rosary')),
      const DeepLink(LinkKind.rosary),
    );
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://saved')),
      const DeepLink(LinkKind.saved),
    );
  });

  testWidgets('create, choose, pray, rename and delete from Saved', (
    WidgetTester tester,
  ) async {
    final SavedPrayersController s = favourites();
    await show170(
      tester,
      const SavedScreen(mode: SavedScreenMode.savedOnly),
      saved: s,
    );
    await tap170(tester, 'collections-card');
    await tap170(tester, 'collection-new');
    await tap170(tester, 'collection-save');
    expect(find.text(S170.t('nameEmpty')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('collection-name')),
      'Evenings',
    );
    await tap170(tester, 'collection-save');
    final PrayerCollection c = PrayerCollections.load().single;
    await tap170(tester, 'collection-choose');
    await tap170(tester, 'choose-${s.saved[0].identity}');
    await tap170(tester, 'choose-${s.saved[1].identity}');
    await tap170(tester, 'choose-done');
    expect(PrayerCollections.byId(c.id)!.prayers.length, 2);
    await tap170(tester, 'collection-pray');
    expect(find.byType(PrayerDetailScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    await tap170(tester, 'collection-menu');
    await tap170(tester, 'collection-rename');
    await tester.enterText(find.byKey(const Key('collection-name')), 'Night');
    await tap170(tester, 'collection-save');
    expect(find.text('Night'), findsOneWidget);

    await tap170(tester, 'collection-menu');
    await tap170(tester, 'collection-delete');
    await tap170(tester, 'collection-delete-confirm');
    expect(PrayerCollections.load(), isEmpty);
    expect(s.saved.length, 3);
  });

  testWidgets('adding an unsaved prayer from its page saves it', (
    WidgetTester tester,
  ) async {
    final SavedPrayersController s = SavedPrayersController();
    final prayer = book170('cpl-0007');
    await show170(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          key: const Key('add'),
          onPressed: () => showAddToCollection(context, prayer),
          child: const Text('add'),
        ),
      ),
      saved: s,
    );
    await tap170(tester, 'add');
    await tap170(tester, 'pick-collection-new');
    await tester.enterText(find.byKey(const Key('collection-name')), 'Daily');
    await tap170(tester, 'collection-save');
    expect(s.isSavedPrayer(prayer), isTrue);
    expect(
      LibraryMigration.resolve(
        PrayerCollections.load().single.prayers.single,
      ).prayer?.bookId,
      'cpl-0007',
    );
    await tap170(tester, 'pick-collection-done');
  });

  testWidgets('collections are locked without Complete and data is kept', (
    WidgetTester tester,
  ) async {
    PrayerCollections.create('Private');
    Entitlement.instance.debugSet(complete: false);
    await show170(tester, const PrayerCollectionsScreen());
    expect(find.byKey(const Key('gate170-unlock')), findsOneWidget);
    expect(find.text('Private'), findsNothing);
    Entitlement.instance.debugSet(complete: true);
    await tester.pumpAndSettle();
    expect(find.text('Private'), findsOneWidget);
  });

  for (final String lang in UiCopy.supported) {
    testWidgets('collections fit a small screen with large text: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      final SavedPrayersController s = favourites();
      final PrayerCollection c = PrayerCollections.create(
        'A rather long collection name for every evening of the week',
      )!;
      PrayerCollections.setPrayers(c.id, s.saved);
      await show170(
        tester,
        PrayerCollectionScreen(id: c.id),
        saved: s,
        width: 320,
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
