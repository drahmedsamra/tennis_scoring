import 'match_config.dart';

enum PlayerSide {
  player1,
  player2;

  PlayerSide get other =>
      this == PlayerSide.player1 ? PlayerSide.player2 : PlayerSide.player1;
}

enum PointTag { none, ace, fault, doubleFault, winner, unforcedError }

enum CalloutType {
  matchPoint,
  setPoint,
  decidingPoint,
  breakPoint,
  superTiebreak,
  tiebreak,
  deuce,
}

class MatchCallout {
  const MatchCallout({required this.type, this.side});

  final CalloutType type;
  final PlayerSide? side;
}

class SetScore {
  const SetScore({
    required this.p1Games,
    required this.p2Games,
    this.p1TiebreakPoints,
    this.p2TiebreakPoints,
    this.isSuperTiebreak = false,
  });

  final int p1Games;
  final int p2Games;
  final int? p1TiebreakPoints;
  final int? p2TiebreakPoints;
  final bool isSuperTiebreak;

  PlayerSide get winner =>
      p1Games >= p2Games ? PlayerSide.player1 : PlayerSide.player2;

  bool get hasTiebreakScore =>
      !isSuperTiebreak &&
      p1TiebreakPoints != null &&
      p2TiebreakPoints != null;

  int? get loserTiebreakPoints {
    if (!hasTiebreakScore) return null;
    return p1Games > p2Games ? p2TiebreakPoints : p1TiebreakPoints;
  }

  String formatted({bool bracketSuperTiebreak = true}) {
    if (isSuperTiebreak) {
      return bracketSuperTiebreak ? '[$p1Games-$p2Games]' : '$p1Games-$p2Games';
    }
    if (hasTiebreakScore) {
      return '$p1Games-$p2Games(${loserTiebreakPoints ?? 0})';
    }
    return '$p1Games-$p2Games';
  }

  Map<String, dynamic> toJson() {
    return {
      'p1Games': p1Games,
      'p2Games': p2Games,
      'p1TiebreakPoints': p1TiebreakPoints,
      'p2TiebreakPoints': p2TiebreakPoints,
      'isSuperTiebreak': isSuperTiebreak,
    };
  }

  factory SetScore.fromJson(Map<String, dynamic> json) {
    return SetScore(
      p1Games: (json['p1Games'] as int?) ?? 0,
      p2Games: (json['p2Games'] as int?) ?? 0,
      p1TiebreakPoints: json['p1TiebreakPoints'] as int?,
      p2TiebreakPoints: json['p2TiebreakPoints'] as int?,
      isSuperTiebreak: (json['isSuperTiebreak'] as bool?) ?? false,
    );
  }
}

class PlayerStats {
  const PlayerStats({
    this.pointsWon = 0,
    this.aces = 0,
    this.doubleFaults = 0,
    this.winners = 0,
    this.unforcedErrors = 0,
    this.breakPointsWon = 0,
    this.breakPointsTotal = 0,
    this.serviceGamesWon = 0,
    this.serviceGamesTotal = 0,
    this.firstServesIn = 0,
    this.servePointsTotal = 0,
  });

  final int pointsWon;
  final int aces;
  final int doubleFaults;
  final int winners;
  final int unforcedErrors;
  final int breakPointsWon;
  final int breakPointsTotal;
  final int serviceGamesWon;
  final int serviceGamesTotal;
  final int firstServesIn;
  final int servePointsTotal;

  int get firstServePercent => servePointsTotal == 0
      ? 0
      : ((firstServesIn / servePointsTotal) * 100).round();

  PlayerStats copyWith({
    int? pointsWon,
    int? aces,
    int? doubleFaults,
    int? winners,
    int? unforcedErrors,
    int? breakPointsWon,
    int? breakPointsTotal,
    int? serviceGamesWon,
    int? serviceGamesTotal,
    int? firstServesIn,
    int? servePointsTotal,
  }) {
    return PlayerStats(
      pointsWon: pointsWon ?? this.pointsWon,
      aces: aces ?? this.aces,
      doubleFaults: doubleFaults ?? this.doubleFaults,
      winners: winners ?? this.winners,
      unforcedErrors: unforcedErrors ?? this.unforcedErrors,
      breakPointsWon: breakPointsWon ?? this.breakPointsWon,
      breakPointsTotal: breakPointsTotal ?? this.breakPointsTotal,
      serviceGamesWon: serviceGamesWon ?? this.serviceGamesWon,
      serviceGamesTotal: serviceGamesTotal ?? this.serviceGamesTotal,
      firstServesIn: firstServesIn ?? this.firstServesIn,
      servePointsTotal: servePointsTotal ?? this.servePointsTotal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pointsWon': pointsWon,
      'aces': aces,
      'doubleFaults': doubleFaults,
      'winners': winners,
      'unforcedErrors': unforcedErrors,
      'breakPointsWon': breakPointsWon,
      'breakPointsTotal': breakPointsTotal,
      'serviceGamesWon': serviceGamesWon,
      'serviceGamesTotal': serviceGamesTotal,
      'firstServesIn': firstServesIn,
      'servePointsTotal': servePointsTotal,
    };
  }

