import '../models/match_config.dart';
import '../models/tennis_models.dart';

/// Pure, immutable tennis scoring state machine supporting:
/// - Singles & Doubles
/// - Best of 1 / 3 / 5 sets
/// - Standalone Super Tie-break (10 pts)
/// - Final-set Super Tie-break (10 pts), 7-pt Tie-break, or Full Set
/// - Deciding Point (No-Ad at 40-40) and Classic Advantage (Ad)
/// - Standard 6-game sets, Fast4 (4 games, TB at 3-3), and Pro Set (8 games)
/// - Automatic server rotation (games & tie-breaks) and Change Ends alerts
/// - Break point, Set point, Match point, and Deciding point detection
class TennisScoringEngine {
  const TennisScoringEngine();

  MatchSnapshot createInitialState(MatchConfig config) {
    if (config.superTiebreakOnly) {
      return MatchSnapshot(
        isInTiebreak: true,
        isInSuperTiebreak: true,
        activeTiebreakTarget: config.superTiebreakTarget,
        currentServer: config.initialServer,
        tiebreakInitialServer: config.initialServer,
      );
    }
    return MatchSnapshot(
      isInTiebreak: false,
      isInSuperTiebreak: false,
      activeTiebreakTarget: config.tiebreakTarget,
      currentServer: config.initialServer,
      tiebreakInitialServer: config.initialServer,
    );
  }

  /// Records a serve fault:
  /// - On 1st serve: transitions to 2nd serve (undoable).
  /// - On 2nd serve: awards a Double Fault point to the receiver.
  MatchSnapshot recordFault({
    required MatchSnapshot state,
    required MatchConfig config,
  }) {
    if (state.isMatchOver) return state;
    if (!state.isSecondServe) {
      return state.copyWith(
        isSecondServe: true,
        changeEndsNow: false,
        lastPointTag: PointTag.fault,
        clearLastPointWinner: true,
      );
    }
    return scorePoint(
      state: state,
      config: config,
      pointWinner: state.currentServer.other,
      tag: PointTag.doubleFault,
    );
  }

  MatchSnapshot scorePoint({
    required MatchSnapshot state,
    required MatchConfig config,
    required PlayerSide pointWinner,
    PointTag tag = PointTag.none,
  }) {
    if (state.isMatchOver) return state;

    final isBreakPointOpportunity = !state.isInTiebreak &&
        _wouldWinCurrentGame(
          state: state,
          config: config,
          side: state.currentServer.other,
        );

    var p1Stats = state.p1Stats;
    var p2Stats = state.p2Stats;

    if (pointWinner == PlayerSide.player1) {
      p1Stats = p1Stats.copyWith(pointsWon: p1Stats.pointsWon + 1);
    } else {
      p2Stats = p2Stats.copyWith(pointsWon: p2Stats.pointsWon + 1);
    }

    // Track 1st serve percentage for the active server.
    final firstServeWentIn = !state.isSecondServe && tag != PointTag.doubleFault;
    if (state.currentServer == PlayerSide.player1) {
      p1Stats = p1Stats.copyWith(
        servePointsTotal: p1Stats.servePointsTotal + 1,
        firstServesIn: p1Stats.firstServesIn + (firstServeWentIn ? 1 : 0),
      );
    } else {
      p2Stats = p2Stats.copyWith(
        servePointsTotal: p2Stats.servePointsTotal + 1,
        firstServesIn: p2Stats.firstServesIn + (firstServeWentIn ? 1 : 0),
      );
    }

    // Apply tagged point statistics accurately.
    switch (tag) {
      case PointTag.ace:
        if (state.currentServer == PlayerSide.player1) {
          p1Stats = p1Stats.copyWith(aces: p1Stats.aces + 1);
        } else {
          p2Stats = p2Stats.copyWith(aces: p2Stats.aces + 1);
        }
      case PointTag.doubleFault:
        if (state.currentServer == PlayerSide.player1) {
          p1Stats = p1Stats.copyWith(doubleFaults: p1Stats.doubleFaults + 1);
        } else {
          p2Stats = p2Stats.copyWith(doubleFaults: p2Stats.doubleFaults + 1);
        }
      case PointTag.winner:
        if (pointWinner == PlayerSide.player1) {
          p1Stats = p1Stats.copyWith(winners: p1Stats.winners + 1);
        } else {
          p2Stats = p2Stats.copyWith(winners: p2Stats.winners + 1);
        }
      case PointTag.unforcedError:
        // The player who lost the point committed the unforced error.
        if (pointWinner == PlayerSide.player1) {
          p2Stats = p2Stats.copyWith(
            unforcedErrors: p2Stats.unforcedErrors + 1,
          );
        } else {
          p1Stats = p1Stats.copyWith(
            unforcedErrors: p1Stats.unforcedErrors + 1,
          );
        }
      case PointTag.fault:
      case PointTag.none:
        break;
    }

    // Track break point opportunities & conversions.
    if (isBreakPointOpportunity) {
      final receiver = state.currentServer.other;
      final converted = pointWinner == receiver;
      if (receiver == PlayerSide.player1) {
        p1Stats = p1Stats.copyWith(
          breakPointsTotal: p1Stats.breakPointsTotal + 1,
          breakPointsWon: p1Stats.breakPointsWon + (converted ? 1 : 0),
        );
      } else {
        p2Stats = p2Stats.copyWith(
          breakPointsTotal: p2Stats.breakPointsTotal + 1,
          breakPointsWon: p2Stats.breakPointsWon + (converted ? 1 : 0),
        );
      }
    }

    if (state.isInTiebreak) {
      return _scoreTiebreakPoint(
        state: state,
        config: config,
        pointWinner: pointWinner,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        tag: tag,
      );
    }

    return _scoreRegularGamePoint(
      state: state,
      config: config,
      pointWinner: pointWinner,
      p1Stats: p1Stats,
      p2Stats: p2Stats,
      tag: tag,
    );
  }

