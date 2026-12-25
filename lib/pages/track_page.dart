import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
      builder: (_) => AppBackground(
        child: TrackPage(store: store, info: info, extras: extrasFor(store, info)),
      ),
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
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(info.name),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            FadeSlideIn(index: 0, child: _head(info)),
            const SizedBox(height: 14),
            FadeSlideIn(index: 1, child: _goalsCard(info)),
            if (info.formats.isNotEmpty) ...[
              const SizedBox(height: 12),
              FadeSlideIn(index: 2, child: _targets(info)),
            ],
            const SizedBox(height: 12),
            FadeSlideIn(
              index: 3,
              child: _textCard('A GOOD WEEK', 'A good week', data.week, info.weekHint,
                  (v) => store.setWeek(info.id, v)),
            ),
            if (labels.length > 1) ...[
              const SizedBox(height: 14),
              Segmented(labels: labels, value: _tab, onChanged: (i) => setState(() => _tab = i)),
            ],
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
    final week = store.weekCount(info.id);
    return GlassCard(
      blur: true,
      radius: 26,
      child: Row(
        children: [
          ProgressRing(
            value: week / 7,
            size: 82,
            stroke: 7,
            color: info.color,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountUp(streak, style: T.number.copyWith(color: info.color)),
                Text('day', style: T.small.copyWith(fontSize: 9.5)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$week of 7 days this week', style: T.body),
                const SizedBox(height: 6),
                Text(
                  streak == 0 ? 'No streak yet' : '$streak day streak',
                  style: T.small,
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    openEntrySheet(context, store, info);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: info.color.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: info.color.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(logged ? Icons.edit_rounded : Icons.add_rounded,
                            size: 15, color: info.color),
                        const SizedBox(width: 6),
                        Text(logged ? 'Edit today' : 'Log today',
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: info.color)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalsCard(TrackInfo info) {
    final goals = data.goals;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('2027 GOALS', style: T.label),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  openGoalSheet(context, store, info);
                },
                child: Row(
                  children: [
                    Icon(Icons.add_rounded, size: 15, color: info.color),
                    const SizedBox(width: 4),
                    Text('Add',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: info.color)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (goals.isEmpty)
            Text(
              'No goals yet. Add one with a target date.',
              style: T.small.copyWith(fontStyle: FontStyle.italic),
            )
          else
            for (final g in goals)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => openGoalSheet(context, store, info, goal: g),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.updateGoal(info.id,
                              Goal(id: g.id, text: g.text, targetDate: g.targetDate, done: !g.done));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 19,
                          height: 19,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: g.done ? info.color : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: g.done
                                    ? info.color
                                    : Colors.white.withValues(alpha: 0.28)),
                          ),
                          child: g.done
                              ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.text,
                              style: T.body.copyWith(
                                decoration: g.done ? TextDecoration.lineThrough : null,
                                color: g.done ? C.muted : C.text,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(Icons.flag_rounded, size: 11, color: C.muted),
                                const SizedBox(width: 4),
                                Text(
                                  goalDateLabel(g.targetDate),
                                  style: T.small.copyWith(fontSize: 11),
                                ),
                                if (g.targetDate.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    _daysLeft(g.targetDate),
                                    style: T.small.copyWith(fontSize: 11, color: info.color),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _targets(TrackInfo info) {
    final counts = store.formatCounts(info.id, 7);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('THIS WEEK', style: T.label),
          const SizedBox(height: 12),
          for (final f in info.formats) ...[
            Row(
              children: [
                Expanded(child: Text(f, style: T.body.copyWith(fontSize: 13))),
                Text(
                  '${counts[f] ?? 0}/${info.targets[f] ?? 0}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: (counts[f] ?? 0) >= (info.targets[f] ?? 0) ? C.up : C.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: 0,
                    end: ((counts[f] ?? 0) / (info.targets[f] ?? 1)).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(info.color),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  String _daysLeft(String date) {
    final d = parseDay(date);
    final now = DateTime.now();
    final diff = DateTime(d.year, d.month, d.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (diff == 0) return 'today';
    if (diff > 0) return '$diff days left';
    return '${-diff} days ago';
  }

  Widget _textCard(
      String label, String title, String value, String hint, ValueChanged<String> onSave) {
    return GlassCard(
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
      for (var i = 0; i < dates.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FadeSlideIn(
            index: 3 + (i > 6 ? 6 : i),
            child: AppCard(
              onTap: () {
                HapticFeedback.selectionClick();
                openEntrySheet(context, store, info, date: dates[i]);
              },
              child: _entryBody(dates[i], info),
            ),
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

Future<void> openGoalSheet(BuildContext context, Store store, TrackInfo info, {Goal? goal}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GoalSheet(store: store, info: info, goal: goal),
  );
}

class GoalSheet extends StatefulWidget {
  final Store store;
  final TrackInfo info;
  final Goal? goal;

  const GoalSheet({super.key, required this.store, required this.info, this.goal});

  @override
  State<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<GoalSheet> {
  late final TextEditingController _text;
  late String _date;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.goal?.text ?? '');
    _date = widget.goal?.targetDate ?? '';
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isEmpty ? DateTime(2027, 1, 1) : parseDay(_date),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(2032, 12, 31),
      helpText: 'Target date',
    );
    if (picked != null) setState(() => _date = dayKey(picked));
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    HapticFeedback.lightImpact();
    if (widget.goal == null) {
      widget.store.addGoal(widget.info.id, text, _date);
    } else {
      widget.store.updateGoal(
        widget.info.id,
        Goal(
          id: widget.goal!.id,
          text: text,
          targetDate: _date,
          done: widget.goal!.done,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    widget.store.removeGoal(widget.info.id, widget.goal!.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GlassSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sheetHandle(),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(widget.info.icon, size: 18, color: widget.info.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.goal == null ? 'New goal' : 'Edit goal',
                  style: T.h2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            autofocus: widget.goal == null,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            style: T.body,
            decoration: InputDecoration(hintText: widget.info.goalHint),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.flag_rounded, size: 16, color: C.muted),
                  const SizedBox(width: 10),
                  Text(
                    _date.isEmpty ? 'Set a target date' : goalDateLabel(_date),
                    style: T.body,
                  ),
                  const Spacer(),
                  if (_date.isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(() => _date = ''),
                      child: const Icon(Icons.close_rounded, size: 16, color: C.muted),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: widget.info.color,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text('Save goal'),
          ),
          if (widget.goal != null) ...[
            const SizedBox(height: 6),
            TextButton(onPressed: _delete, child: const Text('Delete goal')),
          ],
        ],
      ),
    );
  }
}
