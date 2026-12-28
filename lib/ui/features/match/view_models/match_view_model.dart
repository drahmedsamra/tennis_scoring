import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../data/repositories/match_repository.dart';
import '../../../../data/services/voice_umpire_service.dart';
import '../../../../domain/models/match_config.dart';
import '../../../../domain/models/tennis_models.dart';
import '../../../../domain/use_cases/tennis_scoring_engine.dart';
import '../../../core/localization/app_strings.dart';

class MatchViewModel extends ChangeNotifier {
  MatchViewModel({
    required MatchRepository repository,
    TennisScoringEngine engine = const TennisScoringEngine(),
    VoiceUmpireService? voiceUmpire,
  }) : this._(repository, engine, voiceUmpire ?? VoiceUmpireService());

  MatchViewModel._(this._repository, this._engine, this._voiceUmpire);

  final MatchRepository _repository;
  final TennisScoringEngine _engine;
  final VoiceUmpireService _voiceUmpire;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;
  AppStrings get strings => AppStrings(_settings.isArabic);

  ActiveMatchSession? _activeSession;
  ActiveMatchSession? get activeSession => _activeSession;

  List<CompletedMatch> _history = const [];
  List<CompletedMatch> get history => _history;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _isTimerRunning = false;
  bool get isTimerRunning => _isTimerRunning;

  String? _lastActionBanner;
  String? get lastActionBanner => _lastActionBanner;

  Timer? _clockTimer;
  Timer? _feedbackTimer;
  bool _savedCurrentCompletedMatch = false;

  Future<void> initialize() async {
    final results = await Future.wait([
      _repository.loadSettings(),
      _repository.loadActiveMatch(),
      _repository.loadHistory(),
    ]);
    _settings = results[0] as AppSettings;
    _activeSession = results[1] as ActiveMatchSession?;
    _history = results[2] as List<CompletedMatch>;
    _isInitialized = true;

    if (_activeSession != null && !_activeSession!.current.isMatchOver) {
      _startClock();
    }
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final nextCode = _settings.isArabic ? 'en' : 'ar';
    await updateSettings(_settings.copyWith(languageCode: nextCode));
  }

  Future<void> toggleVoice() async {
    final nextVoice = !_settings.voiceEnabled;
    if (!nextVoice) {
      unawaited(_voiceUmpire.stop());
    }
    await updateSettings(_settings.copyWith(voiceEnabled: nextVoice));
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _repository.saveSettings(updated);
  }

