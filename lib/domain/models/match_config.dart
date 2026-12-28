import 'tennis_models.dart';

enum MatchMode { singles, doubles }

enum DeuceRule { decidingPoint, advantage }

enum FinalSetFormat { superTiebreak, regularSet, tiebreak7 }

enum MatchPreset {
  clubSuperTiebreak,
  superTiebreakOnly,
  quickOneSet,
  fast4,
  classicBestOf3,
  proSet9,
  custom,
}

class MatchConfig {
  const MatchConfig({
    required this.player1Name,
    required this.player2Name,
    this.mode = MatchMode.singles,
    this.bestOfSets = 3,
    this.superTiebreakOnly = false,
    this.gamesPerSet = 6,
    this.tiebreakAt = 6,
    this.tiebreakTarget = 7,
    this.deuceRule = DeuceRule.decidingPoint,
    this.finalSetFormat = FinalSetFormat.superTiebreak,
    this.superTiebreakTarget = 10,
    this.initialServer = PlayerSide.player1,
    this.trackStats = false,
    this.preset = MatchPreset.clubSuperTiebreak,
  });

  final String player1Name;
  final String player2Name;
  final MatchMode mode;
  final int bestOfSets;
  final bool superTiebreakOnly;
  final int gamesPerSet;
  final int tiebreakAt;
  final int tiebreakTarget;
  final DeuceRule deuceRule;
  final FinalSetFormat finalSetFormat;
  final int superTiebreakTarget;
  final PlayerSide initialServer;
  final bool trackStats;
  final MatchPreset preset;

  int get setsToWin => superTiebreakOnly ? 1 : (bestOfSets ~/ 2) + 1;

  bool get hasTiebreak => tiebreakAt > 0 && tiebreakTarget > 0;

  factory MatchConfig.defaultSetup({
    String player1Name = 'Player 1',
    String player2Name = 'Player 2',
  }) {
    return MatchConfig(
      player1Name: player1Name,
      player2Name: player2Name,
      mode: MatchMode.singles,
      bestOfSets: 1,
      superTiebreakOnly: false,
      gamesPerSet: 6,
      tiebreakAt: 6,
      tiebreakTarget: 7,
      deuceRule: DeuceRule.advantage,
      finalSetFormat: FinalSetFormat.superTiebreak,
      superTiebreakTarget: 10,
      initialServer: PlayerSide.player1,
      trackStats: false,
      preset: MatchPreset.custom,
    );
  }

