import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../meta.dart';
import '../theme.dart';
import '../update.dart';
import '../widgets/log_sheet.dart';
import '../widgets/shared.dart';
import 'settings_page.dart';
import 'track_page.dart';

class TodayPage extends StatelessWidget {
  final Store store;
  final UpdateInfo? update;

  const TodayPage({super.key, required this.store, this.update});

  @override
  Widget build(BuildContext context) {
    final logged = trackIds.where(store.loggedToday).length;
    final total = trackIds.length;
    final best = trackIds.map(store.streak).fold<int>(0, (a, b) => a > b ? a : b);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DAYLINE · 2027', style: T.label),
                      const SizedBox(height: 3),
                      Text(relDay(todayKey()), style: T.h1),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SettingsPage(store: store)),
                  ),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _summary(logged, total, best),
            if (update != null) ...[
              const SizedBox(height: 12),
              _updateCard(context, update!),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('TRACKS', style: T.label),
                const Spacer(),
                Text('$logged of $total logged', style: T.small),
              ],
            ),
            const SizedBox(height: 8),
            for (final info in trackInfos)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TrackRow(store: store, info: info),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(int logged, int total, int best) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [C.fmge.withValues(alpha: 0.22), C.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: C.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$logged', style: T.big),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('of $total today', style: T.small),
              ),
              const Spacer(),
              if (best > 0)
                Pill('$best day streak', color: C.career, icon: Icons.local_fire_department_rounded),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            logged == total ? 'All $total done today. Good.' : 'Log the rest before you sleep.',
            style: T.small,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                for (var i = 0; i < total; i++)
                  Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                      color: i < logged ? C.fmge : C.surface2,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _updateCard(BuildContext context, UpdateInfo u) {
    return AppCard(
      borderColor: C.career.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.system_update_rounded, size: 18, color: C.career),
              const SizedBox(width: 8),
              Expanded(child: Text('Dayline ${u.version} is out', style: T.h3)),
              TextButton(
                onPressed: u.apkUrl.isEmpty ? null : () => launchUrl(Uri.parse(u.apkUrl)),
                child: const Text('Download'),
              ),
            ],
          ),
          if (u.notes.isNotEmpty) Text(u.notes, style: T.small),
        ],
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  final Store store;
  final TrackInfo info;

  const _TrackRow({required this.store, required this.info});

  String _summaryOf(Entry e) {
    if (info.id == 'social') {
      final parts = <String>[];
      if (e.formats.isNotEmpty) parts.add(e.formats.join(' + '));
      if (e.platform.isNotEmpty) parts.add(e.platform);
      if (parts.isEmpty && e.did.isNotEmpty) parts.add(e.did);
      return parts.isEmpty ? 'Logged' : parts.join(' · ');
    }
    final bits = <String>[];
    if (e.did.isNotEmpty) bits.add(e.did);
    if (e.minutes != null) bits.add('${e.minutes} min');
    if (e.rating != null) bits.add('${e.rating}/5');
    return bits.isEmpty ? 'Logged' : bits.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final entry = store.entryOf(info.id, todayKey());
    final streak = store.streak(info.id);
    return Material(
      color: C.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: C.line),
      ),
      child: InkWell(
        onTap: () => openTrack(context, store, info),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: info.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(info.icon, size: 18, color: info.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            info.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: T.body.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (streak > 0) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.local_fire_department_rounded,
                              size: 12, color: C.career),
                          const SizedBox(width: 2),
                          Text(
                            '${streak}d',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: C.career,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry == null ? 'Not logged today' : _summaryOf(entry),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.small.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => openEntrySheet(context, store, info),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: info.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    entry == null ? 'Log' : 'Edit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: info.color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
