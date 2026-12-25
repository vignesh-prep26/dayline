import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class PeopleView extends StatelessWidget {
  final Store store;

  const PeopleView({super.key, required this.store});

  Future<void> _addPerson(BuildContext context) async {
    final name = TextEditingController();
    final rel = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.surface,
        title: const Text('Add family member', style: T.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rel,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Relation (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      store.savePerson(
        Person(id: store.newId(), name: name.text.trim(), relation: rel.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text('Family notes', style: T.h2),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _addPerson(context),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
              label: const Text('Person'),
              style: FilledButton.styleFrom(
                backgroundColor: C.family,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Health notes, updates and what you can do, per person.', style: T.small),
        const SizedBox(height: 12),
        if (store.people.isEmpty)
          const EmptyNote('Add amma, appa, brothers, anyone you track.',
              icon: Icons.people_alt_rounded)
        else
          for (final p in store.people)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        AppBackground(child: PersonPage(store: store, personId: p.id)),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: C.family.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          p.name.isEmpty ? '?' : p.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800, color: C.family),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(p.name, style: T.h3),
                              if (p.relation.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(p.relation, style: T.small),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.notes.isEmpty
                                ? 'No notes yet'
                                : '${p.notes.length} note${p.notes.length == 1 ? '' : 's'} · ${([...p.notes]..sort((a, b) => b.date.compareTo(a.date))).first.text}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: T.small,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: C.muted),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class PersonPage extends StatelessWidget {
  final Store store;
  final String personId;

  const PersonPage({super.key, required this.store, required this.personId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final p = store.people.firstWhere(
          (x) => x.id == personId,
          orElse: () => Person(id: personId, name: ''),
        );
        final notes = [...p.notes]..sort((a, b) => b.date.compareTo(a.date));
        return Scaffold(
          appBar: AppBar(
            title: Text(p.name.isEmpty ? 'Person' : p.name),
            actions: [
              IconButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: C.surface,
                      title: Text('Remove ${p.name}?', style: T.h2),
                      content: Text('All notes for ${p.name} will be deleted.', style: T.small),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel')),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(backgroundColor: C.down),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    store.removePerson(p.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => openNoteSheet(context, store, p.id),
            backgroundColor: C.family,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Note'),
          ),
          body: notes.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    EmptyNote('No notes yet. Add a health note, an update, or a to-do.',
                        icon: Icons.note_add_rounded),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    for (final n in notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(n.id),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 18),
                            decoration: BoxDecoration(
                              color: C.down.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete_outline_rounded, color: C.down),
                          ),
                          onDismissed: (_) {
                            p.notes.removeWhere((x) => x.id == n.id);
                            store.savePerson(p);
                          },
                          child: AppCard(
                            onTap: () => openNoteSheet(context, store, p.id, note: n),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Pill(n.tag, color: _tagColor(n.tag)),
                                    const Spacer(),
                                    Text(relDay(n.date), style: T.label),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(n.text, style: T.body),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

Color _tagColor(String tag) {
  switch (tag) {
    case 'Health':
      return C.down;
    case 'To do':
      return C.career;
    default:
      return C.family;
  }
}

Future<void> openNoteSheet(BuildContext context, Store store, String personId, {Note? note}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => NoteSheet(store: store, personId: personId, note: note),
  );
}

class NoteSheet extends StatefulWidget {
  final Store store;
  final String personId;
  final Note? note;

  const NoteSheet({super.key, required this.store, required this.personId, this.note});

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final TextEditingController _text;
  late String _tag;
  late String _date;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.note?.text ?? '');
    _tag = widget.note?.tag ?? 'Update';
    _date = widget.note?.date ?? todayKey();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDay(_date),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null) setState(() => _date = dayKey(picked));
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final person = widget.store.people.firstWhere((p) => p.id == widget.personId);
    if (widget.note == null) {
      person.notes.add(
        Note(id: widget.store.newId(), date: _date, tag: _tag, text: text),
      );
    } else {
      widget.note!
        ..date = _date
        ..tag = _tag
        ..text = text;
    }
    widget.store.savePerson(person);
    Navigator.of(context).pop();
  }

  void _delete() {
    final person = widget.store.people.firstWhere((p) => p.id == widget.personId);
    person.notes.removeWhere((n) => n.id == widget.note!.id);
    widget.store.savePerson(person);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                decoration:
                    BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Text('Family note', style: T.h2)),
                TextButton(
                  onPressed: _pickDate,
                  child: Text(relDay(_date), style: const TextStyle(color: C.family)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final tag in ['Health', 'Update', 'To do'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _tag = tag),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _tag == tag
                              ? _tagColor(tag).withValues(alpha: 0.18)
                              : C.surface2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _tag == tag ? _tagColor(tag) : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _tag == tag ? _tagColor(tag) : C.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              autofocus: widget.note == null,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 6,
              style: T.body,
              decoration: const InputDecoration(hintText: 'What is happening, what can you do?'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: C.family,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Save note'),
            ),
            if (widget.note != null) ...[
              const SizedBox(height: 6),
              TextButton(onPressed: _delete, child: const Text('Delete note')),
            ],
          ],
        ),
      ),
    );
  }
}