  factory PlayerStats.fromJson(Map<String, dynamic> json) {
    return PlayerStats(
      pointsWon: (json['pointsWon'] as int?) ?? 0,
      aces: (json['aces'] as int?) ?? 0,
      doubleFaults: (json['doubleFaults'] as int?) ?? 0,
      winners: (json['winners'] as int?) ?? 0,
      unforcedErrors: (json['unforcedErrors'] as int?) ?? 0,
      breakPointsWon: (json['breakPointsWon'] as int?) ?? 0,
      breakPointsTotal: (json['breakPointsTotal'] as int?) ?? 0,
      serviceGamesWon: (json['serviceGamesWon'] as int?) ?? 0,
      serviceGamesTotal: (json['serviceGamesTotal'] as int?) ?? 0,
      firstServesIn: (json['firstServesIn'] as int?) ?? 0,
      servePointsTotal: (json['servePointsTotal'] as int?) ?? 0,
    );
  }
}

class MatchSnapshot {
  const MatchSnapshot({
    this.completedSets = const [],
    this.currentP1Games = 0,
    this.currentP2Games = 0,
    this.currentP1Points = 0,
    this.currentP2Points = 0,
    this.isInTiebreak = false,
    this.isInSuperTiebreak = false,
    this.activeTiebreakTarget = 7,
    this.currentServer = PlayerSide.player1,
    this.tiebreakInitialServer = PlayerSide.player1,
    this.isSecondServe = false,
    this.isMatchOver = false,
    this.winner,
    this.changeEndsNow = false,
    this.p1Stats = const PlayerStats(),
    this.p2Stats = const PlayerStats(),
    this.lastPointTag = PointTag.none,
    this.lastPointWinner,
  });

  final List<SetScore> completedSets;
  final int currentP1Games;
  final int currentP2Games;
  final int currentP1Points;
  final int currentP2Points;
  final bool isInTiebreak;
  final bool isInSuperTiebreak;
  final int activeTiebreakTarget;
  final PlayerSide currentServer;
  final PlayerSide tiebreakInitialServer;
  final bool isSecondServe;
  final bool isMatchOver;
  final PlayerSide? winner;
  final bool changeEndsNow;
  final PlayerStats p1Stats;
  final PlayerStats p2Stats;
  final PointTag lastPointTag;
  final PlayerSide? lastPointWinner;

  int get p1SetsWon =>
      completedSets.where((s) => s.p1Games > s.p2Games).length;

  int get p2SetsWon =>
      completedSets.where((s) => s.p2Games > s.p1Games).length;

  int get totalPointsPlayed => p1Stats.pointsWon + p2Stats.pointsWon;

  String pointLabel(PlayerSide side) {
    final pts = side == PlayerSide.player1 ? currentP1Points : currentP2Points;
    if (isInTiebreak || isInSuperTiebreak) {
      return '$pts';
    }
    return switch (pts) {
      0 => '0',
      1 => '15',
      2 => '30',
      3 => '40',
      _ => 'AD',
    };
  }

  String formattedSetsLine() {
    if (completedSets.isEmpty) {
      if (isInSuperTiebreak) {
        return '[$currentP1Points-$currentP2Points]';
      }
      return '$currentP1Games-$currentP2Games';
    }
    return completedSets.map((s) => s.formatted()).join('  ');
  }