  /// Manually toggles the current server (useful if players forgot who served
  /// first before starting).
  MatchSnapshot toggleServer(MatchSnapshot state) {
    if (state.isMatchOver) return state;
    final toggled = state.currentServer.other;
    return state.copyWith(
      currentServer: toggled,
      tiebreakInitialServer: state.isInTiebreak &&
              state.currentP1Points == 0 &&
              state.currentP2Points == 0
          ? toggled
          : state.tiebreakInitialServer,
    );
  }

  /// Computes live priority-ordered court callouts (Match Point, Set Point,
  /// Deciding Point, Break Point, Super Tie-break, Tie-break, Deuce).
  List<MatchCallout> detectCallouts({
    required MatchSnapshot state,
    required MatchConfig config,
  }) {
    if (state.isMatchOver) return const [];

    final callouts = <MatchCallout>[];

    // Check Match Point and Set Point by pure one-step simulation.
    for (final side in PlayerSide.values) {
      final next = scorePoint(state: state, config: config, pointWinner: side);
      if (next.isMatchOver && next.winner == side) {
        callouts.add(MatchCallout(type: CalloutType.matchPoint, side: side));
      } else if (next.completedSets.length > state.completedSets.length) {
        callouts.add(MatchCallout(type: CalloutType.setPoint, side: side));
      }
    }

    if (!state.isInTiebreak &&
        state.currentP1Points == 3 &&
        state.currentP2Points == 3) {
      if (config.deuceRule == DeuceRule.decidingPoint) {
        callouts.add(const MatchCallout(type: CalloutType.decidingPoint));
      } else {
        callouts.add(const MatchCallout(type: CalloutType.deuce));
      }
    }

    // Break point: receiver is one point away from winning the current regular game.
    if (!state.isInTiebreak) {
      final receiver = state.currentServer.other;
      if (_wouldWinCurrentGame(state: state, config: config, side: receiver)) {
        callouts.add(
          MatchCallout(type: CalloutType.breakPoint, side: receiver),
        );
      }
    }

    if (state.isInSuperTiebreak) {
      callouts.add(const MatchCallout(type: CalloutType.superTiebreak));
    } else if (state.isInTiebreak) {
      callouts.add(const MatchCallout(type: CalloutType.tiebreak));
    }

    return callouts;
  }

  bool _wouldWinCurrentGame({
    required MatchSnapshot state,
    required MatchConfig config,
    required PlayerSide side,
  }) {
    if (state.isInTiebreak || state.isMatchOver) return false;
    final wPts = side == PlayerSide.player1
        ? state.currentP1Points
        : state.currentP2Points;
    final lPts = side == PlayerSide.player1
        ? state.currentP2Points
        : state.currentP1Points;

    if (config.deuceRule == DeuceRule.decidingPoint) {
      return wPts == 3;
    }
    return (wPts == 3 && lPts < 3) || wPts == 4;
  }

