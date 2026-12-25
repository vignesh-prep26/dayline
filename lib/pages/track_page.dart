import 'package:flutter/material.dart';

import '../data.dart';
import '../meta.dart';
import '../theme.dart';
import '../widgets/log_sheet.dart';
import '../widgets/shared.dart';
import 'family_page.dart';
import 'health_page.dart';
import 'journal_page.dart';

List<ExtraTab> extrasFor(Store store, TrackInfo info) {
  switch (info.id) {
    case 'career':
      return [ExtraTab('Journal', () => JournalView(store: store))];
    case 'family':
      return [ExtraTab('People', () => PeopleView(store: store))];
    case 'health':
      return [ExtraTab('Thoughts', () => ThoughtsView(store: store))];
    default:
      return const [];
  }
}

void openTrack(BuildContext context, Store store, TrackInfo info) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => TrackPage(store: store, info: info, extras: extrasFor(store, info)),
    ),
  );
}

class ExtraTab {
  final String label;
  final Widget Function() build;

  const ExtraTab(this.label, this.build);
}

class TrackPage extends StatefulWidget {
  final Store store;
  final TrackInfo info;
  final List<ExtraTab> extras;

  const TrackPage({
    super.key,
    required this.store,
    required this.info,
    this.extras = const [],
  });

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  int _tab = 0;

  Store get store => widget.store;
  TrackData get data => store.tracks[widget.info.id]!;

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final labels = ['Days', ...widget.extras.map((e) => e.label)];
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(info.name)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            _head(info),
            const SizedBox(height: 14),
            _textCard('2027 GOAL', '2027 goal', data.goal, info.goalHint,
                (v) => store.setGoal(info.id, v)),
            const SizedBox(height: 10),
            _textCard('A GOOD WEEK', 'A good week', data.week, info.weekHint,
                (v) => store.setWeek(info.id, v)),
            if (info.formats.isNotEmpty) ...[
              const SizedBox(height: 10),
              _targets(info),
            ],
            const SizedBox(height: 14),
            Segmented(labels: labels, value: _tab, onChanged: (i) => setState(() => _tab = i)),
            const SizedBox(height: 14),
            if (_tab == 0) ..._days(info) else widget.extras[_tab - 1].build(),
          ],
        ),
      ),
    );
  }

  Widget _head(TrackInfo info) {
    final streak = store.streak(info.id);
    final logged = store.loggedToday(info.id);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('$streak', style: T.big.copyWith(color: info.color)),
                        const SizedBox(width: 6),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 3),
                          child: Text('day streak', style: T.small),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${store.weekCount(info.id)} of 7 days logged this week',
                        style: T.small),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => openEntrySheet(context, store, info),
                icon: Icon(logged ? Icons.edit_rounded : Icons.add_rounded, size: 17),
                label: Text(logged ? 'Edit today' : 'Log today'),
                style: FilledButton.styleFrom(
                  backgroundColor: info.color,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          WeekStrip(store: store, trackId: info.id, color: info.color),
        ],
      ),
    );
  }

  Widget _targets(TrackInfo info) {
    final counts = store.formatCounts(info.id, 7);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('THIS WEEK', style: T.label),
          const SizedBox(height: 10),
          for (final f in info.formats) ...[
            Row(
              children: [
                Expanded(child: Text(f, style: T.body.copyWith(fontSize: 13.5))),
                Text(
                  '${counts[f] ?? 0}/${info.targets[f] ?? 0}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: (counts[f] ?? 0) >= (info.targets[f] ?? 0) ? C.up : C.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ((counts[f] ?? 0) / (info.targets[f] ?? 1)).clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: C.surface2,
                valueColor: AlwaysStoppedAnimation<Color>(info.color),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _textCard(
      String label, String title, String value, String hint, ValueChanged<String> onSave) {
    return AppCard(
      onTap: () => editTextDialog(
        context,
        title: title,
        hint: hint,
        initial: value,
        onSave: onSave,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: T.label),
              const Spacer(),
              const Icon(Icons.edit_rounded, size: 14, color: C.muted),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value.isEmpty ? hint : value,
            style: value.isEmpty ? T.small.copyWith(fontStyle: FontStyle.italic) : T.body,
          ),
        ],
      ),
    );
  }

  List<Widget> _days(TrackInfo info) {
    final dates = store.sortedDates(info.id);
    if (dates.isEmpty) {
      return [
        EmptyNote('Nothing logged yet. Tap Log today to start.',
            icon: Icons.edit_calendar_rounded),
      ];
    }
    return [
      for (final d in dates)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            onTap: () => openEntrySheet(context, store, info, date: d),
            child: _entryBody(d, info),
          ),
        ),
    ];
  }

  Widget _entryBody(String date, TrackInfo info) {
    final e = data.entries[date]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(relDay(date), style: T.label.copyWith(color: info.color)),
            const Spacer(),
            if (e.minutes != null) ...[
              Pill('${e.minutes} min', color: C.muted),
              const SizedBox(width: 6),
            ],
            if (e.rating != null) Pill('${e.rating}/5', color: info.color),
          ],
        ),
        if (e.did.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(e.did, style: T.body),
        ],
        if (e.formats.isNotEmpty || e.platform.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final f in e.formats) Pill(f, color: info.color),
              if (e.platform.isNotEmpty) Pill(e.platform, color: C.muted),
            ],
          ),
        ],
        if (e.note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(e.note, style: T.small),
        ],
      ],
    );
  }
}