  MatchSnapshot copyWith({
    List<SetScore>? completedSets,
    int? currentP1Games,
    int? currentP2Games,
    int? currentP1Points,
    int? currentP2Points,
    bool? isInTiebreak,
    bool? isInSuperTiebreak,
    int? activeTiebreakTarget,
    PlayerSide? currentServer,
    PlayerSide? tiebreakInitialServer,
    bool? isSecondServe,
    bool? isMatchOver,
    PlayerSide? winner,
    bool clearWinner = false,
    bool? changeEndsNow,
    PlayerStats? p1Stats,
    PlayerStats? p2Stats,
    PointTag? lastPointTag,
    PlayerSide? lastPointWinner,
    bool clearLastPointWinner = false,
  }) {
    return MatchSnapshot(
      completedSets: completedSets ?? this.completedSets,
      currentP1Games: currentP1Games ?? this.currentP1Games,
      currentP2Games: currentP2Games ?? this.currentP2Games,
      currentP1Points: currentP1Points ?? this.currentP1Points,
      currentP2Points: currentP2Points ?? this.currentP2Points,
      isInTiebreak: isInTiebreak ?? this.isInTiebreak,
      isInSuperTiebreak: isInSuperTiebreak ?? this.isInSuperTiebreak,
      activeTiebreakTarget: activeTiebreakTarget ?? this.activeTiebreakTarget,
      currentServer: currentServer ?? this.currentServer,
      tiebreakInitialServer:
          tiebreakInitialServer ?? this.tiebreakInitialServer,
      isSecondServe: isSecondServe ?? this.isSecondServe,
      isMatchOver: isMatchOver ?? this.isMatchOver,
      winner: clearWinner ? null : (winner ?? this.winner),
      changeEndsNow: changeEndsNow ?? this.changeEndsNow,
      p1Stats: p1Stats ?? this.p1Stats,
      p2Stats: p2Stats ?? this.p2Stats,
      lastPointTag: lastPointTag ?? this.lastPointTag,
      lastPointWinner: clearLastPointWinner
          ? null
          : (lastPointWinner ?? this.lastPointWinner),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completedSets': completedSets.map((s) => s.toJson()).toList(),
      'currentP1Games': currentP1Games,
      'currentP2Games': currentP2Games,
      'currentP1Points': currentP1Points,
      'currentP2Points': currentP2Points,
      'isInTiebreak': isInTiebreak,
      'isInSuperTiebreak': isInSuperTiebreak,
      'activeTiebreakTarget': activeTiebreakTarget,
      'currentServer': currentServer.name,
      'tiebreakInitialServer': tiebreakInitialServer.name,
      'isSecondServe': isSecondServe,
      'isMatchOver': isMatchOver,
      'winner': winner?.name,
      'changeEndsNow': changeEndsNow,
      'p1Stats': p1Stats.toJson(),
      'p2Stats': p2Stats.toJson(),
      'lastPointTag': lastPointTag.name,
      'lastPointWinner': lastPointWinner?.name,
    };
  }

  factory MatchSnapshot.fromJson(Map<String, dynamic> json) {
    final rawSets = (json['completedSets'] as List<dynamic>?) ?? const [];
    return MatchSnapshot(
      completedSets: rawSets
          .map((e) => SetScore.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      currentP1Games: (json['currentP1Games'] as int?) ?? 0,
      currentP2Games: (json['currentP2Games'] as int?) ?? 0,
      currentP1Points: (json['currentP1Points'] as int?) ?? 0,
      currentP2Points: (json['currentP2Points'] as int?) ?? 0,
      isInTiebreak: (json['isInTiebreak'] as bool?) ?? false,
      isInSuperTiebreak: (json['isInSuperTiebreak'] as bool?) ?? false,
      activeTiebreakTarget: (json['activeTiebreakTarget'] as int?) ?? 7,
      currentServer: PlayerSide.values.firstWhere(
        (e) => e.name == json['currentServer'],
        orElse: () => PlayerSide.player1,
      ),
      tiebreakInitialServer: PlayerSide.values.firstWhere(
        (e) => e.name == json['tiebreakInitialServer'],
        orElse: () => PlayerSide.player1,
      ),
      isSecondServe: (json['isSecondServe'] as bool?) ?? false,
      isMatchOver: (json['isMatchOver'] as bool?) ?? false,
      winner: json['winner'] == null
          ? null
          : PlayerSide.values.firstWhere(
              (e) => e.name == json['winner'],
              orElse: () => PlayerSide.player1,
            ),
      changeEndsNow: (json['changeEndsNow'] as bool?) ?? false,
      p1Stats: json['p1Stats'] is Map
          ? PlayerStats.fromJson(
              Map<String, dynamic>.from(json['p1Stats'] as Map),
            )
          : const PlayerStats(),
      p2Stats: json['p2Stats'] is Map
          ? PlayerStats.fromJson(
              Map<String, dynamic>.from(json['p2Stats'] as Map),
            )
          : const PlayerStats(),
      lastPointTag: PointTag.values.firstWhere(
        (e) => e.name == json['lastPointTag'],
        orElse: () => PointTag.none,
      ),
      lastPointWinner: json['lastPointWinner'] == null
          ? null
          : PlayerSide.values.firstWhere(
              (e) => e.name == json['lastPointWinner'],
              orElse: () => PlayerSide.player1,
            ),
    );
  }
}

class ActiveMatchSession {
  const ActiveMatchSession({
    required this.id,
    required this.config,
    required this.historyStack,
    this.redoStack = const [],
    required this.startedAt,
    this.elapsedSeconds = 0,
  });