  MatchSnapshot _scoreRegularGamePoint({
    required MatchSnapshot state,
    required MatchConfig config,
    required PlayerSide pointWinner,
    required PlayerStats p1Stats,
    required PlayerStats p2Stats,
    required PointTag tag,
  }) {
    var p1Pts = state.currentP1Points;
    var p2Pts = state.currentP2Points;

    final winnerPts = pointWinner == PlayerSide.player1 ? p1Pts : p2Pts;
    final loserPts = pointWinner == PlayerSide.player1 ? p2Pts : p1Pts;

    final bool gameWon;
    if (config.deuceRule == DeuceRule.decidingPoint) {
      gameWon = winnerPts == 3;
      if (!gameWon) {
        if (pointWinner == PlayerSide.player1) {
          p1Pts += 1;
        } else {
          p2Pts += 1;
        }
      }
    } else {
      if ((winnerPts == 3 && loserPts < 3) || winnerPts == 4) {
        gameWon = true;
      } else if (winnerPts == 3 && loserPts == 4) {
        // Opponent had Advantage -> return to Deuce (3-3).
        gameWon = false;
        p1Pts = 3;
        p2Pts = 3;
      } else {
        gameWon = false;
        if (pointWinner == PlayerSide.player1) {
          p1Pts += 1;
        } else {
          p2Pts += 1;
        }
      }
    }

    if (!gameWon) {
      return state.copyWith(
        currentP1Points: p1Pts,
        currentP2Points: p2Pts,
        isSecondServe: false,
        changeEndsNow: false,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        lastPointTag: tag,
        lastPointWinner: pointWinner,
      );
    }

    // Game won! Update service game statistics.
    final heldServe = pointWinner == state.currentServer;
    if (state.currentServer == PlayerSide.player1) {
      p1Stats = p1Stats.copyWith(
        serviceGamesTotal: p1Stats.serviceGamesTotal + 1,
        serviceGamesWon: p1Stats.serviceGamesWon + (heldServe ? 1 : 0),
      );
    } else {
      p2Stats = p2Stats.copyWith(
        serviceGamesTotal: p2Stats.serviceGamesTotal + 1,
        serviceGamesWon: p2Stats.serviceGamesWon + (heldServe ? 1 : 0),
      );
    }

    final newP1Games =
        state.currentP1Games + (pointWinner == PlayerSide.player1 ? 1 : 0);
    final newP2Games =
        state.currentP2Games + (pointWinner == PlayerSide.player2 ? 1 : 0);
    final nextServer = state.currentServer.other;
    final totalGames = newP1Games + newP2Games;

    // 1) Check if tie-break is triggered (e.g. 6-6, 3-3 in Fast4, 8-8 in Pro Set).
    if (config.hasTiebreak &&
        newP1Games == config.tiebreakAt &&
        newP2Games == config.tiebreakAt) {
      return state.copyWith(
        currentP1Games: newP1Games,
        currentP2Games: newP2Games,
        currentP1Points: 0,
        currentP2Points: 0,
        isInTiebreak: true,
        isInSuperTiebreak: false,
        activeTiebreakTarget: config.tiebreakTarget,
        currentServer: nextServer,
        tiebreakInitialServer: nextServer,
        isSecondServe: false,
        changeEndsNow: totalGames.isOdd,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        lastPointTag: tag,
        lastPointWinner: pointWinner,
      );
    }

    // 2) Check if set is won by games margin (win by 2, at least gamesPerSet).
    final winnerGames =
        pointWinner == PlayerSide.player1 ? newP1Games : newP2Games;
    final loserGames =
        pointWinner == PlayerSide.player1 ? newP2Games : newP1Games;

    if (winnerGames >= config.gamesPerSet && (winnerGames - loserGames) >= 2) {
      final completedSet = SetScore(p1Games: newP1Games, p2Games: newP2Games);
      return _completeSet(
        state: state,
        config: config,
        completedSet: completedSet,
        nextSetServer: nextServer,
        changeEndsAfterSet: totalGames.isOdd,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        tag: tag,
        pointWinner: pointWinner,
      );
    }

    // 3) Continue current set with reset game points and swapped server.
    return state.copyWith(
      currentP1Games: newP1Games,
      currentP2Games: newP2Games,
      currentP1Points: 0,
      currentP2Points: 0,
      currentServer: nextServer,
      isSecondServe: false,
      changeEndsNow: totalGames.isOdd,
      p1Stats: p1Stats,
      p2Stats: p2Stats,
      lastPointTag: tag,
      lastPointWinner: pointWinner,
    );
  }