  Future<void> startNewMatch(MatchConfig config) async {
    final cleanP1 = config.player1Name.trim().isEmpty
        ? (config.mode == MatchMode.doubles
            ? strings.team1Hint
            : strings.player1Hint)
        : config.player1Name.trim();
    final cleanP2 = config.player2Name.trim().isEmpty
        ? (config.mode == MatchMode.doubles
            ? strings.team2Hint
            : strings.player2Hint)
        : config.player2Name.trim();

    final normalized = config.copyWith(
      player1Name: cleanP1,
      player2Name: cleanP2,
    );
    final initial = _engine.createInitialState(normalized);
    unawaited(_voiceUmpire.stop());
    _feedbackTimer?.cancel();
    _lastActionBanner = null;
    _savedCurrentCompletedMatch = false;
    _activeSession = ActiveMatchSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      config: normalized,
      historyStack: [initial],
      redoStack: const [],
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
    );
    _startClock();
    notifyListeners();
    await _repository.saveActiveMatch(_activeSession!);
  }

  List<MatchCallout> get activeCallouts {
    final session = _activeSession;
    if (session == null) return const [];
    return _engine.detectCallouts(
      state: session.current,
      config: session.config,
    );
  }

  Future<void> scorePoint(
    PlayerSide winner, {
    PointTag tag = PointTag.none,
  }) async {
    final session = _activeSession;
    if (session == null || session.current.isMatchOver) return;

    if (_settings.hapticsEnabled) {
      unawaited(HapticFeedback.lightImpact());
    }

    final previous = session.current;
    final nextSnapshot = _engine.scorePoint(
      state: previous,
      config: session.config,
      pointWinner: winner,
      tag: tag,
    );

    await _applySnapshot(
      session: session,
      previous: previous,
      nextSnapshot: nextSnapshot,
    );
  }

  Future<void> recordFault() async {
    final session = _activeSession;
    if (session == null || session.current.isMatchOver) return;

    if (_settings.hapticsEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }

    final previous = session.current;
    final nextSnapshot = _engine.recordFault(
      state: previous,
      config: session.config,
    );

    await _applySnapshot(
      session: session,
      previous: previous,
      nextSnapshot: nextSnapshot,
    );
  }

  Future<void> _applySnapshot({
    required ActiveMatchSession session,
    required MatchSnapshot previous,
    required MatchSnapshot nextSnapshot,
  }) async {
    _activeSession = session.copyWith(
      historyStack: [...session.historyStack, nextSnapshot],
      redoStack: const [],
    );

    _showTransientBanner(
      strings.formatLastActionBanner(nextSnapshot, session.config),
    );

    if (_settings.voiceEnabled) {
      final phrase = _engine.buildVoiceAnnouncement(
        previous: previous,
        next: nextSnapshot,
        config: session.config,
      );
      unawaited(_voiceUmpire.speak(phrase));
    }

    if (nextSnapshot.isMatchOver) {
      _stopClock();
      if (_settings.hapticsEnabled) {
        unawaited(HapticFeedback.heavyImpact());
      }
      notifyListeners();
      await _persistCompletedSession(_activeSession!);
    } else {
      notifyListeners();
      await _repository.saveActiveMatch(_activeSession!);
    }
  }

  void _showTransientBanner(String text) {
    _feedbackTimer?.cancel();
    if (text.isEmpty) {
      _lastActionBanner = null;
      return;
    }
    _lastActionBanner = text;
    _feedbackTimer = Timer(const Duration(milliseconds: 2500), () {
      _lastActionBanner = null;
      notifyListeners();
    });
  }

  Future<void> undo() async {
    final session = _activeSession;
    if (session == null || !session.canUndo) return;

    if (_settings.hapticsEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }
    unawaited(_voiceUmpire.stop());
    _feedbackTimer?.cancel();
    _lastActionBanner = null;

    final popped = session.historyStack.last;
    final previousStack =
        session.historyStack.sublist(0, session.historyStack.length - 1);

    _activeSession = session.copyWith(
      historyStack: previousStack,
      redoStack: [popped, ...session.redoStack],
    );

    if (popped.isMatchOver && !_activeSession!.current.isMatchOver) {
      _savedCurrentCompletedMatch = false;
      _startClock();
    }

    notifyListeners();
    await _repository.saveActiveMatch(_activeSession!);
  }

  Future<void> redo() async {
    final session = _activeSession;
    if (session == null || !session.canRedo) return;

    if (_settings.hapticsEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }
    unawaited(_voiceUmpire.stop());
    _feedbackTimer?.cancel();
    _lastActionBanner = null;

    final restored = session.redoStack.first;
    _activeSession = session.copyWith(
      historyStack: [...session.historyStack, restored],
      redoStack: session.redoStack.sublist(1),
    );

    if (restored.isMatchOver) {
      _stopClock();
      await _persistCompletedSession(_activeSession!);
    } else {
      await _repository.saveActiveMatch(_activeSession!);
    }

    notifyListeners();
  }

  Future<void> toggleServer() async {
    final session = _activeSession;
    if (session == null || session.current.isMatchOver) return;
    final updated = _engine.toggleServer(session.current);
    final stack = [...session.historyStack];
    stack[stack.length - 1] = updated;
    _activeSession = session.copyWith(historyStack: stack);
    notifyListeners();
    await _repository.saveActiveMatch(_activeSession!);
  }

  Future<void> toggleTrackStatsForActiveMatch() async {
    final session = _activeSession;
    if (session == null) return;
    _activeSession = session.copyWith(
      config: session.config.copyWith(trackStats: !session.config.trackStats),
    );
    notifyListeners();
    await _repository.saveActiveMatch(_activeSession!);
  }

  Future<void> updatePlayerNames({
    required String player1Name,
    required String player2Name,
  }) async {
    final session = _activeSession;
    if (session == null) return;

    final isDoubles = session.config.mode == MatchMode.doubles;
    final cleanP1 = player1Name.trim().isEmpty
        ? (isDoubles ? strings.team1Hint : strings.player1Hint)
        : player1Name.trim();
    final cleanP2 = player2Name.trim().isEmpty
        ? (isDoubles ? strings.team2Hint : strings.player2Hint)
        : player2Name.trim();

    final updatedConfig = session.config.copyWith(
      player1Name: cleanP1,
      player2Name: cleanP2,
    );
    _activeSession = session.copyWith(config: updatedConfig);
    await _repository.saveActiveMatch(_activeSession!);

    // If the match was already saved to history, keep its names in sync too.
    final existingIdx = _history.indexWhere((m) => m.id == session.id);
    if (existingIdx != -1) {
      final old = _history[existingIdx];
      final updatedMatch = CompletedMatch(
        id: old.id,
        config: updatedConfig,
        startedAt: old.startedAt,
        finishedAt: old.finishedAt,
        durationSeconds: old.durationSeconds,
        finalSnapshot: old.finalSnapshot,
      );
      _history = await _repository.saveCompletedMatch(updatedMatch);
    }

    notifyListeners();
  }

  void togglePauseTimer() {
    if (_activeSession == null || _activeSession!.current.isMatchOver) return;
    if (_isTimerRunning) {
      _stopClock();
    } else {
      _startClock();
    }
    notifyListeners();
  }

  Future<void> resetActiveMatch() async {
    final session = _activeSession;
    if (session == null) return;
    await startNewMatch(session.config);
  }

  Future<void> rematch() async {
    final session = _activeSession;
    if (session == null) return;
    await startNewMatch(
      session.config.copyWith(
        initialServer: session.config.initialServer.other,
      ),
    );
  }

  Future<void> finishAndSaveEarly() async {
    final session = _activeSession;
    if (session == null) return;
    _stopClock();

    final current = session.current;
    final sets = [...current.completedSets];
    if (!current.isMatchOver &&
        (current.currentP1Games > 0 ||
            current.currentP2Games > 0 ||
            current.currentP1Points > 0 ||
            current.currentP2Points > 0)) {
      if (current.isInSuperTiebreak) {
        sets.add(
          SetScore(
            p1Games: current.currentP1Points,
            p2Games: current.currentP2Points,
            p1TiebreakPoints: current.currentP1Points,
            p2TiebreakPoints: current.currentP2Points,
            isSuperTiebreak: true,
          ),
        );
      } else {
        sets.add(
          SetScore(
            p1Games: current.currentP1Games,
            p2Games: current.currentP2Games,
            p1TiebreakPoints: current.isInTiebreak ? current.currentP1Points : null,
            p2TiebreakPoints: current.isInTiebreak ? current.currentP2Points : null,
          ),
        );
      }
    }

    final p1Sets = sets.where((s) => s.p1Games > s.p2Games).length;
    final p2Sets = sets.where((s) => s.p2Games > s.p1Games).length;
    final inferredWinner = p1Sets == p2Sets
        ? (current.p1Stats.pointsWon >= current.p2Stats.pointsWon
            ? PlayerSide.player1
            : PlayerSide.player2)
        : (p1Sets > p2Sets ? PlayerSide.player1 : PlayerSide.player2);

    final finalSnap = current.copyWith(
      completedSets: sets,
      isMatchOver: true,
      winner: current.winner ?? inferredWinner,
    );

    final finalized = session.copyWith(
      historyStack: [...session.historyStack, finalSnap],
    );
    await _persistCompletedSession(finalized);
    _activeSession = null;
    await _repository.clearActiveMatch();
    notifyListeners();
  }

  Future<void> discardActiveMatch() async {
    _stopClock();
    unawaited(_voiceUmpire.stop());
    _feedbackTimer?.cancel();
    _lastActionBanner = null;
    _activeSession = null;
    _savedCurrentCompletedMatch = false;
    notifyListeners();
    await _repository.clearActiveMatch();
  }

  Future<void> deleteHistoryMatch(String id) async {
    _history = await _repository.deleteCompletedMatch(id);
    notifyListeners();
  }

  Future<void> clearAllHistory() async {
    await _repository.clearHistory();
    _history = const [];
    notifyListeners();
  }

  Future<void> shareMatchResult({
    required MatchConfig config,
    required MatchSnapshot snapshot,
    required int durationSeconds,
  }) async {
    final text = buildShareText(
      config: config,
      snapshot: snapshot,
      durationSeconds: durationSeconds,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: '${config.player1Name} vs ${config.player2Name} — Tennis Scoring',
      ),
    );
  }

  String buildShareText({
    required MatchConfig config,
    required MatchSnapshot snapshot,
    required int durationSeconds,
  }) {
    final winnerName = snapshot.winner == PlayerSide.player1
        ? config.player1Name
        : (snapshot.winner == PlayerSide.player2 ? config.player2Name : null);
    final setsLine = snapshot.formattedSetsLine();
    final duration = formatDuration(durationSeconds);
    final format = strings.compactFormatSummary(config);

    final buf = StringBuffer()
      ..writeln('🎾 Tennis Scoring')
      ..writeln('${config.player1Name} vs ${config.player2Name}')
      ..writeln('Score: $setsLine');
    if (winnerName != null) {
      buf.writeln('🏆 Winner: $winnerName');
    }
    buf
      ..writeln('Format: $format')
      ..writeln('⏱ $duration')
      ..writeln(
        'Points Won: ${snapshot.p1Stats.pointsWon} - ${snapshot.p2Stats.pointsWon}',
      );
    if (snapshot.p1Stats.aces > 0 || snapshot.p2Stats.aces > 0) {
      buf.writeln('Aces: ${snapshot.p1Stats.aces} - ${snapshot.p2Stats.aces}');
    }
    return buf.toString().trim();
  }

  static String formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  Future<void> _persistCompletedSession(ActiveMatchSession session) async {
    if (_savedCurrentCompletedMatch) return;
    _savedCurrentCompletedMatch = true;

    final completed = CompletedMatch(
      id: session.id,
      config: session.config,
      startedAt: session.startedAt,
      finishedAt: DateTime.now(),
      durationSeconds: session.elapsedSeconds,
      finalSnapshot: session.current,
    );
    _history = await _repository.saveCompletedMatch(completed);
    await _repository.saveActiveMatch(session);
  }

  void _startClock() {
    _clockTimer?.cancel();
    _isTimerRunning = true;
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final session = _activeSession;
      if (session == null || session.current.isMatchOver) {
        _stopClock();
        return;
      }
      _activeSession = session.copyWith(
        elapsedSeconds: session.elapsedSeconds + 1,
      );
      // Periodically persist timer progress every 15 seconds.
      if (_activeSession!.elapsedSeconds % 15 == 0) {
        unawaited(_repository.saveActiveMatch(_activeSession!));
      }
      notifyListeners();
    });
  }

  void _stopClock() {
    _clockTimer?.cancel();
    _clockTimer = null;
    _isTimerRunning = false;
  }

  @override
  void dispose() {
    _stopClock();
    _feedbackTimer?.cancel();
    unawaited(_voiceUmpire.stop());
    super.dispose();
  }
}
