import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:replog/core/model.dart';
import 'package:replog/core/storage.dart';
import 'package:replog/main.dart';
import 'package:replog/screens/analysis.dart';
import 'package:replog/screens/settings.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('Three destinations, shared calendar and settings preserve state',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    late AppState app;
    late Store db;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day, 10);
    await tester.runAsync(() async {
      await initializeDateFormatting('de_DE');
      sqfliteFfiInit();
      db = await Store.open(
          factory: databaseFactoryFfi, path: inMemoryDatabasePath);
      app = await AppState.load(db);
      await app.setBodyModel('neutral');
      await app.edit((snapshot) {
        final active = beginWorkout(
          snapshot,
          plan: rows(snapshot['plans']).first,
          time: start,
        );
        active['name'] = 'Synthetische Testeinheit';
        rows(rows(active['exercises']).first['sets']).first['done'] = true;
        rows(snapshot['workouts']).add(
            finishWorkout(active, time: start.add(const Duration(minutes: 30))));
      });
    });
    addTearDown(() async {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await db.close();
    });

    await tester.pumpWidget(RepLog(state: app));
    await tester.pumpAndSettle();
    expect(find.text('Ich'), findsNothing);
    expect(find.text('Training'), findsOneWidget);
    expect(find.text('Analyse'), findsOneWidget);
    final calendarShortcut = find.text('Trainingskalender öffnen');
    await tester.ensureVisible(calendarShortcut);
    await tester.pumpAndSettle();
    await tester.tap(calendarShortcut);
    await tester.pumpAndSettle();
    expect(find.byType(AnalysisScreen), findsOneWidget);
    expect(find.byTooltip('Vorheriger Monat'), findsOneWidget);
    expect(find.text('Synthetische Testeinheit'), findsOneWidget);
    expect(find.text('1 Einheit · 30 min'), findsOneWidget);

    await tester.tap(find.byTooltip('Vorheriger Monat'));
    await tester.pumpAndSettle();
    final previous = DateFormat('MMMM yyyy', 'de_DE')
        .format(DateTime(now.year, now.month - 1));
    expect(find.text(previous), findsOneWidget);
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Personalisierung'), findsOneWidget);
    expect(find.text('Erscheinungsbild'), findsOneWidget);
    await tester.ensureVisible(find.text('Über RepLog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Über RepLog'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('Drittanbieter-Lizenzen'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(previous), findsOneWidget);
    expect(find.byTooltip('Vorheriger Monat'), findsOneWidget);

    await tester.tap(find.text('Übersicht'));
    await tester.pumpAndSettle();
    expect(find.text('Trainingsvolumen'), findsOneWidget);
    await tester.tap(find.text('90 Tage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fortschritt'));
    await tester.pumpAndSettle();
    expect(find.text('Fortschritt pro Übung'), findsOneWidget);
    expect(
      tester.widget<SegmentedButton<String>>(
          find.byType(SegmentedButton<String>)).selected,
      {'90'},
    );
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text(previous), findsOneWidget);
    await tester.tap(find.text('Training'));
    await tester.pumpAndSettle();
    final trainingShortcut = find.text('Trainingskalender');
    await tester.ensureVisible(trainingShortcut);
    await tester.pumpAndSettle();
    await tester.tap(trainingShortcut);
    await tester.pumpAndSettle();
    expect(find.text(previous), findsOneWidget);
    expect(find.byType(AnalysisScreen), findsOneWidget);
    expect(app.snapshot['workouts'], hasLength(1));

    tester.view.physicalSize = const Size(1100, 900);
    await tester.pumpAndSettle();
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.destinations, hasLength(3));
    expect(rail.selectedIndex, 2);
    expect(find.text(previous), findsOneWidget);
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(previous), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
