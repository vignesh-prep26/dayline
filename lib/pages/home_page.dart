import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../meta.dart';
import '../theme.dart';
import '../update.dart';
import '../widgets/log_sheet.dart';
import '../widgets/shared.dart';
import 'settings_page.dart';
import 'track_page.dart';

class HomePage extends StatelessWidget {
  final Store store;
  final UpdateInfo? update;

  const HomePage({super.key, required this.store, this.update});

  @override
  Widget build(BuildContext context) {
    final total = trackIds.length;
    final logged = trackIds.where(store.loggedToday).length;
    final best = trackIds.map(store.streak).fold<int>(0, (a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DAYLINE · 2027', style: T.label),
                      const SizedBox(height: 6),
                      const Text('Hi Vignesh', style: T.h1),
                      const SizedBox(height: 4),
                      Text(longDay(DateTime.now()), style: T.small),
                    ],
                  ),
                ),
                GlassCard(
                  radius: 18,
                  padding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AppBackground(child: SettingsPage(store: store))),
                  ),
                  child: const SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(Icons.tune_rounded, size: 20, color: C.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FadeSlideIn(index: 0, child: _hero(context, logged, total, best)),
            if (update != null) ...[
              const SizedBox(height: 14),
              FadeSlideIn(index: 1, child: _updateCard(context, update!)),
            ],
            const SizedBox(height: 16),
            FadeSlideIn(index: 2, child: _weekCard()),
            const SizedBox(height: 22),
            Row(
              children: [
                const Text('TRACKS', style: T.label),
                const Spacer(),
                Text('$logged of $total logged', style: T.small),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < trackInfos.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FadeSlideIn(
                  index: 3 + i,
                  child: _TrackTile(store: store, info: trackInfos[i]),
                ),
              ),
            const SizedBox(height: 6),
            FadeSlideIn(index: 10, child: _socialTargets()),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, int logged, int total, int best) {
    final pct = total == 0 ? 0.0 : logged / total;
    return GlassCard(
      blur: true,
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          ProgressRing(
            value: pct,
            size: 104,
            stroke: 9,
            color: C.fmge,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountUp(logged, style: T.big),
                const SizedBox(height: 2),
                Text('of $total', style: T.small.copyWith(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TODAY', style: T.label),
                const SizedBox(height: 6),
                Text(
                  logged == total ? 'All $total done' : '${total - logged} left to log',
                  style: T.h2,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (best > 0)
                      Pill('$best day streak', color: C.career, icon: Icons.bolt_rounded),
                    Pill('$logged/$total today', color: C.fmge),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _updateCard(BuildContext context, UpdateInfo u) {
    return GlassCard(
      borderColor: C.career.withValues(alpha: 0.45),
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

  Widget _weekCard() {
    final days = store.lastDays(7);
    final counts = [for (final d in days) store.loggedCountOn(dayKey(d))];
    final total = trackIds.length;
    final doneDays = counts.where((c) => c > 0).length;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('THIS WEEK', style: T.label),
              const Spacer(),
              Text('$doneDays of 7 days', style: T.small),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            counts[i] == 0 ? '' : '${counts[i]}',
                            style: T.small.copyWith(fontSize: 10, color: C.text),
                          ),
                          const SizedBox(height: 4),
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                                begin: 0, end: total == 0 ? 0 : counts[i] / total),
                            duration: Duration(milliseconds: 500 + i * 60),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => Container(
                              height: 10 + 34 * v,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    C.fmge.withValues(alpha: 0.55),
                                    C.social.withValues(alpha: 0.95),
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(weekdayLetter(days[i]),
                              style: T.label.copyWith(fontSize: 9)),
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

  Widget _socialTargets() {
    final info = infoFor('social');
    final counts = store.formatCounts('social', 7);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_rounded, size: 16, color: C.social),
              const SizedBox(width: 8),
              const Text('SOCIAL THIS WEEK', style: T.label),
              const Spacer(),
              Text('${store.weekCount('social')} of 7 days', style: T.small),
            ],
          ),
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
                  valueColor: AlwaysStoppedAnimation<Color>(C.social),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  final Store store;
  final TrackInfo info;

  const _TrackTile({required this.store, required this.info});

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
    final week = store.weekCount(info.id);
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onTap: () => openTrack(context, store, info),
      child: Row(
        children: [
          ProgressRing(
            value: week / 7,
            size: 42,
            stroke: 4,
            color: info.color,
            duration: const Duration(milliseconds: 700),
            center: Icon(info.icon, size: 16, color: info.color),
          ),
          const SizedBox(width: 12),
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
                      const Icon(Icons.bolt_rounded, size: 13, color: C.career),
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
                const SizedBox(height: 3),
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
            onTap: () {
              HapticFeedback.selectionClick();
              openEntrySheet(context, store, info);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: info.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: info.color.withValues(alpha: 0.35)),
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
    );
  }
}
