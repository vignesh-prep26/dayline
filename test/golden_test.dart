import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayline/data.dart';
import 'package:dayline/main.dart';
import 'package:dayline/meta.dart';
import 'package:dayline/pages/calendar_page.dart';
import 'package:dayline/pages/journal_page.dart';
import 'package:dayline/pages/settings_page.dart';
import 'package:dayline/pages/track_page.dart';
import 'package:dayline/theme.dart';
import 'package:dayline/widgets/shared.dart';

Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = Directory('$root/bin/cache/artifacts/material_fonts');
  if (!dir.existsSync()) return;
  final roboto = FontLoader('Roboto');
  for (final f in dir.listSync().whereType<File>()) {
    final name = f.path.split('/').last;
    if (name.startsWith('Roboto-') && name.endsWith('.ttf')) {
      roboto.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
    }
  }
  await roboto.load();

  final iconsFile = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(iconsFile.readAsBytesSync().buffer)));
    await icons.load();
  }
}

void main() {
  setUpAll(() async {
    await _loadRoboto();
  });

  Future<void> pump(WidgetTester tester, Widget page) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      home: AppBackground(child: page),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('home', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, Shell(store: store, update: null));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home.png'));
  });

  testWidgets('calendar', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, Shell(store: store, update: null));
    await tester.tap(find.text('Calendar'));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/calendar.png'));
  });

  testWidgets('day sheet', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, Shell(store: store, update: null));
    await tester.tap(find.text('Calendar'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('${DateTime.now().day}').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/day_sheet.png'));
  });

  testWidgets('goal sheet', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('fmge');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await tester.tap(find.text('Add').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/goal_sheet.png'));
  });

  testWidgets('fmge', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('fmge');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/fmge.png'));
  });

  testWidgets('social', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('social');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/social.png'));
  });

  testWidgets('career journal', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('career');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await tester.tap(find.text('Journal'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/career_journal.png'));
  });

  testWidgets('log sheet', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, Shell(store: store, update: null));
    await tester.tap(find.text('Edit').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Save'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/log_sheet.png'));
  });

  testWidgets('family people', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('family');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await tester.tap(find.text('People'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/family_people.png'));
  });

  testWidgets('health thoughts', (tester) async {
    final store = Store()..seedDemo();
    final info = infoFor('health');
    await pump(tester, TrackPage(store: store, info: info, extras: extrasFor(store, info)));
    await tester.tap(find.text('Thoughts'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/health_thoughts.png'));
  });

  testWidgets('journal tab', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, JournalTab(store: store));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/journal.png'));
  });

  testWidgets('settings', (tester) async {
    final store = Store()..seedDemo();
    await pump(tester, SettingsPage(store: store));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings.png'));
  });
}
