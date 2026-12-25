import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayline/data.dart';
import 'package:dayline/main.dart';
import 'package:dayline/theme.dart';

void main() {
  testWidgets('today screen shows five tracks and logs an entry', (tester) async {
    final store = Store();
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Shell(store: store, update: null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('FIVE TRACKS'), findsOneWidget);
    expect(find.text('Log'), findsNWidgets(5));

    await tester.tap(find.text('Log').first);
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Pathology revision');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(store.entryOf('fmge', todayKey())?.did, 'Pathology revision');
    expect(store.streak('fmge'), 1);
  });

  testWidgets('trade journal saves a trade', (tester) async {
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
