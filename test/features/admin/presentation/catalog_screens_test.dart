import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_choices.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../admin_samples.dart';
import 'admin_app.dart';

void main() {
  late Fakes fakes;
  setUp(() {
    fakes = Fakes();
    fakes.catalog.categories.emit([
      readingCategory,
      readingCategory.copyWith(
        slug: 'old',
        name: const LocalizedText(tr: 'Eski', en: 'Old'),
        order: 7,
        isActive: false,
      ),
    ]);
    fakes.catalog.badges.emit([streakBadge]);
  });

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.ensureVisible(tester.byKey(key));
    await tester.enterText(tester.byKey(key), text);
  }

  bool isChosen(WidgetTester tester, String key) => tester
      .getSemantics(tester.byKey(key))
      .getSemanticsData()
      .flagsCollection
      .isSelected
      .toBoolOrNull()!;

  group('lists', () {
    testWidgets('loading, error and retry, empty with a way on', (
      tester,
    ) async {
      fakes.catalog.badges.clear();
      final l10n = await tester.openAdmin('/admin/badges', fakes);
      expect(find.byType(Skeleton), findsWidgets);
      fakes.catalog.badges.fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.catalog.badges.emit([]);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.adminCatalogEmpty), findsOne);
      await tester.tap(find.widgetWithText(FilledButton, l10n.adminAddBadge));
      await tester.settle();
      expect(tester.byKey('badge-form'), findsOne);
    });

    testWidgets('what is off is there, and says so (BR-22)', (tester) async {
      final l10n = await tester.openAdmin('/admin', fakes);
      await tester.tapKey('admin-categories');
      Finder off(String slug) => find.descendant(
        of: tester.byKey('category-$slug'),
        matching: find.textContaining(l10n.adminOff),
      );
      expect(find.text('Okuma'), findsOne);
      expect(off('reading'), findsNothing);
      expect(off('old'), findsOne);
      await tester.tapKey('category-old');
      expect(tester.byKey('category-form'), findsOne);
      expect(find.text('Eski'), findsOne);
    });
  });

  group('a category', () {
    testWidgets('is added at the end', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin('/admin/categories', fakes);
      await tester.tapKey('add');
      await tester.tapKey('save');
      expect(find.text(l10n.adminSlugInvalid), findsOne);
      expect(find.text(l10n.validationRequired), findsNWidgets(2));
      expect(find.text(l10n.adminChooseOne), findsNWidgets(2));
      expect(fakes.catalog.savedCategories, isEmpty);

      await type(tester, 'slug', 'yoga');
      await type(tester, 'name-tr', ' Yoga ');
      await type(tester, 'name-en', 'Yoga');
      expect(find.byTooltip(l10n.adminIconName('self_improvement')), findsOne);
      expect(find.byTooltip(l10n.adminColorName('indigo')), findsOne);
      await tester.tapKey('icon-self_improvement');
      await tester.tapKey('color-#5C6BC0');
      await tester.tapKey('save');
      expect(fakes.catalog.savedCategories, [
        (
          const CategoryDraft(
            slug: 'yoga',
            name: LocalizedText(tr: 'Yoga', en: 'Yoga'),
            icon: 'self_improvement',
            color: '#5C6BC0',
            order: 8,
          ),
          true,
        ),
      ]);
      expect(find.text(l10n.adminSaved), findsOne);
      expect(tester.byKey('categories'), findsOne);
    });

    testWidgets('a taken slug is said at the field, the rest stays', (
      tester,
    ) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin('/admin/categories/new', fakes);
      await type(tester, 'slug', 'reading');
      await type(tester, 'name-tr', 'Kitap');
      await type(tester, 'name-en', 'Books');
      await tester.tapKey('icon-menu_book');
      await tester.tapKey('color-#3F6FB5');
      fakes.catalog.failures.add(const Failure.conflict());
      await tester.tapKey('save');
      expect(find.text(l10n.adminSlugTaken), findsOne);
      expect(find.text(l10n.errorConflict), findsNothing);
      expect(find.text('Kitap'), findsOne);
      await type(tester, 'slug', 'books');
      await tester.tapKey('save');
      expect(fakes.catalog.savedCategories.last.$1.slug, 'books');
      expect(tester.byKey('categories'), findsOne);
    });

    testWidgets('is edited, its slug and what this version does not know '
        'stay (BR-23)', (tester) async {
      tester.useTallScreen();
      final strange = readingCategory.copyWith(
        icon: 'rocket_launch',
        color: '#123456',
      );
      fakes.catalog.categories.emit([strange]);
      await tester.openAdmin('/admin/categories/reading', fakes);
      expect(
        tester.widget<TextFormField>(tester.byKey('slug')).enabled,
        isFalse,
      );
      expect(isChosen(tester, 'icon-rocket_launch'), isTrue);
      expect(isChosen(tester, 'color-#123456'), isTrue);
      await type(tester, 'order', '0');
      await tester.tapKey('is-active');
      await tester.tapKey('save');
      expect(fakes.catalog.savedCategories, [
        (strange.copyWith(order: 0, isActive: false), false),
      ]);
    });

    testWidgets('a failure keeps what was typed, and it is sent once', (
      tester,
    ) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin('/admin/categories/reading', fakes);
      await type(tester, 'name-tr', 'Kitap');
      fakes.catalog
        ..pending = Completer()
        ..failures.add(const Failure.network());
      await tester.tapKey('save');
      await tester.tapKey('save');
      expect(fakes.catalog.savedCategories, hasLength(1));
      // Somebody else changes it: what is typed here is not thrown away.
      fakes.catalog.categories.emit([readingCategory.copyWith(order: 5)]);
      fakes.catalog.pending!.complete();
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text('Kitap'), findsOne);
    });

    testWidgets('no such category', (tester) async {
      final l10n = await tester.openAdmin('/admin/categories/nope', fakes);
      expect(find.text(l10n.adminRecordGone), findsOne);
    });
  });

  group('a badge', () {
    testWidgets('is added with a condition', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin('/admin/badges', fakes);
      await tester.tapKey('add');
      await type(tester, 'slug', 'ten-wins');
      await type(tester, 'name-tr', 'On Zafer');
      await type(tester, 'name-en', 'Ten Wins');
      await type(tester, 'description-tr', '10 düello kazan.');
      await type(tester, 'description-en', 'Win 10 challenges.');
      await tester.tapKey('icon-star');
      await tester.tapKey('tier-gold');
      await tester.tapKey('criteria-wins');
      await type(tester, 'threshold', '0');
      await tester.tapKey('save');
      expect(find.text(l10n.adminThresholdInvalid(100000)), findsOne);
      await type(tester, 'threshold', '100001');
      await tester.tapKey('save');
      expect(find.text(l10n.adminThresholdInvalid(100000)), findsOne);
      await type(tester, 'threshold', '10');
      await tester.tapKey('save');
      expect(fakes.catalog.savedBadges, [
        (
          const BadgeDraft(
            slug: 'ten-wins',
            name: LocalizedText(tr: 'On Zafer', en: 'Ten Wins'),
            description: LocalizedText(
              tr: '10 düello kazan.',
              en: 'Win 10 challenges.',
            ),
            icon: 'star',
            tier: BadgeTier.gold,
            criteria: BadgeCriteriaType.wins,
            threshold: 10,
          ),
          true,
        ),
      ]);
      expect(tester.byKey('badges'), findsOne);
    });

    testWidgets('its condition can be read but not changed (BR-23)', (
      tester,
    ) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin('/admin/badges/streak-7', fakes);
      expect(
        find.text(l10n.adminCriteriaValue(l10n.adminCriteriaStreak, 7)),
        findsOne,
      );
      expect(tester.byKey('threshold'), findsNothing);
      expect(tester.byKey('criteria-wins'), findsNothing);
      await tester.tapKey('is-active');
      await tester.tapKey('save');
      expect(fakes.catalog.savedBadges, [
        (streakBadge.copyWith(isActive: false), false),
      ]);
    });

    testWidgets('a condition of a newer version', (tester) async {
      tester.useTallScreen();
      fakes.catalog.badges.emit([streakBadge.copyWith(criteria: null)]);
      final l10n = await tester.openAdmin('/admin/badges/streak-7', fakes);
      expect(find.text(l10n.adminCriteriaUnknown), findsOne);
      await tester.tapKey('save');
      expect(fakes.catalog.savedBadges, hasLength(1));
    });
  });

  for (final path in ['categories', 'badges', 'categories/new', 'badges/new']) {
    testWidgets('/admin/$path fits a small phone with large text', (
      tester,
    ) async {
      tester.useLargeText();
      await tester.openAdmin('/admin/$path', fakes);
      if (path.endsWith('new')) await tester.tapKey('save');
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    test('every icon and color has a name of its own in $locale', () {
      final l10n = lookupAppLocalizations(locale);
      for (final names in [
        categoryIcons.keys.map(l10n.adminIconName),
        badgeIcons.keys.map(l10n.adminIconName),
        categoryColors.values.map(l10n.adminColorName),
      ]) {
        expect(names.toSet(), hasLength(names.length));
        expect(names, isNot(contains(l10n.adminIconName(''))));
        expect(names, isNot(contains(l10n.adminColorName(''))));
      }
    });
  }

  test('everything the seed data uses can be chosen (BR-24)', () {
    List<Map<String, dynamic>> seed(String name) => (jsonDecode(
      File('functions/scripts/$name.json').readAsStringSync(),
    ) as List).cast();
    for (final c in seed('categories')) {
      expect(categoryIcons, contains(c['icon']));
      expect(categoryColors, contains(c['color']));
    }
    for (final b in seed('badges')) {
      expect(badgeIcons, contains(b['icon']));
    }
  });
}
