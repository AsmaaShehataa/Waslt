import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waslt/app.dart';
import 'package:waslt/data/providers.dart';
import 'package:waslt/data/waslt_database.dart';

void main() {
  testWidgets('resident saves an in-compound request and sees the details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = WasltDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(db.close);
    });
    await tester.runAsync(() => db.customSelect('SELECT 1').get());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const WasltApp(),
      ),
    );
    await tester.pumpAndSettle();
    final homeContext = tester.element(find.text('وصلت'));
    expect(Localizations.localeOf(homeContext), const Locale('ar', 'EG'));
    expect(Directionality.of(homeContext), TextDirection.rtl);
    expect(
      MaterialLocalizations.of(homeContext).backButtonTooltip,
      isNot('Back'),
    );
    await tester.tap(find.text('تصليح العربية'));
    await tester.pumpAndSettle();
    expect(find.textContaining('المرحلة الأولى'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('gate-input')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('gate-input')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بوابة ٢').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('building-input')), '٢٣٧');
    await tester.scrollUntilVisible(
      find.byKey(const Key('location-input')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byKey(const Key('location-input')),
      'ورا العمارة، عربية بيضا',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('problem-input')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byKey(const Key('problem-input')),
      'البطارية نامت والعربية مش بتدور',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('inside-checkbox')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('inside-checkbox')));
    await tester.scrollUntilVisible(
      find.byKey(const Key('submit-request')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('submit-request')));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('المرحلة الثانية · عمارة ٢٣٧'), findsOneWidget);
    expect(find.text('بوابة ٢'), findsOneWidget);
    expect(find.text('محفوظ عندك · لسه موصلش لفني'), findsOneWidget);
    expect(find.text('الطلب اتحفظ'), findsOneWidget);
    expect(find.text('البطارية نامت والعربية مش بتدور'), findsOneWidget);
    final saved = (await tester.runAsync(() => db.watchRequests().first))!
        .single;
    expect(saved.building, '237');
    expect(saved.gate, 'Gate 2');

    await tester.scrollUntilVisible(
      find.text('الغي الطلب'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('الغي الطلب'));
    await tester.pumpAndSettle();
    expect(find.text('عايز تلغي الطلب؟'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('عايز تلغي الطلب؟'))),
      TextDirection.rtl,
    );
    await tester.tap(find.text('أيوه، الغي الطلب'));
    await tester.pumpAndSettle();
    expect(find.text('اتلغى'), findsOneWidget);
    expect(find.text('الطلب اتلغى'), findsOneWidget);
  });

  testWidgets('form rejects missing information', (tester) async {
    final db = WasltDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(db.close);
    });
    await tester.runAsync(() => db.customSelect('SELECT 1').get());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const WasltApp(),
      ),
    );
    await tester.pumpAndSettle();
    ProviderScope.containerOf(tester.element(find.byType(WasltApp)))
        .read(routerProvider)
        .go('/');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('سبّاك'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('سبّاك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سبّاك'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('submit-request')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('submit-request')));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.watchRequests().first), isEmpty);
    expect(find.text('احكي لنا المشكلة في ١٠ حروف على الأقل.'), findsOneWidget);
  });
}
