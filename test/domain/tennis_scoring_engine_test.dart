import 'package:flutter_test/flutter_test.dart';
import 'package:tennis_scoring/domain/models/match_config.dart';
import 'package:tennis_scoring/domain/models/tennis_models.dart';
import 'package:tennis_scoring/domain/use_cases/tennis_scoring_engine.dart';

void main() {
  const engine = TennisScoringEngine();

  MatchSnapshot scoreMany(
    MatchSnapshot start,
    MatchConfig config,
    List<PlayerSide> winners,
  ) {
    var s = start;
    for (final w in winners) {
      s = engine.scorePoint(state: s, config: config, pointWinner: w);
    }
    return s;
  }

  MatchSnapshot winRegularGame(
    MatchSnapshot start,
    MatchConfig config,
    PlayerSide winner,
  ) {
    return scoreMany(start, config, [winner, winner, winner, winner]);
  }

  group('TennisScoringEngine - Deuce Rules', () {
    test('Deciding Point (No-Ad) awards game immediately at 40-40', () {
      final config = MatchConfig.fromPreset(MatchPreset.quickOneSet);
      var state = engine.createInitialState(config);

      // Reach 40-40 (3-3)
      state = scoreMany(state, config, [
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player2,
        PlayerSide.player2,
        PlayerSide.player2,
      ]);

      expect(state.pointLabel(PlayerSide.player1), '40');
      expect(state.pointLabel(PlayerSide.player2), '40');

      final callouts = engine.detectCallouts(state: state, config: config);
      expect(
        callouts.any((c) => c.type == CalloutType.decidingPoint),
        isTrue,
      );
      expect(
        callouts.any(
          (c) =>
              c.type == CalloutType.breakPoint && c.side == PlayerSide.player2,
        ),
        isTrue,
      );

      // Next single point wins the game!
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player2,
      );
      expect(state.currentP1Games, 0);
      expect(state.currentP2Games, 1);
      expect(state.currentP1Points, 0);
      expect(state.currentP2Points, 0);
      expect(state.currentServer, PlayerSide.player2);
      expect(state.changeEndsNow, isTrue); // 0+1 = 1 (odd)
      expect(state.p2Stats.breakPointsWon, 1);
      expect(state.p2Stats.breakPointsTotal, 1);
    });

    test('Advantage (Ad) requires win by 2 points after 40-40', () {
      final config = MatchConfig.fromPreset(MatchPreset.classicBestOf3);
      var state = engine.createInitialState(config);

      // Reach 40-40
      state = scoreMany(state, config, [
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player2,
        PlayerSide.player2,
        PlayerSide.player2,
      ]);

      final deuceCallouts = engine.detectCallouts(state: state, config: config);
      expect(deuceCallouts.any((c) => c.type == CalloutType.deuce), isTrue);

      // P1 gets Advantage
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
      );
      expect(state.pointLabel(PlayerSide.player1), 'AD');
      expect(state.pointLabel(PlayerSide.player2), '40');
      expect(state.currentP1Games, 0);

      // P2 saves -> back to Deuce (40-40)
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player2,
      );
      expect(state.pointLabel(PlayerSide.player1), '40');
      expect(state.pointLabel(PlayerSide.player2), '40');

      // P2 wins two straight -> wins game
      state = scoreMany(
        state,
        config,
        [PlayerSide.player2, PlayerSide.player2],
      );
      expect(state.currentP2Games, 1);
      expect(state.currentServer, PlayerSide.player2);
    });
  });

  group('TennisScoringEngine - Tie-break & Super Tie-break', () {
    test('6-6 triggers 7-pt Tie-break with ITF serve rotation and Change Ends', () {
      final config = MatchConfig.fromPreset(MatchPreset.classicBestOf3);
      var state = engine.createInitialState(config);

      // Alternate games to reach 6-6
      for (var i = 0; i < 6; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
        state = winRegularGame(state, config, PlayerSide.player2);
      }

      expect(state.currentP1Games, 6);
      expect(state.currentP2Games, 6);
      expect(state.isInTiebreak, isTrue);
      expect(state.isInSuperTiebreak, isFalse);
      // 12 games played -> P1 serves first point of tie-break
      expect(state.currentServer, PlayerSide.player1);
      expect(state.tiebreakInitialServer, PlayerSide.player1);

      // Point 1 (1-0): server switches to P2
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
      );
      expect(state.currentServer, PlayerSide.player2);

      // Point 2 (1-1): P2 still serves
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player2,
      );
      expect(state.currentServer, PlayerSide.player2);

      // Point 3 (2-1): switches back to P1
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
      );
      expect(state.currentServer, PlayerSide.player1);

      // Points 4, 5, 6 -> 6 total points triggers Change Ends!
      state = scoreMany(state, config, [
        PlayerSide.player2,
        PlayerSide.player1,
        PlayerSide.player2,
      ]);
      expect(state.currentP1Points, 3);
      expect(state.currentP2Points, 3);
      expect(state.changeEndsNow, isTrue);

      // Push to 6-6 in tie-break (must win by 2)
      state = scoreMany(state, config, [
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player2,
        PlayerSide.player2,
        PlayerSide.player2,
      ]);
      expect(state.currentP1Points, 6);
      expect(state.currentP2Points, 6);
      expect(state.completedSets, isEmpty);

      // P1 wins 8-6
      state = scoreMany(
        state,
        config,
        [PlayerSide.player1, PlayerSide.player1],
      );
      expect(state.completedSets.length, 1);
      expect(state.completedSets.first.p1Games, 7);
      expect(state.completedSets.first.p2Games, 6);
      expect(state.completedSets.first.p1TiebreakPoints, 8);
      expect(state.completedSets.first.p2TiebreakPoints, 6);
      expect(state.completedSets.first.formatted(), '7-6(6)');
      // ITF rule: initial TB receiver (P2) serves first in next set!
      expect(state.currentServer, PlayerSide.player2);
      expect(state.isInTiebreak, isFalse);
    });

    test('Best of 3 with 10-pt Super Tie-break deciding 3rd set', () {
      final config = MatchConfig.fromPreset(MatchPreset.clubSuperTiebreak);
      var state = engine.createInitialState(config);

      // P1 wins Set 1 (6-0)
      for (var i = 0; i < 6; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
      }
      expect(state.p1SetsWon, 1);

      // P2 wins Set 2 (6-0) -> 1-1 in sets -> automatically enters Super Tie-break!
      for (var i = 0; i < 6; i++) {
        state = winRegularGame(state, config, PlayerSide.player2);
      }
      expect(state.p1SetsWon, 1);
      expect(state.p2SetsWon, 1);
      expect(state.isInSuperTiebreak, isTrue);
      expect(state.isInTiebreak, isTrue);
      expect(state.activeTiebreakTarget, 10);

      // Score to 9-8 for P1 -> check Match Point callout
      state = scoreMany(state, config, [
        ...List.filled(9, PlayerSide.player1),
        ...List.filled(8, PlayerSide.player2),
      ]);
      final mpCallouts = engine.detectCallouts(state: state, config: config);
      expect(
        mpCallouts.any(
          (c) =>
              c.type == CalloutType.matchPoint && c.side == PlayerSide.player1,
        ),
        isTrue,
      );

      // P1 wins 10-8 -> Match Over!
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
      );
      expect(state.isMatchOver, isTrue);
      expect(state.winner, PlayerSide.player1);
      expect(state.completedSets.length, 3);
      expect(state.completedSets.last.isSuperTiebreak, isTrue);
      expect(state.completedSets.last.formatted(), '[10-8]');
    });

    test('Standalone Super Tie-break Only match starts directly at 10-pt TB', () {
      final config = MatchConfig.fromPreset(MatchPreset.superTiebreakOnly);
      var state = engine.createInitialState(config);

      expect(state.isInSuperTiebreak, isTrue);
      expect(state.activeTiebreakTarget, 10);

      state = scoreMany(state, config, [
        ...List.filled(9, PlayerSide.player2),
        ...List.filled(9, PlayerSide.player1),
      ]);
      expect(state.isMatchOver, isFalse);

      // Must win by 2: 11-9
      state = scoreMany(
        state,
        config,
        [PlayerSide.player2, PlayerSide.player2],
      );
      expect(state.isMatchOver, isTrue);
      expect(state.winner, PlayerSide.player2);
      expect(state.completedSets.single.formatted(), '[9-11]');
    });

    test('Fast4 triggers tie-break at 3-3 and finishes set at 4-3', () {
      final config = MatchConfig.fromPreset(MatchPreset.fast4);
      var state = engine.createInitialState(config);

      for (var i = 0; i < 3; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
        state = winRegularGame(state, config, PlayerSide.player2);
      }

      expect(state.currentP1Games, 3);
      expect(state.currentP2Games, 3);
      expect(state.isInTiebreak, isTrue);

      state = scoreMany(state, config, List.filled(7, PlayerSide.player1));
      expect(state.completedSets.length, 1);
      expect(state.completedSets.first.p1Games, 4);
      expect(state.completedSets.first.p2Games, 3);
    });

    test('9-Game Pro Set triggers tie-break at 8-8 and finishes at 9-8', () {
      final config = MatchConfig.fromPreset(MatchPreset.proSet9);
      var state = engine.createInitialState(config);

      for (var i = 0; i < 8; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
        state = winRegularGame(state, config, PlayerSide.player2);
      }

      expect(state.currentP1Games, 8);
      expect(state.currentP2Games, 8);
      expect(state.isInTiebreak, isTrue);

      state = scoreMany(state, config, List.filled(7, PlayerSide.player2));
      expect(state.isMatchOver, isTrue);
      expect(state.winner, PlayerSide.player2);
      expect(state.completedSets.single.p1Games, 8);
      expect(state.completedSets.single.p2Games, 9);
    });

    test('6-Game Set with Tie-break at 5-5 finishes at 6-5', () {
      final config = MatchConfig.defaultSetup().copyWith(tiebreakAt: 5);
      var state = engine.createInitialState(config);

      for (var i = 0; i < 5; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
        state = winRegularGame(state, config, PlayerSide.player2);
      }

      expect(state.currentP1Games, 5);
      expect(state.currentP2Games, 5);
      expect(state.isInTiebreak, isTrue);

      state = scoreMany(state, config, List.filled(7, PlayerSide.player1));
      expect(state.isMatchOver, isTrue);
      expect(state.completedSets.single.p1Games, 6);
      expect(state.completedSets.single.p2Games, 5);
    });

    test('4-Game Set with Tie-break at 4-4 allows 5-3 or TB to 5-4', () {
      final config = MatchConfig.defaultSetup().copyWith(
        gamesPerSet: 4,
        tiebreakAt: 4,
      );
      var state = engine.createInitialState(config);

      for (var i = 0; i < 3; i++) {
        state = winRegularGame(state, config, PlayerSide.player1);
        state = winRegularGame(state, config, PlayerSide.player2);
      }
      // At 3-3, NO tie-break yet!
      expect(state.isInTiebreak, isFalse);

      // Reach 4-4 -> triggers tie-break
      state = winRegularGame(state, config, PlayerSide.player1);
      state = winRegularGame(state, config, PlayerSide.player2);
      expect(state.currentP1Games, 4);
      expect(state.currentP2Games, 4);
      expect(state.isInTiebreak, isTrue);

      state = scoreMany(state, config, List.filled(7, PlayerSide.player1));
      expect(state.isMatchOver, isTrue);
      expect(state.completedSets.single.p1Games, 5);
      expect(state.completedSets.single.p2Games, 4);
    });
  });

  group('TennisScoringEngine - Stats & Serialization', () {
    test('Tracks Ace, Double Fault, Winner, and Unforced Error accurately', () {
      final config = MatchConfig.fromPreset(MatchPreset.quickOneSet);
      var state = engine.createInitialState(config);

      // P1 serving: Ace
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
        tag: PointTag.ace,
      );
      // P1 serving: Double Fault (point goes to P2, DF credited to P1)
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player2,
        tag: PointTag.doubleFault,
      );
      // P2 hits Winner
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player2,
        tag: PointTag.winner,
      );
      // P1 wins point due to P2 unforced error
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
        tag: PointTag.unforcedError,
      );

      expect(state.p1Stats.aces, 1);
      expect(state.p1Stats.doubleFaults, 1);
      expect(state.p2Stats.winners, 1);
      expect(state.p2Stats.unforcedErrors, 1);
      expect(state.p1Stats.pointsWon, 2);
      expect(state.p2Stats.pointsWon, 2);
    });

    test('Fault transitions to 2nd serve, second Fault logs Double Fault & 1st Serve %', () {
      final config = MatchConfig.defaultSetup();
      var state = engine.createInitialState(config);

      // 1st point: Ace on 1st serve -> 1/1 1st serve in
      state = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
        tag: PointTag.ace,
      );
      expect(state.p1Stats.firstServesIn, 1);
      expect(state.p1Stats.servePointsTotal, 1);
      expect(state.p1Stats.firstServePercent, 100);

      // 2nd point: 1st serve Fault -> 2nd serve active
      final afterFault = engine.recordFault(state: state, config: config);
      expect(afterFault.isSecondServe, isTrue);
      expect(afterFault.currentP2Points, 0);
      expect(
        engine.buildVoiceAnnouncement(
          previous: state,
          next: afterFault,
          config: config,
        ),
        'Fault. Second serve.',
      );

      // 2nd serve Fault -> Double Fault! Point goes to P2, back to 1st serve
      final afterDf = engine.recordFault(state: afterFault, config: config);
      expect(afterDf.isSecondServe, isFalse);
      expect(afterDf.currentP2Points, 1);
      expect(afterDf.p1Stats.doubleFaults, 1);
      expect(afterDf.p1Stats.firstServesIn, 1);
      expect(afterDf.p1Stats.servePointsTotal, 2);
      expect(afterDf.p1Stats.firstServePercent, 50);
    });

    test('Voice Umpire generates authentic announcements', () {
      final config = MatchConfig.fromPreset(
        MatchPreset.quickOneSet,
        player1Name: 'Ahmed',
        player2Name: 'Karim',
      );
      var state = engine.createInitialState(config);
      final pt1 = engine.scorePoint(
        state: state,
        config: config,
        pointWinner: PlayerSide.player1,
      );
      expect(
        engine.buildVoiceAnnouncement(previous: state, next: pt1, config: config),
        'Fifteen, Love.',
      );

      // Reach 40-40 under Deciding Point
      var s = state;
      s = scoreMany(s, config, [
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player2,
        PlayerSide.player2,
      ]);
      final at40 = engine.scorePoint(
        state: s,
        config: config,
        pointWinner: PlayerSide.player2,
      );
      expect(
        engine.buildVoiceAnnouncement(previous: s, next: at40, config: config),
        'Forty all. Deciding point.',
      );

      // Arabic names fall back cleanly to English "Player 1" for en-US TTS.
      final arConfig = MatchConfig.fromPreset(
        MatchPreset.quickOneSet,
        player1Name: 'أحمد',
        player2Name: 'كريم',
      );
      var arState = engine.createInitialState(arConfig);
      arState = scoreMany(arState, arConfig, [
        PlayerSide.player1,
        PlayerSide.player1,
        PlayerSide.player1,
      ]);
      final wonGame = engine.scorePoint(
        state: arState,
        config: arConfig,
        pointWinner: PlayerSide.player1,
      );
      expect(
        engine.buildVoiceAnnouncement(
          previous: arState,
          next: wonGame,
          config: arConfig,
        ),
        'Game, Player 1. 1 to 0. Change ends.',
      );
    });

    test('ActiveMatchSession roundtrips cleanly via JSON', () {
      final config = MatchConfig.fromPreset(
        MatchPreset.clubSuperTiebreak,
        player1Name: 'أحمد',
        player2Name: 'كريم',
      );
      final initial = engine.createInitialState(config);
      final afterPt = engine.scorePoint(
        state: initial,
        config: config,
        pointWinner: PlayerSide.player1,
        tag: PointTag.ace,
      );
      final session = ActiveMatchSession(
        id: 'match-42',
        config: config,
        historyStack: [initial, afterPt],
        startedAt: DateTime(2026, 12, 28, 20),
        elapsedSeconds: 95,
      );

      final restored = ActiveMatchSession.fromJson(session.toJson());
      expect(restored.id, 'match-42');
      expect(restored.config.player1Name, 'أحمد');
      expect(restored.config.player2Name, 'كريم');
      expect(restored.historyStack.length, 2);
      expect(restored.current.p1Stats.aces, 1);
      expect(restored.elapsedSeconds, 95);
    });
  });
}