  final String id;
  final MatchConfig config;
  final List<MatchSnapshot> historyStack;
  final List<MatchSnapshot> redoStack;
  final DateTime startedAt;
  final int elapsedSeconds;

  MatchSnapshot get current => historyStack.last;

  bool get canUndo => historyStack.length > 1;
  bool get canRedo => redoStack.isNotEmpty;

  ActiveMatchSession copyWith({
    String? id,
    MatchConfig? config,
    List<MatchSnapshot>? historyStack,
    List<MatchSnapshot>? redoStack,
    DateTime? startedAt,
    int? elapsedSeconds,
  }) {
    return ActiveMatchSession(
      id: id ?? this.id,
      config: config ?? this.config,
      historyStack: historyStack ?? this.historyStack,
      redoStack: redoStack ?? this.redoStack,
      startedAt: startedAt ?? this.startedAt,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }

  Map<String, dynamic> toJson() {
    // Keep up to the last 250 undo snapshots so SharedPreferences remains compact.
    final trimmedHistory = historyStack.length > 250
        ? historyStack.sublist(historyStack.length - 250)
        : historyStack;
    return {
      'id': id,
      'config': config.toJson(),
      'historyStack': trimmedHistory.map((s) => s.toJson()).toList(),
      'startedAt': startedAt.toIso8601String(),
      'elapsedSeconds': elapsedSeconds,
    };
  }

  factory ActiveMatchSession.fromJson(Map<String, dynamic> json) {
    final rawStack = (json['historyStack'] as List<dynamic>?) ?? const [];
    final parsedStack = rawStack
        .map((e) => MatchSnapshot.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return ActiveMatchSession(
      id: (json['id'] as String?) ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      config: MatchConfig.fromJson(
        Map<String, dynamic>.from(json['config'] as Map),
      ),
      historyStack: parsedStack.isEmpty ? const [MatchSnapshot()] : parsedStack,
      startedAt: DateTime.tryParse((json['startedAt'] as String?) ?? '') ??
          DateTime.now(),
      elapsedSeconds: (json['elapsedSeconds'] as int?) ?? 0,
    );
  }
}

class CompletedMatch {
  const CompletedMatch({
    required this.id,
    required this.config,
    required this.startedAt,
    required this.finishedAt,
    required this.durationSeconds,
    required this.finalSnapshot,
  });

  final String id;
  final MatchConfig config;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int durationSeconds;
  final MatchSnapshot finalSnapshot;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'config': config.toJson(),
      'startedAt': startedAt.toIso8601String(),
      'finishedAt': finishedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'finalSnapshot': finalSnapshot.toJson(),
    };
  }

  factory CompletedMatch.fromJson(Map<String, dynamic> json) {
    return CompletedMatch(
      id: (json['id'] as String?) ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      config: MatchConfig.fromJson(
        Map<String, dynamic>.from(json['config'] as Map),
      ),
      startedAt: DateTime.tryParse((json['startedAt'] as String?) ?? '') ??
          DateTime.now(),
      finishedAt: DateTime.tryParse((json['finishedAt'] as String?) ?? '') ??
          DateTime.now(),
      durationSeconds: (json['durationSeconds'] as int?) ?? 0,
      finalSnapshot: MatchSnapshot.fromJson(
        Map<String, dynamic>.from(json['finalSnapshot'] as Map),
      ),
    );
  }
}

class AppSettings {
  const AppSettings({
    this.languageCode = 'en',
    this.hapticsEnabled = true,
    this.defaultTrackStats = false,
    this.voiceEnabled = false,
  });

  final String languageCode;
  final bool hapticsEnabled;
  final bool defaultTrackStats;
  final bool voiceEnabled;

  bool get isArabic => languageCode == 'ar';

  AppSettings copyWith({
    String? languageCode,
    bool? hapticsEnabled,
    bool? defaultTrackStats,
    bool? voiceEnabled,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      defaultTrackStats: defaultTrackStats ?? this.defaultTrackStats,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'languageCode': languageCode,
      'hapticsEnabled': hapticsEnabled,
      'defaultTrackStats': defaultTrackStats,
      'voiceEnabled': voiceEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      languageCode: (json['languageCode'] as String?) ?? 'en',
      hapticsEnabled: (json['hapticsEnabled'] as bool?) ?? true,
      defaultTrackStats: (json['defaultTrackStats'] as bool?) ?? false,
      voiceEnabled: (json['voiceEnabled'] as bool?) ?? false,
    );
  }
}