  factory MatchConfig.fromPreset(
    MatchPreset preset, {
    String player1Name = 'Player 1',
    String player2Name = 'Player 2',
    MatchMode mode = MatchMode.singles,
    PlayerSide initialServer = PlayerSide.player1,
    bool trackStats = false,
  }) {
    switch (preset) {
      case MatchPreset.clubSuperTiebreak:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 3,
          superTiebreakOnly: false,
          gamesPerSet: 6,
          tiebreakAt: 6,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.decidingPoint,
          finalSetFormat: FinalSetFormat.superTiebreak,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.superTiebreakOnly:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 1,
          superTiebreakOnly: true,
          gamesPerSet: 6,
          tiebreakAt: 6,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.decidingPoint,
          finalSetFormat: FinalSetFormat.superTiebreak,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.quickOneSet:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 1,
          superTiebreakOnly: false,
          gamesPerSet: 6,
          tiebreakAt: 6,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.decidingPoint,
          finalSetFormat: FinalSetFormat.regularSet,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.fast4:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 3,
          superTiebreakOnly: false,
          gamesPerSet: 4,
          tiebreakAt: 3,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.decidingPoint,
          finalSetFormat: FinalSetFormat.superTiebreak,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.classicBestOf3:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 3,
          superTiebreakOnly: false,
          gamesPerSet: 6,
          tiebreakAt: 6,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.advantage,
          finalSetFormat: FinalSetFormat.regularSet,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.proSet9:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          bestOfSets: 1,
          superTiebreakOnly: false,
          gamesPerSet: 9,
          tiebreakAt: 8,
          tiebreakTarget: 7,
          deuceRule: DeuceRule.decidingPoint,
          finalSetFormat: FinalSetFormat.regularSet,
          superTiebreakTarget: 10,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: preset,
        );
      case MatchPreset.custom:
        return MatchConfig(
          player1Name: player1Name,
          player2Name: player2Name,
          mode: mode,
          initialServer: initialServer,
          trackStats: trackStats,
          preset: MatchPreset.custom,
        );
    }
  }

  MatchConfig copyWith({
    String? player1Name,
    String? player2Name,
    MatchMode? mode,
    int? bestOfSets,
    bool? superTiebreakOnly,
    int? gamesPerSet,
    int? tiebreakAt,
    int? tiebreakTarget,
    DeuceRule? deuceRule,
    FinalSetFormat? finalSetFormat,
    int? superTiebreakTarget,
    PlayerSide? initialServer,
    bool? trackStats,
    MatchPreset? preset,
  }) {
    return MatchConfig(
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      mode: mode ?? this.mode,
      bestOfSets: bestOfSets ?? this.bestOfSets,
      superTiebreakOnly: superTiebreakOnly ?? this.superTiebreakOnly,
      gamesPerSet: gamesPerSet ?? this.gamesPerSet,
      tiebreakAt: tiebreakAt ?? this.tiebreakAt,
      tiebreakTarget: tiebreakTarget ?? this.tiebreakTarget,
      deuceRule: deuceRule ?? this.deuceRule,
      finalSetFormat: finalSetFormat ?? this.finalSetFormat,
      superTiebreakTarget: superTiebreakTarget ?? this.superTiebreakTarget,
      initialServer: initialServer ?? this.initialServer,
      trackStats: trackStats ?? this.trackStats,
      preset: preset ?? this.preset,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'player1Name': player1Name,
      'player2Name': player2Name,
      'mode': mode.name,
      'bestOfSets': bestOfSets,
      'superTiebreakOnly': superTiebreakOnly,
      'gamesPerSet': gamesPerSet,
      'tiebreakAt': tiebreakAt,
      'tiebreakTarget': tiebreakTarget,
      'deuceRule': deuceRule.name,
      'finalSetFormat': finalSetFormat.name,
      'superTiebreakTarget': superTiebreakTarget,
      'initialServer': initialServer.name,
      'trackStats': trackStats,
      'preset': preset.name,
    };
  }

  factory MatchConfig.fromJson(Map<String, dynamic> json) {
    return MatchConfig(
      player1Name: (json['player1Name'] as String?) ?? 'Player 1',
      player2Name: (json['player2Name'] as String?) ?? 'Player 2',
      mode: MatchMode.values.firstWhere(
        (e) => e.name == json['mode'],
        orElse: () => MatchMode.singles,
      ),
      bestOfSets: (json['bestOfSets'] as int?) ?? 3,
      superTiebreakOnly: (json['superTiebreakOnly'] as bool?) ?? false,
      gamesPerSet: (json['gamesPerSet'] as int?) ?? 6,
      tiebreakAt: (json['tiebreakAt'] as int?) ?? 6,
      tiebreakTarget: (json['tiebreakTarget'] as int?) ?? 7,
      deuceRule: DeuceRule.values.firstWhere(
        (e) => e.name == json['deuceRule'],
        orElse: () => DeuceRule.decidingPoint,
      ),
      finalSetFormat: FinalSetFormat.values.firstWhere(
        (e) => e.name == json['finalSetFormat'],
        orElse: () => FinalSetFormat.superTiebreak,
      ),
      superTiebreakTarget: (json['superTiebreakTarget'] as int?) ?? 10,
      initialServer: PlayerSide.values.firstWhere(
        (e) => e.name == json['initialServer'],
        orElse: () => PlayerSide.player1,
      ),
      trackStats: (json['trackStats'] as bool?) ?? false,
      preset: MatchPreset.values.firstWhere(
        (e) => e.name == json['preset'],
        orElse: () => MatchPreset.custom,
      ),
    );
  }
}