  MatchSnapshot _scoreTiebreakPoint({
    required MatchSnapshot state,
    required MatchConfig config,
    required PlayerSide pointWinner,
    required PlayerStats p1Stats,
    required PlayerStats p2Stats,
    required PointTag tag,
  }) {
    final newP1Pts =
        state.currentP1Points + (pointWinner == PlayerSide.player1 ? 1 : 0);
    final newP2Pts =
        state.currentP2Points + (pointWinner == PlayerSide.player2 ? 1 : 0);

    final winnerPts = pointWinner == PlayerSide.player1 ? newP1Pts : newP2Pts;
    final loserPts = pointWinner == PlayerSide.player1 ? newP2Pts : newP1Pts;
    final target = state.activeTiebreakTarget;

    if (winnerPts >= target && (winnerPts - loserPts) >= 2) {
      final SetScore completedSet;
      if (state.isInSuperTiebreak) {
        completedSet = SetScore(
          p1Games: newP1Pts,
          p2Games: newP2Pts,
          p1TiebreakPoints: newP1Pts,
          p2TiebreakPoints: newP2Pts,
          isSuperTiebreak: true,
        );
      } else {
        final finalP1Games =
            state.currentP1Games + (pointWinner == PlayerSide.player1 ? 1 : 0);
        final finalP2Games =
            state.currentP2Games + (pointWinner == PlayerSide.player2 ? 1 : 0);
        completedSet = SetScore(
          p1Games: finalP1Games,
          p2Games: finalP2Games,
          p1TiebreakPoints: newP1Pts,
          p2TiebreakPoints: newP2Pts,
          isSuperTiebreak: false,
        );
      }

      // Official ITF rule: player who received first point of tie-break serves
      // first in the following set, and players change ends after a tie-break set.
      return _completeSet(
        state: state,
        config: config,
        completedSet: completedSet,
        nextSetServer: state.tiebreakInitialServer.other,
        changeEndsAfterSet: true,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        tag: tag,
        pointWinner: pointWinner,
      );
    }

    // Tie-break continues: serve switches after point 1, 3, 5, 7, ...
    final totalTbPts = newP1Pts + newP2Pts;
    final nextServer = ((totalTbPts + 1) ~/ 2).isOdd
        ? state.tiebreakInitialServer.other
        : state.tiebreakInitialServer;

    return state.copyWith(
      currentP1Points: newP1Pts,
      currentP2Points: newP2Pts,
      currentServer: nextServer,
      isSecondServe: false,
      changeEndsNow: totalTbPts > 0 && totalTbPts % 6 == 0,
      p1Stats: p1Stats,
      p2Stats: p2Stats,
      lastPointTag: tag,
      lastPointWinner: pointWinner,
    );
  }

  MatchSnapshot _completeSet({
    required MatchSnapshot state,
    required MatchConfig config,
    required SetScore completedSet,
    required PlayerSide nextSetServer,
    required bool changeEndsAfterSet,
    required PlayerStats p1Stats,
    required PlayerStats p2Stats,
    required PointTag tag,
    required PlayerSide pointWinner,
  }) {
    final updatedSets = [...state.completedSets, completedSet];
    final p1Sets = updatedSets.where((s) => s.p1Games > s.p2Games).length;
    final p2Sets = updatedSets.where((s) => s.p2Games > s.p1Games).length;

    if (p1Sets >= config.setsToWin || p2Sets >= config.setsToWin) {
      final matchWinner =
          p1Sets >= config.setsToWin ? PlayerSide.player1 : PlayerSide.player2;
      return state.copyWith(
        completedSets: updatedSets,
        currentP1Games: 0,
        currentP2Games: 0,
        currentP1Points: 0,
        currentP2Points: 0,
        isInTiebreak: false,
        isInSuperTiebreak: false,
        isSecondServe: false,
        isMatchOver: true,
        winner: matchWinner,
        changeEndsNow: false,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        lastPointTag: tag,
        lastPointWinner: pointWinner,
      );
    }

    // Check whether the upcoming set is the deciding final set.
    final isDecidingFinalSet = config.bestOfSets > 1 &&
        p1Sets == config.setsToWin - 1 &&
        p2Sets == config.setsToWin - 1;

    if (isDecidingFinalSet &&
        (config.finalSetFormat == FinalSetFormat.superTiebreak ||
            config.finalSetFormat == FinalSetFormat.tiebreak7)) {
      final tbTarget = config.finalSetFormat == FinalSetFormat.superTiebreak
          ? config.superTiebreakTarget
          : 7;
      return state.copyWith(
        completedSets: updatedSets,
        currentP1Games: 0,
        currentP2Games: 0,
        currentP1Points: 0,
        currentP2Points: 0,
        isInTiebreak: true,
        isInSuperTiebreak: true,
        activeTiebreakTarget: tbTarget,
        currentServer: nextSetServer,
        tiebreakInitialServer: nextSetServer,
        isSecondServe: false,
        changeEndsNow: changeEndsAfterSet,
        p1Stats: p1Stats,
        p2Stats: p2Stats,
        lastPointTag: tag,
        lastPointWinner: pointWinner,
      );
    }

    return state.copyWith(
      completedSets: updatedSets,
      currentP1Games: 0,
      currentP2Games: 0,
      currentP1Points: 0,
      currentP2Points: 0,
      isInTiebreak: false,
      isInSuperTiebreak: false,
      activeTiebreakTarget: config.tiebreakTarget,
      currentServer: nextSetServer,
      tiebreakInitialServer: nextSetServer,
      isSecondServe: false,
      changeEndsNow: changeEndsAfterSet,
      p1Stats: p1Stats,
      p2Stats: p2Stats,
      lastPointTag: tag,
      lastPointWinner: pointWinner,
    );
  }

