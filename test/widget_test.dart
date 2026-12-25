import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayline/data.dart';
import 'package:dayline/main.dart';
import 'package:dayline/theme.dart';

void main() {
  testWidgets('today screen lists six tracks and logs an entry', (tester) async {
    final store = Store();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Shell(store: store, update: null),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('TRACKS'), findsOneWidget);
    expect(find.text('Log'), findsAtLeastNWidgets(5));

    await tester.tap(find.text('Log').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Save'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Pathology revision');
    await tester.ensureVisible(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(store.entryOf('fmge', todayKey())?.did, 'Pathology revision');
    expect(store.streak('fmge'), 1);
  });

  test('trade journal totals', () {
    final store = Store();
    store.saveTrade(Trade(
      id: store.newId(),
      date: todayKey(),
      instrument: 'NQ',
      direction: 'Long',
      resultR: 2,
      riskR: 1,
    ));
    expect(store.totalR, 2);
    expect(store.winRate, 100);
  });
}
