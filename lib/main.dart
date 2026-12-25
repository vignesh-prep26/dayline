import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'pages/calendar_page.dart';
import 'pages/home_page.dart';
import 'pages/journal_page.dart';
import 'pages/settings_page.dart';
import 'theme.dart';
import 'update.dart';
import 'widgets/shared.dart';

void main() {
  runApp(const DaylineApp());
}

class DaylineApp extends StatefulWidget {
  const DaylineApp({super.key});

  @override
  State<DaylineApp> createState() => _DaylineAppState();
}

class _DaylineAppState extends State<DaylineApp> {
  final Store _store = Store();
  UpdateInfo? _update;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await _store.load();
    final u = await checkForUpdate();
    if (!mounted) return;
    setState(() {
      _update = u;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dayline',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _ready
          ? Shell(store: _store, update: _update)
          : const Scaffold(
              backgroundColor: C.bgTop,
              body: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
    );
  }
}

class Shell extends StatefulWidget {
  final Store store;
  final UpdateInfo? update;

  const Shell({super.key, required this.store, required this.update});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = <Widget>[
      HomePage(store: store, update: widget.update),
      CalendarPage(store: store),
      JournalTab(store: store),
      SettingsPage(store: store),
    ];

    return Scaffold(
      backgroundColor: C.bgTop,
      extendBody: true,
      body: AppBackground(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => IndexedStack(index: _index, children: pages),
        ),
      ),
      bottomNavigationBar: GlassNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class GlassNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const GlassNav({super.key, required this.index, required this.onTap});

  static const List<(IconData, String)> _items = [
    (Icons.today_rounded, 'Today'),
    (Icons.calendar_month_rounded, 'Calendar'),
    (Icons.candlestick_chart_rounded, 'Journal'),
    (Icons.tune_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTap(i);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: i == index
                              ? Colors.white.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _items[i].$1,
                              size: 21,
                              color: i == index ? C.text : C.muted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _items[i].$2,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: i == index ? C.text : C.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