  /// Generates an authentic chair-umpire English voice announcement for the
  /// state transition from [previous] to [next].
  String buildVoiceAnnouncement({
    required MatchSnapshot previous,
    required MatchSnapshot next,
    required MatchConfig config,
  }) {
    if (next.lastPointTag == PointTag.fault && next.isSecondServe) {
      return 'Fault. Second serve.';
    }

    final prefix = switch (next.lastPointTag) {
      PointTag.ace => 'Ace. ',
      PointTag.doubleFault => 'Double fault. ',
      _ => '',
    };

    String nameOf(PlayerSide side) {
      final raw = (side == PlayerSide.player1
              ? config.player1Name
              : config.player2Name)
          .trim();
      final isLatinOnly =
          raw.isNotEmpty && RegExp(r'^[\x20-\x7E]+$').hasMatch(raw);
      if (isLatinOnly) return raw;
      return side == PlayerSide.player1 ? 'Player 1' : 'Player 2';
    }

    if (next.isMatchOver && next.winner != null) {
      return '${prefix}Game, set, and match, ${nameOf(next.winner!)}.';
    }

    if (next.completedSets.length > previous.completedSets.length) {
      final wonSet = next.completedSets.last;
      final winnerName = nameOf(wonSet.winner);
      final nextPhase = next.isInSuperTiebreak
          ? ' Super tie-break.'
          : (next.changeEndsNow ? ' Change ends.' : '');
      return '${prefix}Game and set, $winnerName.$nextPhase';
    }

    // Regular game won (same set continues)
    if (!previous.isInTiebreak &&
        (next.currentP1Games != previous.currentP1Games ||
            next.currentP2Games != previous.currentP2Games)) {
      final gameWinner = next.lastPointWinner ?? PlayerSide.player1;
      final winnerName = nameOf(gameWinner);
      final tbNote = next.isInTiebreak ? ' Tie-break.' : '';
      final endsNote = next.changeEndsNow ? ' Change ends.' : '';
      return '${prefix}Game, $winnerName. ${next.currentP1Games} to ${next.currentP2Games}.$tbNote$endsNote';
    }

    // Inside Tie-break or Super Tie-break
    if (next.isInTiebreak) {
      final p1 = next.currentP1Points;
      final p2 = next.currentP2Points;
      final endsNote = next.changeEndsNow ? ' Change ends.' : '';
      if (p1 == p2) {
        return '$prefix$p1 all.$endsNote';
      }
      final leader = p1 > p2 ? PlayerSide.player1 : PlayerSide.player2;
      final high = p1 > p2 ? p1 : p2;
      final low = p1 > p2 ? p2 : p1;
      return '$prefix$high, $low, ${nameOf(leader)}.$endsNote';
    }

    // Regular game point announcement (server's score first!)
    final serverPts = next.currentServer == PlayerSide.player1
        ? next.currentP1Points
        : next.currentP2Points;
    final receiverPts = next.currentServer == PlayerSide.player1
        ? next.currentP2Points
        : next.currentP1Points;

    if (serverPts == 3 && receiverPts == 3) {
      if (config.deuceRule == DeuceRule.decidingPoint) {
        return '${prefix}Forty all. Deciding point.';
      }
      return '${prefix}Deuce.';
    }
    if (serverPts == 4) {
      return '${prefix}Advantage, ${nameOf(next.currentServer)}.';
    }
    if (receiverPts == 4) {
      return '${prefix}Advantage, ${nameOf(next.currentServer.other)}.';
    }

    String spoken(int pts) => switch (pts) {
          0 => 'Love',
          1 => 'Fifteen',
          2 => 'Thirty',
          3 => 'Forty',
          _ => 'Advantage',
        };

    if (serverPts == receiverPts) {
      return '$prefix${spoken(serverPts)} all.';
    }
    return '$prefix${spoken(serverPts)}, ${spoken(receiverPts)}.';
  }
}
