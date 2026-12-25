import 'package:flutter/material.dart';

import 'data.dart';
import 'pages/journal_page.dart';
import 'pages/settings_page.dart';
import 'pages/today_page.dart';
import 'theme.dart';
import 'update.dart';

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
      TodayPage(store: store, update: widget.update),
      JournalTab(store: store),
      SettingsPage(store: store),
    ];

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            selectedIcon: Icon(Icons.candlestick_chart_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
