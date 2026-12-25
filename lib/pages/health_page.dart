import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class ThoughtsView extends StatelessWidget {
  final Store store;

  const ThoughtsView({super.key, required this.store});

  Future<void> _add(BuildContext context) async {
    final c = TextEditingController();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return Container(
          decoration: const BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('A thought', style: T.h2),
              const SizedBox(height: 12),
              TextField(
                controller: c,
                autofocus: true,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                style: T.body,
                decoration: const InputDecoration(hintText: 'What is on your mind?'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, c.text.trim()),
                style: FilledButton.styleFrom(
                  backgroundColor: C.health,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
    if (text != null && text.isNotEmpty) {
      store.addThought(Thought(id: store.newId(), date: todayKey(), text: text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final thoughts = store.thoughts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text('Thoughts', style: T.h2),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Thought'),
              style: FilledButton.styleFrom(
                backgroundColor: C.health,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (thoughts.isEmpty)
          const EmptyNote('Write what you are thinking. Nobody else reads it.',
              icon: Icons.psychology_alt_rounded)
        else
          for (final t in thoughts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(t.id),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 18),
                  decoration: BoxDecoration(
                    color: C.down.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: C.down),
                ),
                onDismissed: (_) => store.removeThought(t.id),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(relDay(t.date), style: T.label),
                      const SizedBox(height: 8),
                      Text(t.text, style: T.body),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
