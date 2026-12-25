import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class JournalView extends StatelessWidget {
  final Store store;

  const JournalView({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final trades = store.trades;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              _stat('Trades', '${trades.length}', C.text),
              _stat('Total', '${store.totalR >= 0 ? '+' : ''}${r1(store.totalR)}R',
                  store.totalR >= 0 ? C.up : C.down),
              _stat('Win', '${store.winRate.round()}%', C.text),
              _stat('Breaches', '${store.breachCount}',
                  store.breachCount == 0 ? C.up : C.down),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Text('RECENT TRADES', style: T.label),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AppBackground(child: TradeEditor(store: store))),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Trade'),
              style: FilledButton.styleFrom(
                backgroundColor: C.career,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (trades.isEmpty)
          const EmptyNote('No trades yet. Every trade in the journal counts.',
              icon: Icons.candlestick_chart_rounded)
        else
          for (final t in trades)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _tradeCard(context, t),
            ),
      ],
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 3),
          Text(label, style: T.label),
        ],
      ),
    );
  }

  Widget _tradeCard(BuildContext context, Trade t) {
    final r = t.resultR;
    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AppBackground(child: TradeEditor(store: store, trade: t))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(t.instrument.isEmpty ? 'Trade' : t.instrument, style: T.h3),
              const SizedBox(width: 8),
              Pill(t.direction.toUpperCase(), color: t.direction == 'Long' ? C.up : C.down),
              const Spacer(),
              Text(
                r == null ? '—' : '${r >= 0 ? '+' : ''}${r1(r)}R',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: r == null ? C.muted : (r >= 0 ? C.up : C.down),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${relDay(t.date)}${t.setup.isEmpty ? '' : ' · ${t.setup}'}',
            style: T.small,
          ),
          if (t.size != null || t.riskR != null) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                if (t.size != null) ...[
                  Pill('Size ${r1(t.size!)}', color: C.muted),
                  const SizedBox(width: 6),
                ],
                if (t.riskR != null) Pill('Risk ${r1(t.riskR!)}R', color: C.muted),
              ],
            ),
          ],
          if (t.breach) ...[
            const SizedBox(height: 7),
            Pill(
              t.breachRule.isEmpty ? 'Rule broken' : 'Rule: ${t.breachRule}',
              color: C.down,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          if (t.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(t.note, style: T.small),
          ],
        ],
      ),
    );
  }
}

class TradeEditor extends StatefulWidget {
  final Store store;
  final Trade? trade;

  const TradeEditor({super.key, required this.store, this.trade});

  @override
  State<TradeEditor> createState() => _TradeEditorState();
}

class _TradeEditorState extends State<TradeEditor> {
  late final TextEditingController _instrument;
  late final TextEditingController _setup;
  late final TextEditingController _size;
  late final TextEditingController _risk;
  late final TextEditingController _result;
  late final TextEditingController _rule;
  late final TextEditingController _note;
  late String _date;
  late String _direction;
  late bool _breach;

  @override
  void initState() {
    super.initState();
    final t = widget.trade;
    _instrument = TextEditingController(text: t?.instrument ?? '');
    _setup = TextEditingController(text: t?.setup ?? '');
    _size = TextEditingController(text: t?.size == null ? '' : r1(t!.size!));
    _risk = TextEditingController(text: t?.riskR == null ? '' : r1(t!.riskR!));
    _result = TextEditingController(text: t?.resultR == null ? '' : r1(t!.resultR!));
    _rule = TextEditingController(text: t?.breachRule ?? '');
    _note = TextEditingController(text: t?.note ?? '');
    _date = t?.date ?? todayKey();
    _direction = t?.direction ?? 'Long';
    _breach = t?.breach ?? false;
  }

  @override
  void dispose() {
    for (final c in [_instrument, _setup, _size, _risk, _result, _rule, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDay(_date),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030, 12, 31),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: C.career),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = dayKey(picked));
  }

  void _save() {
    if (_instrument.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add the instrument first')));
      return;
    }
    final t = Trade(
      id: widget.trade?.id ?? widget.store.newId(),
      date: _date,
      instrument: _instrument.text.trim().toUpperCase(),
      direction: _direction,
      setup: _setup.text.trim(),
      size: double.tryParse(_size.text.trim()),
      riskR: double.tryParse(_risk.text.trim()),
      resultR: double.tryParse(_result.text.trim()),
      breach: _breach,
      breachRule: _rule.text.trim(),
      note: _note.text.trim(),
    );
    widget.store.saveTrade(t);
    Navigator.of(context).pop();
  }

  void _delete() {
    widget.store.removeTrade(widget.trade!.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(widget.trade == null ? 'New trade' : 'Edit trade'),
        actions: [
          if (widget.trade != null)
            IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: C.surface2,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 15, color: C.muted),
                        const SizedBox(width: 10),
                        Text(relDay(_date), style: T.body),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    for (final d in ['Long', 'Short'])
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: d == 'Long' ? 8 : 0),
                          child: GestureDetector(
                            onTap: () => setState(() => _direction = d),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: _direction == d
                                    ? (d == 'Long' ? C.up : C.down).withValues(alpha: 0.18)
                                    : C.surface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _direction == d
                                      ? (d == 'Long' ? C.up : C.down)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: _direction == d
                                        ? (d == 'Long' ? C.up : C.down)
                                        : C.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _field('Instrument', _instrument, 'NQ, ES, GC'),
          const SizedBox(height: 12),
          _field('Setup', _setup, 'Opening range break, failed auction...'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field('Size', _size, '2', number: true)),
              const SizedBox(width: 10),
              Expanded(child: _field('Risk (R)', _risk, '1', number: true)),
              const SizedBox(width: 10),
              Expanded(child: _field('Result (R)', _result, '-1 or 2.4', number: true)),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
            child: Row(
              children: [
                const Expanded(child: Text('Broke a rule?', style: T.body)),
                Switch(
                  value: _breach,
                  activeThumbColor: C.down,
                  onChanged: (v) => setState(() => _breach = v),
                ),
              ],
            ),
          ),
          if (_breach) ...[
            const SizedBox(height: 10),
            _field('Which rule', _rule, 'No news trades, max 3 trades...'),
          ],
          const SizedBox(height: 12),
          _field('Note', _note, 'What did you see, what did you feel?', lines: 3),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: C.career,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text('Save trade'),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c, String hint,
      {bool number = false, int lines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: T.label),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          minLines: lines,
          maxLines: lines,
          textCapitalization:
              number ? TextCapitalization.none : TextCapitalization.sentences,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true, signed: true)
              : TextInputType.text,
          style: T.body,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}


class JournalTab extends StatelessWidget {
  final Store store;

  const JournalTab({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Trade journal')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [JournalView(store: store)],
        ),
      ),
    );
  }
}
