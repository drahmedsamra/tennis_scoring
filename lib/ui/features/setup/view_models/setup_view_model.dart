import 'package:flutter/foundation.dart';

import '../../../../domain/models/match_config.dart';
import '../../../../domain/models/tennis_models.dart';

class SetupViewModel extends ChangeNotifier {
  SetupViewModel({MatchConfig? initialConfig})
      : _config = initialConfig ?? MatchConfig.defaultSetup();

  MatchConfig _config;
  MatchConfig get config => _config;

  void selectPreset(MatchPreset preset) {
    _config = MatchConfig.fromPreset(
      preset,
      player1Name: _config.player1Name,
      player2Name: _config.player2Name,
      mode: _config.mode,
      initialServer: _config.initialServer,
      trackStats: _config.trackStats,
    );
    notifyListeners();
  }

  void setPlayer1Name(String value) {
    _config = _config.copyWith(player1Name: value);
  }

  void setPlayer2Name(String value) {
    _config = _config.copyWith(player2Name: value);
  }

  void swapPlayers() {
    _config = _config.copyWith(
      player1Name: _config.player2Name,
      player2Name: _config.player1Name,
      initialServer: _config.initialServer.other,
    );
    notifyListeners();
  }

  void setMode(MatchMode mode) {
    _config = _config.copyWith(mode: mode);
    notifyListeners();
  }

  void setInitialServer(PlayerSide server) {
    _config = _config.copyWith(initialServer: server);
    notifyListeners();
  }

  void setSetsFormat({required int bestOfSets, required bool superTiebreakOnly}) {
    _config = _config.copyWith(
      bestOfSets: bestOfSets,
      superTiebreakOnly: superTiebreakOnly,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setGamesPerSet(int games) {
    final defaultTbAt = switch (games) {
      4 => 3,
      9 => 8,
      _ => 6,
    };
    _config = _config.copyWith(
      gamesPerSet: games,
      tiebreakAt: _config.hasTiebreak ? defaultTbAt : 0,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setDeuceRule(DeuceRule rule) {
    _config = _config.copyWith(
      deuceRule: rule,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setTiebreakTarget(int target) {
    final defaultTbAt = switch (_config.gamesPerSet) {
      4 => 3,
      9 => 8,
      _ => 6,
    };
    final tbAt = target == 0
        ? 0
        : (_config.tiebreakAt > 0 ? _config.tiebreakAt : defaultTbAt);
    _config = _config.copyWith(
      tiebreakTarget: target,
      tiebreakAt: tbAt,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setTiebreakAt(int gamesScore) {
    _config = _config.copyWith(
      tiebreakAt: gamesScore,
      tiebreakTarget: _config.tiebreakTarget == 0 ? 7 : _config.tiebreakTarget,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setFinalSetFormat(FinalSetFormat format) {
    _config = _config.copyWith(
      finalSetFormat: format,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setSuperTiebreakTarget(int target) {
    _config = _config.copyWith(
      superTiebreakTarget: target,
      preset: MatchPreset.custom,
    );
    notifyListeners();
  }

  void setTrackStats(bool enabled) {
    _config = _config.copyWith(trackStats: enabled);
    notifyListeners();
  }
}
