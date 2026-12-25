import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data.dart';
import '../storage.dart';
import '../theme.dart';
import '../update.dart';
import '../widgets/shared.dart';

class SettingsPage extends StatefulWidget {
  final Store store;

  const SettingsPage({super.key, required this.store});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _checking = false;

  Future<void> _export(String filename, String content, String subject) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await saveExportFile(filename, content);
      if (path == null) {
        await Clipboard.setData(ClipboardData(text: content));
        messenger.showSnackBar(SnackBar(content: Text('$filename copied to clipboard')));
        return;
      }
      await SharePlus.instance.share(
        ShareParams(files: [XFile(path)], subject: subject, text: subject),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<void> _checkUpdates() async {
    setState(() => _checking = true);
    final u = await checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);
    if (u == null) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: C.surface,
          title: const Text('You are up to date', style: T.h2),
          content: Text('Dayline $kAppVersion (build $kAppBuild).', style: T.small),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        ),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.surface,
        title: Text('Dayline ${u.version} is ready', style: T.h2),
        content: Text(u.notes, style: T.small),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Later')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _export('dayline-update.txt', u.apkUrl, 'Dayline update link');
            },
            child: const Text('Get link'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final notes = s.people.fold<int>(0, (a, p) => a + p.notes.length);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text('EXPORT', style: T.label),
          const SizedBox(height: 8),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _row(
                  Icons.backup_rounded,
                  'Full backup (JSON)',
                  'Everything, ready to restore',
                  () => _export(
                    'dayline-backup-${todayKey()}.json',
                    s.exportJson(),
                    'Dayline backup',
                  ),
                ),
                const Divider(height: 1),
                _row(
                  Icons.table_chart_rounded,
                  'Daily entries (CSV)',
                  '${s.entryCount} entries',
                  () => _export(
                    'dayline-entries-${todayKey()}.csv',
                    s.entriesCsv(),
                    'Dayline entries',
                  ),
                ),
                const Divider(height: 1),
                _row(
                  Icons.candlestick_chart_rounded,
                  'Trades (CSV)',
                  '${s.trades.length} trades',
                  () => _export(
                    'dayline-trades-${todayKey()}.csv',
                    s.tradesCsv(),
                    'Dayline trades',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('DATA', style: T.label),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                _statLine('Daily entries', '${s.entryCount}'),
                _statLine('Trades journaled', '${s.trades.length}'),
                _statLine('Family notes', '$notes'),
                _statLine('Thoughts', '${s.thoughts.length}'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded, size: 13, color: C.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Stored on this phone only. Works offline. Nothing is uploaded.',
                        style: T.small.copyWith(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('UPDATES', style: T.label),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Dayline $kAppVersion', style: T.h3),
                    ),
                    Text('build $kAppBuild', style: T.small),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _checking ? null : _checkUpdates,
                  icon: _checking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.system_update_rounded, size: 16),
                  label: Text(_checking ? 'Checking...' : 'Check for updates'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.text,
                    side: const BorderSide(color: C.line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('ABOUT', style: T.label),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dayline', style: T.h3),
                const SizedBox(height: 6),
                Text(
                  'Six tracks for 2027: FMGE, trading concepts, trading career with a trade journal, family, your own health and mind, and social media output. One screen to log the day.',
                  style: T.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 18, color: C.fmge),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.body.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: T.small.copyWith(fontSize: 11.5)),
                ],
              ),
            ),
            const Icon(Icons.ios_share_rounded, size: 16, color: C.muted),
          ],
        ),
      ),
    );
  }

  Widget _statLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: T.small)),
          Text(value, style: T.body.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
