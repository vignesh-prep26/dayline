import 'package:flutter/material.dart';

import 'theme.dart';

class TrackInfo {
  final String id;
  final String name;
  final String tab;
  final String didHint;
  final String ratingLabel;
  final String goalHint;
  final String weekHint;
  final Color color;
  final IconData icon;

  /// Extra tick-boxes for the day (social formats). Empty for most tracks.
  final List<String> formats;

  /// Weekly targets per format, used to draw the "this week" card.
  final Map<String, int> targets;

  const TrackInfo({
    required this.id,
    required this.name,
    required this.tab,
    required this.didHint,
    required this.ratingLabel,
    required this.goalHint,
    required this.weekHint,
    required this.color,
    required this.icon,
    this.formats = const [],
    this.targets = const {},
  });
}

const List<TrackInfo> trackInfos = [
  TrackInfo(
    id: 'fmge',
    name: 'FMGE subjects',
    tab: 'FMGE',
    didHint: 'What did you study?',
    ratingLabel: 'How well did it go?',
    goalHint: 'e.g. Finish all 19 subjects once, then 2 revision rounds',
    weekHint: 'e.g. 5 days of 90 min, 1 Grand Test, fix the weakest subject',
    color: C.fmge,
    icon: Icons.menu_book_rounded,
  ),
  TrackInfo(
    id: 'trading',
    name: 'Trading concepts',
    tab: 'Trading',
    didHint: 'Which concept did you study?',
    ratingLabel: 'How clear is it now?',
    goalHint: 'e.g. Learn order flow and volume profile, one concept a week',
    weekHint: 'e.g. 4 study days of 45 min plus 2 chart reviews',
    color: C.trading,
    icon: Icons.candlestick_chart_rounded,
  ),
  TrackInfo(
    id: 'career',
    name: 'Trading career',
    tab: 'Career',
    didHint: 'What moved your career forward today?',
    ratingLabel: 'How was your process?',
    goalHint: 'e.g. Reach a 2nd payout and keep the journal clean',
    weekHint: 'e.g. 3 A+ setups max, no news trades, journal every trade',
    color: C.career,
    icon: Icons.trending_up_rounded,
  ),
  TrackInfo(
    id: 'family',
    name: 'Family',
    tab: 'Family',
    didHint: 'What did you do for family today?',
    ratingLabel: 'How connected did you feel?',
    goalHint: 'e.g. Call home daily, know what everyone needs, keep health notes current',
    weekHint: 'e.g. 6 calls, 1 long call with amma, update every health note',
    color: C.family,
    icon: Icons.people_alt_rounded,
  ),
  TrackInfo(
    id: 'health',
    name: 'Health & mind',
    tab: 'Health',
    didHint: 'What did you do for yourself?',
    ratingLabel: 'Mood today',
    goalHint: 'e.g. Sleep 7h, train 4x a week, keep the mind quiet',
    weekHint: 'e.g. 4 workouts, 6 nights of 7h sleep, 1 day off screens',
    color: C.health,
    icon: Icons.self_improvement_rounded,
  ),
  TrackInfo(
    id: 'social',
    name: 'Social media',
    tab: 'Social',
    didHint: 'What did you post today?',
    ratingLabel: 'Happy with the output?',
    goalHint: 'One long video a week, a reel and a story daily, one X post daily',
    weekHint: '1 long video, 7 reels or posts, 7 stories, 7 X posts',
    color: C.social,
    icon: Icons.campaign_rounded,
    formats: ['Long video', 'Reel/Post', 'Story', 'X post'],
    targets: {'Long video': 1, 'Reel/Post': 7, 'Story': 7, 'X post': 7},
  ),
];

TrackInfo infoFor(String id) => trackInfos.firstWhere((t) => t.id == id);

/// Platforms offered as quick chips on the social track.
const List<String> platformChoices = ['Instagram', 'YouTube', 'X', 'LinkedIn'];
