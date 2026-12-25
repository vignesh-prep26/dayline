import 'package:flutter/material.dart';

import '../data.dart';
import '../meta.dart';
import '../theme.dart';
import 'shared.dart';

/// Quick log / edit sheet for one track on one day.
Future<void> openEntrySheet(
  BuildContext context,
  Store store,
  TrackInfo info, {
  String? date,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => EntrySheet(store: store, info: info, date: date ?? todayKey()),
  );
}

class EntrySheet extends StatefulWidget {
  final Store store;
  final TrackInfo info;
  final String date;

  const EntrySheet({super.key, required this.store, required this.info, required this.date});

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late final TextEditingController _did;
  late final TextEditingController _note;
  late final TextEditingController _mins;
  int? _rating;
  bool _existing = false;
  final Set<String> _formats = {};
  final Set<String> _platforms = {};

  static const List<int> _minChoices = [15, 30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    final e = widget.store.entryOf(widget.info.id, widget.date);
    _existing = e != null;
    _did = TextEditingController(text: e?.did ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _mins = TextEditingController(text: e?.minutes?.toString() ?? '');
    _rating = e?.rating;
    if (e != null) {
      _formats.addAll(e.formats);
      _platforms.addAll(
        e.platform.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty),
      );
    }
  }

  @override
  void dispose() {
    _did.dispose();
    _note.dispose();
    _mins.dispose();
    super.dispose();
  }

  void _save() {
    final e = Entry(
      did: _did.text.trim(),
      note: _note.text.trim(),
      minutes: int.tryParse(_mins.text.trim()),
      rating: _rating,
      platform: _platforms.join(', '),
      formats: widget.info.formats.where(_formats.contains).toList(),
    );
    if (e.isEmpty) {
      widget.store.removeEntry(widget.info.id, widget.date);
    } else {
      widget.store.setEntry(widget.info.id, widget.date, e);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    widget.store.removeEntry(widget.info.id, widget.date);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.info.color;
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + inset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: C.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(widget.info.icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.info.name, style: T.h2)),
                Text(relDay(widget.date), style: T.small),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _did,
              autofocus: !_existing,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              minLines: 1,
              style: T.body,
              decoration: InputDecoration(hintText: widget.info.didHint),
            ),
            if (widget.info.formats.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('POSTED', style: T.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in widget.info.formats)
                    _Choice(
                      label: f,
                      selected: _formats.contains(f),
                      color: color,
                      onTap: () => setState(() {
                        if (!_formats.remove(f)) _formats.add(f);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('WHERE', style: T.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in platformChoices)
                    _Choice(
                      label: p,
                      selected: _platforms.contains(p),
                      color: color,
                      onTap: () => setState(() {
                        if (!_platforms.remove(p)) _platforms.add(p);
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Text(
              widget.info.id == 'social' ? 'TIME SPENT (MINUTES)' : 'MINUTES',
              style: T.label,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _minChoices)
                  _Choice(
                    label: '$m',
                    selected: _mins.text.trim() == '$m',
                    color: color,
                    onTap: () => setState(() {
                      _mins.text = _mins.text.trim() == '$m' ? '' : '$m';
                    }),
                  ),
                SizedBox(
                  width: 74,
                  child: TextField(
                    controller: _mins,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: T.body,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'min',
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(widget.info.ratingLabel.toUpperCase(), style: T.label),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Padding(
                    padding: EdgeInsets.only(right: i == 5 ? 0 : 8),
                    child: _Choice(
                      label: '$i',
                      width: 62,
                      selected: _rating == i,
                      color: color,
                      onTap: () => setState(() => _rating = _rating == i ? null : i),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              minLines: 1,
              style: T.body,
              decoration: const InputDecoration(hintText: 'Note (optional)'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Save'),
            ),
            if (_existing) ...[
              const SizedBox(height: 6),
              TextButton(onPressed: _delete, child: const Text('Delete this entry')),
            ],
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final double? width;

  const _Choice({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        alignment: width == null ? null : Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : C.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? color : C.muted,
          ),
        ),
      ),
    );
  }
}
