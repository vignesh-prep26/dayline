import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';

const List<String> _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _mo = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

String prettyDay(String key) {
  final d = parseDay(key);
  return '${_wd[d.weekday - 1]}, ${d.day} ${_mo[d.month - 1]}';
}

String relDay(String key) {
  if (key == todayKey()) return 'Today';
  final y = dayKey(DateTime.now().subtract(const Duration(days: 1)));
  if (key == y) return 'Yesterday';
  return prettyDay(key);
}

String weekdayLetter(DateTime d) => _wd[d.weekday - 1].substring(0, 1);

/// 2.4 -> "2.4", 2.0 -> "2"
String r1(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(1);
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor ?? C.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const Pill(this.text, {super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class WeekStrip extends StatelessWidget {
  final Store store;
  final String trackId;
  final Color color;

  const WeekStrip({super.key, required this.store, required this.trackId, required this.color});

  @override
  Widget build(BuildContext context) {
    final days = store.lastDays(7);
    final entries = store.tracks[trackId]!.entries;
    final today = todayKey();
    return Row(
      children: [
        for (final d in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                children: [
                  Text(weekdayLetter(d), style: T.label.copyWith(fontSize: 9, letterSpacing: 0.4)),
                  const SizedBox(height: 5),
                  Container(
                    height: 22,
                    decoration: BoxDecoration(
                      color: entries.containsKey(dayKey(d)) ? color : C.surface2,
                      borderRadius: BorderRadius.circular(5),
                      border: dayKey(d) == today ? Border.all(color: color, width: 1.4) : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class Segmented extends StatelessWidget {
  final List<String> labels;
  final int value;
  final ValueChanged<int> onChanged;

  const Segmented({super.key, required this.labels, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: C.surface2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: i == value ? C.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: i == value ? C.text : C.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyNote extends StatelessWidget {
  final String text;
  final IconData icon;

  const EmptyNote(this.text, {super.key, this.icon = Icons.inbox_rounded});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      child: Column(
        children: [
          Icon(icon, size: 22, color: C.muted),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: T.small),
        ],
      ),
    );
  }
}

Future<void> editTextDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String initial,
  required ValueChanged<String> onSave,
}) async {
  final c = TextEditingController(text: initial);
  final res = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: C.surface,
      title: Text(title, style: T.h2),
      content: TextField(
        controller: c,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        style: T.body,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save')),
      ],
    ),
  );
  if (res != null) onSave(res);
}
