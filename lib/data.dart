import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'storage.dart';

/// Demo content for preview builds only (`--dart-define=SEED=true`).
const bool kSeedDemo = bool.fromEnvironment('SEED');

const List<String> trackIds = ['fmge', 'trading', 'career', 'family', 'health', 'social'];

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String todayKey() => dayKey(DateTime.now());

DateTime parseDay(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

class Entry {
  String did;
  int? minutes;
  int? rating;
  String note;
  String platform;
  List<String> formats;

  Entry({
    this.did = '',
    this.minutes,
    this.rating,
    this.note = '',
    this.platform = '',
    List<String>? formats,
  }) : formats = formats ?? [];

  bool get isEmpty =>
      did.trim().isEmpty &&
      note.trim().isEmpty &&
      platform.trim().isEmpty &&
      formats.isEmpty &&
      minutes == null &&
      rating == null;

  Map<String, dynamic> toJson() => {
        'did': did,
        'minutes': minutes,
        'rating': rating,
        'note': note,
        'platform': platform,
        'formats': formats,
      };

  static Entry fromJson(Map<String, dynamic> j) => Entry(
        did: (j['did'] ?? '') as String,
        minutes: (j['minutes'] as num?)?.toInt(),
        rating: (j['rating'] as num?)?.toInt(),
        note: (j['note'] ?? '') as String,
        platform: (j['platform'] ?? '') as String,
        formats: ((j['formats'] as List?) ?? const []).map((e) => '$e').toList(),
      );
}

class Goal {
  String id;
  String text;
  String targetDate;
  bool done;

  Goal({required this.id, this.text = '', this.targetDate = '', this.done = false});

  Map<String, dynamic> toJson() =>
      {'id': id, 'text': text, 'targetDate': targetDate, 'done': done};

  static Goal fromJson(Map<String, dynamic> j) => Goal(
        id: (j['id'] ?? '') as String,
        text: (j['text'] ?? '') as String,
        targetDate: (j['targetDate'] ?? '') as String,
        done: j['done'] == true,
      );
}

class TrackData {
  String goal;
  String week;
  final Map<String, Entry> entries;
  final List<Goal> goals;

  TrackData({
    this.goal = '',
    this.week = '',
    Map<String, Entry>? entries,
    List<Goal>? goals,
  })  : entries = entries ?? {},
        goals = goals ?? [];

  Map<String, dynamic> toJson() => {
        'goal': goal,
        'week': week,
        'entries': entries.map((k, v) => MapEntry(k, v.toJson())),
        'goals': goals.map((g) => g.toJson()).toList(),
      };

  static TrackData fromJson(Map<String, dynamic>? j) {
    if (j == null) return TrackData();
    final e = <String, Entry>{};
    final raw = j['entries'];
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is Map) e['$k'] = Entry.fromJson(Map<String, dynamic>.from(v));
      });
    }
    final goals = <Goal>[];
    final rawGoals = j['goals'];
    if (rawGoals is List) {
      for (final g in rawGoals) {
        if (g is Map) goals.add(Goal.fromJson(Map<String, dynamic>.from(g)));
      }
    }
    return TrackData(
      goal: (j['goal'] ?? '') as String,
      week: (j['week'] ?? '') as String,
      entries: e,
      goals: goals,
    );
  }
}

class Trade {
  String id;
  String date;
  String instrument;
  String direction;
  String setup;
  double? size;
  double? riskR;
  double? resultR;
  bool breach;
  String breachRule;
  String note;

  Trade({
    required this.id,
    required this.date,
    this.instrument = '',
    this.direction = 'Long',
    this.setup = '',
    this.size,
    this.riskR,
    this.resultR,
    this.breach = false,
    this.breachRule = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'instrument': instrument,
        'direction': direction,
        'setup': setup,
        'size': size,
        'riskR': riskR,
        'resultR': resultR,
        'breach': breach,
        'breachRule': breachRule,
        'note': note,
      };

  static Trade fromJson(Map<String, dynamic> j) => Trade(
        id: (j['id'] ?? '') as String,
        date: (j['date'] ?? todayKey()) as String,
        instrument: (j['instrument'] ?? '') as String,
        direction: (j['direction'] ?? 'Long') as String,
        setup: (j['setup'] ?? '') as String,
        size: (j['size'] as num?)?.toDouble(),
        riskR: (j['riskR'] as num?)?.toDouble(),
        resultR: (j['resultR'] as num?)?.toDouble(),
        breach: j['breach'] == true,
        breachRule: (j['breachRule'] ?? '') as String,
        note: (j['note'] ?? '') as String,
      );
}

class Note {
  String id;
  String date;
  String tag;
  String text;

