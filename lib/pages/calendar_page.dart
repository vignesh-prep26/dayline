import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../meta.dart';
import '../theme.dart';
import '../widgets/log_sheet.dart';
import '../widgets/shared.dart';

class CalendarPage extends StatefulWidget {
  final Store store;

  const CalendarPage({super.key, required this.store});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  Store get store => widget.store;

  void _shift(int months) {
    HapticFeedback.selectionClick();
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Calendar', style: T.h1)),
                  GlassCard(
                    radius: 14,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      final now = DateTime.now();
                      setState(() => _month = DateTime(now.year, now.month));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text('Today', style: T.small.copyWith(color: C.text)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FadeSlideIn(index: 0, child: _monthCard()),
              const SizedBox(height: 14),
              FadeSlideIn(index: 1, child: _monthStats()),
              const SizedBox(height: 14),
              FadeSlideIn(index: 2, child: _legend()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _monthCard() {
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (first.weekday - DateTime.monday) % 7;
    final cells = <Widget>[];
    for (var i = 0; i < leading; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_month.year, _month.month, day);
      cells.add(_dayCell(date));
    }
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }

    return GlassCard(
      blur: true,
      radius: 26,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                color: C.text,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(monthName(_month.month, _month.year), style: T.h2),
                    const SizedBox(height: 2),
                    Text(
                      _month.year == 2027 ? 'THE 2027 PLAN' : 'KEEP THE STREAK',
                      style: T.label,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right_rounded),
                color: C.text,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Center(child: Text(w, style: T.label.copyWith(fontSize: 9))),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.74,
            children: cells,
          ),
        ],
      ),
    );
  }

  Widget _dayCell(DateTime date) {
    final key = dayKey(date);
    final count = store.loggedCountOn(key);
    final isToday = key == todayKey();
    final tracks = store.tracksLoggedOn(key);
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        showDaySheet(context, store, key);
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: count > 0 ? Colors.white.withValues(alpha: 0.06 + 0.02 * count) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isToday ? C.fmge : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: count > 0 ? FontWeight.w700 : FontWeight.w400,
                color: count > 0 ? C.text : C.muted,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final id in tracks.take(3))
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 0.8),
                      decoration: BoxDecoration(
                        color: infoFor(id).color,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthStats() {
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    var logged = 0;
    var perfect = 0;
    var entries = 0;
    for (var day = 1; day <= daysInMonth; day++) {
      final key = dayKey(DateTime(_month.year, _month.month, day));
      final c = store.loggedCountOn(key);
      entries += c;
      if (c > 0) logged++;
      if (c == trackIds.length) perfect++;
    }
    return GlassCard(
      child: Row(
        children: [
          _stat('$logged', 'days logged'),
          _stat('$perfect', 'full days'),
          _stat('$entries', 'entries'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: T.number),
            const SizedBox(height: 4),
            Text(label, style: T.label),
          ],
        ),
      );

  Widget _legend() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final info in trackInfos)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: info.color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(info.name, style: T.small.copyWith(fontSize: 11)),
            ],
          ),
      ],
    );
  }
}

Future<void> showDaySheet(BuildContext context, Store store, String date) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DaySheet(store: store, date: date),
  );
}

class DaySheet extends StatelessWidget {
  final Store store;
  final String date;

  const DaySheet({super.key, required this.store, required this.date});

  @override
  Widget build(BuildContext context) {
    final trades = store.trades.where((t) => t.date == date).toList();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => GlassSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            sheetHandle(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text(relDay(date), style: T.h2)),
                Text('${store.loggedCountOn(date)} of ${trackIds.length}',
                    style: T.small),
              ],
            ),
            const SizedBox(height: 14),
            for (final info in trackInfos)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  radius: 18,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  onTap: () {
                    Navigator.of(context).pop();
                    openEntrySheet(context, store, info, date: date);
                  },
                  child: Row(
                    children: [
                      Icon(info.icon, size: 17, color: info.color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(info.name, style: T.body.copyWith(fontSize: 13.5)),
                            const SizedBox(height: 2),
                            Text(
                              store.entryOf(info.id, date) == null
                                  ? 'Not logged'
                                  : _summary(store.entryOf(info.id, date)!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.small.copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        store.entryOf(info.id, date) == null ? 'Log' : 'Edit',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: info.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (trades.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('TRADES', style: T.label),
              const SizedBox(height: 8),
              for (final t in trades)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Pill(t.direction.toUpperCase(),
                          color: t.direction == 'Long' ? C.up : C.down),
                      const SizedBox(width: 8),
                      Text(t.instrument, style: T.body.copyWith(fontSize: 13)),
                      const Spacer(),
                      Text(
                        t.resultR == null
                            ? '—'
                            : '${t.resultR! >= 0 ? '+' : ''}${r1(t.resultR!)}R',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: t.resultR == null
                              ? C.muted
                              : (t.resultR! >= 0 ? C.up : C.down),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _summary(Entry e) {
    final bits = <String>[];
    if (e.did.isNotEmpty) bits.add(e.did);
    if (e.minutes != null) bits.add('${e.minutes} min');
    if (e.rating != null) bits.add('${e.rating}/5');
    if (e.formats.isNotEmpty) bits.add(e.formats.join(' + '));
    return bits.isEmpty ? 'Logged' : bits.join(' · ');
  }
}