  Note({required this.id, required this.date, this.tag = 'Update', this.text = ''});

  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'tag': tag, 'text': text};

  static Note fromJson(Map<String, dynamic> j) => Note(
        id: (j['id'] ?? '') as String,
        date: (j['date'] ?? todayKey()) as String,
        tag: (j['tag'] ?? 'Update') as String,
        text: (j['text'] ?? '') as String,
      );
}

class Person {
  String id;
  String name;
  String relation;
  final List<Note> notes;

  Person({required this.id, required this.name, this.relation = '', List<Note>? notes})
      : notes = notes ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  static Person fromJson(Map<String, dynamic> j) {
    final notes = <Note>[];
    final raw = j['notes'];
    if (raw is List) {
      for (final n in raw) {
        if (n is Map) notes.add(Note.fromJson(Map<String, dynamic>.from(n)));
      }
    }
    return Person(
      id: (j['id'] ?? '') as String,
      name: (j['name'] ?? '') as String,
      relation: (j['relation'] ?? '') as String,
      notes: notes,
    );
  }
}

class Thought {
  String id;
  String date;
  String text;

  Thought({required this.id, required this.date, this.text = ''});

  Map<String, dynamic> toJson() => {'id': id, 'date': date, 'text': text};

  static Thought fromJson(Map<String, dynamic> j) => Thought(
        id: (j['id'] ?? '') as String,
        date: (j['date'] ?? todayKey()) as String,
        text: (j['text'] ?? '') as String,
      );
}

class Store extends ChangeNotifier {
  final Map<String, TrackData> tracks = {for (final id in trackIds) id: TrackData()};
  final List<Trade> trades = [];
  final List<Person> people = [];
  final List<Thought> thoughts = [];

  bool loaded = false;
  Timer? _saveTimer;
  int _seq = 0;

  String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  Future<void> load() async {
    final raw = await readData();
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        _apply(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Dayline: could not read saved data ($e)');
      }
    }
    if (kSeedDemo && raw == null) _seed();
    migrate();
    loaded = true;
    notifyListeners();
  }

  void _apply(Map<String, dynamic> j) {
    final t = j['tracks'];
    if (t is Map) {
      for (final id in trackIds) {
        final v = t[id];
        tracks[id] = TrackData.fromJson(v is Map ? Map<String, dynamic>.from(v) : null);
      }
    }
    trades.clear();
    final tr = j['trades'];
    if (tr is List) {
      for (final x in tr) {
        if (x is Map) trades.add(Trade.fromJson(Map<String, dynamic>.from(x)));
      }
    }
    people.clear();
    final pp = j['people'];
    if (pp is List) {
      for (final x in pp) {
        if (x is Map) people.add(Person.fromJson(Map<String, dynamic>.from(x)));
      }
    }
    thoughts.clear();
    final th = j['thoughts'];
    if (th is List) {
      for (final x in th) {
        if (x is Map) thoughts.add(Thought.fromJson(Map<String, dynamic>.from(x)));
      }
    }
  }

  Map<String, dynamic> toJson() => {
        'app': 'dayline',
        'schema': 2,
        'savedAt': DateTime.now().toIso8601String(),
        'tracks': tracks.map((k, v) => MapEntry(k, v.toJson())),
        'trades': trades.map((t) => t.toJson()).toList(),
        'people': people.map((p) => p.toJson()).toList(),
        'thoughts': thoughts.map((t) => t.toJson()).toList(),
      };

  /// Brings older saves forward: a single 2027 goal becomes a goal with no date.
  void migrate() {
    for (final id in trackIds) {
      final t = tracks[id]!;
      if (t.goals.isEmpty && t.goal.trim().isNotEmpty) {
        t.goals.add(Goal(id: newId(), text: t.goal.trim()));
      }
    }
  }

  void addGoal(String trackId, String text, String targetDate) {
    tracks[trackId]!.goals.add(Goal(id: newId(), text: text, targetDate: targetDate));
    touch();
  }

  void updateGoal(String trackId, Goal goal) {
    final list = tracks[trackId]!.goals;
    final i = list.indexWhere((g) => g.id == goal.id);
    if (i >= 0) list[i] = goal;
    touch();
  }

  void removeGoal(String trackId, String goalId) {
    tracks[trackId]!.goals.removeWhere((g) => g.id == goalId);
    touch();
  }

  int loggedCountOn(String date) =>
      trackIds.where((id) => tracks[id]!.entries.containsKey(date)).length;

  List<String> tracksLoggedOn(String date) =>
      trackIds.where((id) => tracks[id]!.entries.containsKey(date)).toList();

  void touch() {
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), () {
      writeData(jsonEncode(toJson()));
    });
  }

  // ---- tracks -------------------------------------------------------------

  Entry? entryOf(String id, String date) => tracks[id]?.entries[date];

  void setEntry(String id, String date, Entry e) {
    tracks[id]!.entries[date] = e;
    touch();
  }

  void removeEntry(String id, String date) {
    tracks[id]!.entries.remove(date);
    touch();
  }

  void setGoal(String id, String goal) {
    tracks[id]!.goal = goal;
    touch();
  }

  void setWeek(String id, String week) {
    tracks[id]!.week = week;
    touch();
  }

  int streak(String id) {
    final e = tracks[id]!.entries;
    var d = DateTime.now();
    if (!e.containsKey(dayKey(d))) {
      d = d.subtract(const Duration(days: 1));
      if (!e.containsKey(dayKey(d))) return 0;
    }
    var n = 0;
    while (e.containsKey(dayKey(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  int weekCount(String id) {
    final e = tracks[id]!.entries;
    final now = DateTime.now();
    var n = 0;
    for (var i = 0; i < 7; i++) {
      if (e.containsKey(dayKey(now.subtract(Duration(days: i))))) n++;
    }
    return n;
  }

  Map<String, int> formatCounts(String id, int days) {
    final out = <String, int>{};
    final now = DateTime.now();
    for (var i = 0; i < days; i++) {
      final e = tracks[id]!.entries[dayKey(now.subtract(Duration(days: i)))];
      if (e == null) continue;
      for (final f in e.formats) {
        out[f] = (out[f] ?? 0) + 1;
      }
    }
    return out;
  }

  bool loggedToday(String id) => tracks[id]!.entries.containsKey(todayKey());

  List<DateTime> lastDays(int n) =>
      [for (var i = n - 1; i >= 0; i--) DateTime.now().subtract(Duration(days: i))];

  List<String> sortedDates(String id) {
    final keys = tracks[id]!.entries.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys;
  }

  // ---- trades -------------------------------------------------------------

  void saveTrade(Trade t) {
    final i = trades.indexWhere((x) => x.id == t.id);
    if (i >= 0) {
      trades[i] = t;
    } else {
      trades.add(t);
    }
    trades.sort((a, b) => b.date.compareTo(a.date));
    touch();
  }

  void removeTrade(String id) {
    trades.removeWhere((t) => t.id == id);
    touch();
  }

  double get totalR => trades.fold(0.0, (a, t) => a + (t.resultR ?? 0));

  int get breachCount => trades.where((t) => t.breach).length;

  double get winRate {
    final closed = trades.where((t) => t.resultR != null).toList();
    if (closed.isEmpty) return 0;
    final wins = closed.where((t) => (t.resultR ?? 0) > 0).length;
    return wins / closed.length * 100;
  }

  // ---- family -------------------------------------------------------------

  void savePerson(Person p) {
    final i = people.indexWhere((x) => x.id == p.id);
    if (i >= 0) {
      people[i] = p;
    } else {
      people.add(p);
    }
    touch();
  }

  void removePerson(String id) {
    people.removeWhere((p) => p.id == id);
    touch();
  }

  // ---- thoughts -----------------------------------------------------------

  void addThought(Thought t) {
    thoughts.add(t);
    thoughts.sort((a, b) => b.date.compareTo(a.date));
    touch();
  }

  void removeThought(String id) {
    thoughts.removeWhere((t) => t.id == id);
    touch();
  }

  // ---- export -------------------------------------------------------------

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  String entriesCsv() {
    final b = StringBuffer('date,track,did,minutes,rating,platform,formats,note\n');
    for (final id in trackIds) {
      final keys = tracks[id]!.entries.keys.toList()..sort();
      for (final k in keys) {
        final e = tracks[id]!.entries[k]!;
        b.writeln([
          k,
          id,
          e.did,
          e.minutes?.toString() ?? '',
          e.rating?.toString() ?? '',
          e.platform,
          e.formats.join(' | '),
          e.note,
        ].map(_csv).join(','));
      }
    }
    return b.toString();
  }

  String tradesCsv() {
    final b = StringBuffer(
        'date,instrument,direction,setup,size,risk_r,result_r,breach,breach_rule,note\n');
    for (final t in trades) {
      b.writeln([
        t.date,
        t.instrument,
        t.direction,
        t.setup,
        t.size?.toString() ?? '',
        t.riskR?.toString() ?? '',
        t.resultR?.toString() ?? '',
        t.breach ? 'yes' : 'no',
        t.breachRule,
        t.note,
      ].map(_csv).join(','));
    }
    return b.toString();
  }

  static String _csv(String v) => '"${v.replaceAll('"', '""')}"';

  int get entryCount =>
      trackIds.fold(0, (a, id) => a + tracks[id]!.entries.length);

  // ---- demo seed (preview builds only) ------------------------------------

  /// Loads the demo content used by preview builds and golden tests.
  void seedDemo() {
    _seed();
    migrate();
  }

  void _seed() {
    final now = DateTime.now();
    String d(int back) => dayKey(now.subtract(Duration(days: back)));

    tracks['fmge']!
      ..goal = 'Finish all 19 subjects once before June, then 2 revision rounds.'
      ..week = '5 days of 90 min, 1 Grand Test, 1 weak-topic fix.';
    tracks['trading']!
      ..goal = 'Learn order flow and volume profile properly, one concept a week.'
      ..week = '4 study days of 45 min plus 2 chart reviews.';
    tracks['career']!
      ..goal = 'Get a funded account to a 2nd payout and keep the journal clean.'
      ..week = '3 A+ setups max, no news trades, journal every trade.';
    tracks['family']!
      ..goal = 'Call home every day, know what everyone needs, keep health notes current.'
      ..week = '6 calls, 1 long call with amma, update every health note.';
    tracks['health']!
      ..goal = 'Sleep 7h, 4 workouts a week, keep the mind quiet.'
      ..week = '4 workouts, 6 days of 7h sleep, 1 rest day off screens.';
    tracks['social']!
      ..goal = 'One long video a week, a reel and a story daily, one X post daily.'
      ..week = '1 long video, 7 reels, 7 stories, 7 X posts.';

    tracks['fmge']!.goals.addAll([
      Goal(id: newId(), text: 'Finish Pathology and Pharmacology revision', targetDate: '2027-03-31'),
      Goal(id: newId(), text: 'Two full Grand Test cycles before June', targetDate: '2027-06-15'),
    ]);
    tracks['trading']!.goals.add(Goal(
        id: newId(), text: 'Order flow and volume profile, one concept a week', targetDate: '2027-02-28'));
    tracks['career']!.goals.addAll([
      Goal(id: newId(), text: 'Second payout on the funded account', targetDate: '2027-06-30'),
      Goal(id: newId(), text: 'Zero rule breaches for a full month', targetDate: '2027-01-31'),
    ]);
    tracks['family']!.goals.add(Goal(
        id: newId(), text: 'Call amma every night, no missed weeks', targetDate: '2027-12-31'));
    tracks['health']!.goals.add(Goal(
        id: newId(), text: 'Train 4x a week and sleep 7h', targetDate: '2027-03-31'));
    tracks['social']!.goals.add(Goal(
        id: newId(), text: '52 long videos in 2027', targetDate: '2027-12-31'));

    void e(String id, int back, String did, int? min, int? rating, [String note = '']) {
      tracks[id]!.entries[d(back)] = Entry(did: did, minutes: min, rating: rating, note: note);
    }

    e('fmge', 0, 'Pathology: neoplasia + Robbins questions', 95, 4, 'Mnemonic for tumour markers worked.');
    e('fmge', 1, 'Pharmacology: autonomic drugs', 80, 3);
    e('fmge', 2, 'Anatomy revision: upper limb', 60, 3, 'Forgot brachial plexus again.');
    e('fmge', 3, 'Grand Test 4 + review', 150, 4, '62%. Weak: PSM.');
    e('fmge', 5, 'Microbiology: mycology', 70, 3);
    e('fmge', 6, 'Physiology: renal', 75, 4);

    e('trading', 0, 'Order flow: absorption at the open', 45, 4, 'Watched NQ open replay.');
    e('trading', 2, 'Volume profile: value area rules', 40, 3);
    e('trading', 4, 'Read 20 pages of auction market theory', 35, 3);

    e('career', 0, 'Journaled 2 trades, no chase', 20, 4);
    e('career', 1, 'Reviewed last week, cut size to 1R', 15, 5, 'Clean day, no breaches.');
    e('career', 3, 'Skipped a news candle', 10, 4);

    e('family', 0, 'Called amma, appa BP check booked', 25, 5, 'Appa BP 138/88, recheck Friday.');
    e('family', 1, 'Video call with akka about her exams', 30, 4);
    e('family', 2, 'Sent medicine list to uncle', 10, 4);

    tracks['social']!.entries[d(0)] = Entry(
        did: 'Reel on how I revise FMGE subjects + story',
        rating: 4,
        platform: 'Instagram',
        formats: ['Reel/Post', 'Story']);
    tracks['social']!.entries[d(1)] = Entry(
        did: 'X post on order flow notes',
        rating: 3,
        platform: 'X',
        formats: ['X post']);
    tracks['social']!.entries[d(3)] = Entry(
        did: 'Long video: week 1 plan',
        rating: 5,
        platform: 'YouTube',
        formats: ['Long video', 'Story']);

    e('health', 0, 'Gym push day + walk', 55, 4, 'Slept 6.5h, coffee late.');
    e('health', 1, 'Walk + early sleep', 40, 4);
    e('health', 2, 'Rest day, 10 min breathing', 10, 3);

    trades.addAll([
      Trade(id: newId(), date: d(0), instrument: 'NQ', direction: 'Long', setup: 'Opening range break + retest', size: 2, riskR: 1, resultR: 2.4, breach: false, note: 'A+ setup, waited for the retest.'),
      Trade(id: newId(), date: d(1), instrument: 'ES', direction: 'Short', setup: 'Failed auction at VAH', size: 1, riskR: 1, resultR: -1, breach: false, note: 'Stopped out clean, no issue.'),
      Trade(id: newId(), date: d(2), instrument: 'NQ', direction: 'Long', setup: 'Chase after news spike', size: 3, riskR: 1.5, resultR: -1.5, breach: true, breachRule: 'No news trades', note: 'Broke my own rule. Size was too big.'),
      Trade(id: newId(), date: d(4), instrument: 'ES', direction: 'Long', setup: 'Value area rotation', size: 2, riskR: 1, resultR: 1.2, breach: false),
      Trade(id: newId(), date: d(6), instrument: 'NQ', direction: 'Short', setup: 'Order flow divergence', size: 1, riskR: 1, resultR: 0.8, breach: false, note: 'Cut early, still fine.'),
    ]);
    trades.sort((a, b) => b.date.compareTo(a.date));

    final amma = Person(id: newId(), name: 'Amma', relation: 'Mother');
    amma.notes.addAll([
      Note(id: newId(), date: d(0), tag: 'Health', text: 'BP 138/88 at home. Recheck Friday, cut salt.'),
      Note(id: newId(), date: d(3), tag: 'To do', text: 'Book appointment with Dr. Rao for the knee pain.'),
    ]);
    final appa = Person(id: newId(), name: 'Appa', relation: 'Father');
    appa.notes.add(Note(id: newId(), date: d(2), tag: 'Update', text: 'Back from Chennai, work travel next week.'));
    people.addAll([amma, appa]);

    thoughts.addAll([
      Thought(id: newId(), date: d(0), text: 'Two months left in the year. I want 2027 to be the year I actually finish things I start.'),
      Thought(id: newId(), date: d(2), text: 'Trading feels good when I follow the plan. The loss is not the problem, the rule break is.'),
    ]);
  }
}
