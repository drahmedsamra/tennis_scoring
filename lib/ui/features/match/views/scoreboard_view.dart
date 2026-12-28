import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/match_config.dart';
import '../../../../domain/models/tennis_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/court_widgets.dart';
import '../view_models/match_view_model.dart';

class ScoreboardView extends StatefulWidget {
  const ScoreboardView({
    super.key,
    required this.viewModel,
    required this.onGoToSetup,
  });

  final MatchViewModel viewModel;
  final VoidCallback onGoToSetup;

  @override
  State<ScoreboardView> createState() => _ScoreboardViewState();
}

class _ScoreboardViewState extends State<ScoreboardView> {
  void _showStatsSheet() {
    final session = widget.viewModel.activeSession;
    if (session == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CourtColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatsComparisonSheet(
        config: session.config,
        snapshot: session.current,
        durationSeconds: session.elapsedSeconds,
        strings: widget.viewModel.strings,
        onShare: () => widget.viewModel.shareMatchResult(
          config: session.config,
          snapshot: session.current,
          durationSeconds: session.elapsedSeconds,
        ),
      ),
    );
  }

  Future<void> _showEditNamesDialog() async {
    final session = widget.viewModel.activeSession;
    if (session == null) return;
    final strings = widget.viewModel.strings;
    final isDoubles = session.config.mode == MatchMode.doubles;

    final p1Controller =
        TextEditingController(text: session.config.player1Name);
    final p2Controller =
        TextEditingController(text: session.config.player2Name);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CourtColors.surface,
        title: Text(
          strings.editPlayerNames,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: p1Controller,
              autofocus: true,
              textInputAction: TextInputAction.next,
              style: const TextStyle(
                color: CourtColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: isDoubles ? strings.team1Hint : strings.player1Hint,
                prefixIcon: const Icon(
                  Icons.circle,
                  color: CourtColors.volt,
                  size: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: p2Controller,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => Navigator.of(ctx).pop(true),
              style: const TextStyle(
                color: CourtColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: isDoubles ? strings.team2Hint : strings.player2Hint,
                prefixIcon: const Icon(
                  Icons.circle,
                  color: CourtColors.clay,
                  size: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CourtColors.volt,
              foregroundColor: const Color(0xFF0A1404),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              strings.saveBtn,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    final newP1 = p1Controller.text;
    final newP2 = p2Controller.text;
    p1Controller.dispose();
    p2Controller.dispose();

    if (saved == true) {
      await widget.viewModel.updatePlayerNames(
        player1Name: newP1,
        player2Name: newP2,
      );
    }
  }

  Future<void> _confirmAction({
    required String title,
    required String body,
    required VoidCallback onConfirmed,
    bool destructive = false,
  }) async {
    final strings = widget.viewModel.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CourtColors.surface,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          body,
          style: const TextStyle(color: CourtColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor:
                  destructive ? CourtColors.danger : CourtColors.volt,
              foregroundColor:
                  destructive ? Colors.white : const Color(0xFF0A1404),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final session = widget.viewModel.activeSession;
        final strings = widget.viewModel.strings;

        if (session == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sports_tennis_rounded,
                    color: CourtColors.volt,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.navNewMatch,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: CourtColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: widget.onGoToSetup,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(strings.startMatch),
                  ),
                ],
              ),
            ),
          );
        }

        final snapshot = session.current;
        final config = session.config;
        final callouts = widget.viewModel.activeCallouts;
        final feedback = widget.viewModel.lastActionBanner;

        return Column(
          children: [
            _buildTopMetaBar(session, strings),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: feedback != null
                  ? Padding(
                      key: ValueKey(feedback),
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: CourtColors.surfaceBright,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: CourtColors.volt.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          feedback,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: CourtColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (callouts.isNotEmpty || snapshot.changeEndsNow)
              _buildCalloutsStrip(
                callouts,
                snapshot.changeEndsNow,
                session,
                strings,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: BroadcastScoreTable(config: config, snapshot: snapshot),
            ),
            Expanded(
              child: snapshot.isMatchOver
                  ? _buildMatchCompletePanel(session, strings)
                  : _buildLiveScoringArea(session, strings),
            ),
            _buildBottomControlBar(session, strings),
          ],
        );
      },
    );
  }

  Widget _buildTopMetaBar(ActiveMatchSession session, AppStrings strings) {
    final timerText = MatchViewModel.formatDuration(session.elapsedSeconds);
    final isRunning = widget.viewModel.isTimerRunning;
    final voiceOn = widget.viewModel.settings.voiceEnabled;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: CourtColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CourtColors.border),
              ),
              child: Text(
                strings.compactFormatSummary(session.config),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CourtColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: widget.viewModel.togglePauseTimer,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: CourtColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CourtColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isRunning ? Icons.timer_rounded : Icons.pause_rounded,
                    size: 14,
                    color: isRunning ? CourtColors.volt : CourtColors.clay,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timerText,
                    style: const TextStyle(
                      color: CourtColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: widget.viewModel.toggleVoice,
            tooltip: strings.voiceUmpireLabel,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: voiceOn ? CourtColors.volt : CourtColors.textMuted,
              size: 20,
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: CourtColors.textSecondary,
            ),
            color: CourtColors.surfaceElevated,
            onSelected: (value) {
              switch (value) {
                case 'edit_names':
                  _showEditNamesDialog();
                case 'server':
                  widget.viewModel.toggleServer();
                case 'stats_toggle':
                  widget.viewModel.toggleTrackStatsForActiveMatch();
                case 'reset':
                  _confirmAction(
                    title: strings.resetMatch,
                    body: strings.resetConfirmBody,
                    onConfirmed: widget.viewModel.resetActiveMatch,
                  );
                case 'finish':
                  widget.viewModel.finishAndSaveEarly().then((_) {
                    widget.onGoToSetup();
                  });
                case 'discard':
                  _confirmAction(
                    title: strings.discardMatch,
                    body: strings.discardConfirmBody,
                    destructive: true,
                    onConfirmed: () {
                      widget.viewModel.discardActiveMatch();
                      widget.onGoToSetup();
                    },
                  );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit_names',
                child: Row(
                  children: [
                    const Icon(Icons.edit_rounded, size: 18),
                    const SizedBox(width: 10),
                    Text(strings.editPlayerNames),
                  ],
                ),
              ),
              if (!session.current.isMatchOver)
                PopupMenuItem(
                  value: 'server',
                  child: Row(
                    children: [
                      const Icon(Icons.sports_tennis_rounded, size: 18),
                      const SizedBox(width: 10),
                      Text(strings.swapServer),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'stats_toggle',
                child: Row(
                  children: [
                    Icon(
                      session.config.trackStats
                          ? Icons.bar_chart_rounded
                          : Icons.bar_chart_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(strings.toggleProStatsMenu),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    const Icon(Icons.restart_alt_rounded, size: 18),
                    const SizedBox(width: 10),
                    Text(strings.resetMatch),
                  ],
                ),
              ),
              if (!session.current.isMatchOver)
                PopupMenuItem(
                  value: 'finish',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        size: 18,
                        color: CourtColors.volt,
                      ),
                      const SizedBox(width: 10),
                      Text(strings.endMatchEarly),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'discard',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: CourtColors.danger,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      strings.discardMatch,
                      style: const TextStyle(color: CourtColors.danger),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalloutsStrip(
    List<MatchCallout> callouts,
    bool changeEndsNow,
    ActiveMatchSession session,
    AppStrings strings,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          for (final callout in callouts.take(2))
            _CalloutBadge(
              label: strings.calloutLabel(callout, session.config),
              color: _calloutColor(callout.type),
            ),
          if (changeEndsNow)
            _CalloutBadge(
              label: strings.changeEnds,
              color: CourtColors.hardCourtBlue,
              icon: Icons.swap_horiz_rounded,
            ),
        ],
      ),
    );
  }

  Color _calloutColor(CalloutType type) {
    return switch (type) {
      CalloutType.matchPoint => CourtColors.gold,
      CalloutType.setPoint => CourtColors.emerald,
      CalloutType.decidingPoint => CourtColors.clay,
      CalloutType.breakPoint => CourtColors.clay,
      CalloutType.superTiebreak => CourtColors.hardCourtBlue,
      CalloutType.tiebreak => CourtColors.hardCourtBlue,
      CalloutType.deuce => CourtColors.volt,
    };
  }

  Widget _buildLiveScoringArea(ActiveMatchSession session, AppStrings strings) {
    final config = session.config;
    final snap = session.current;
    final server = snap.currentServer;
    final serverName = server == PlayerSide.player1
        ? config.player1Name
        : config.player2Name;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (config.trackStats) ...[
            _buildServeBar(
              server: server,
              serverName: serverName,
              isSecondServe: snap.isSecondServe,
              strings: strings,
            ),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _PlayerTapCard(
                    name: config.player1Name,
                    pointLabel: snap.pointLabel(PlayerSide.player1),
                    isServing: server == PlayerSide.player1,
                    isSecondServe:
                        server == PlayerSide.player1 && snap.isSecondServe,
                    servingLabel: strings.serving,
                    secondServeLabel: strings.secondServeBadge,
                    actionLabel: strings.pointBtn,
                    showProActions: config.trackStats,
                    winnerLabel: strings.winner,
                    errorLabel: strings.errorShort,
                    accent: CourtColors.volt,
                    onScorePoint: () =>
                        widget.viewModel.scorePoint(PlayerSide.player1),
                    onWinner: () => widget.viewModel.scorePoint(
                      PlayerSide.player1,
                      tag: PointTag.winner,
                    ),
                    // Player 1 committed an unforced error -> point goes to Player 2!
                    onUnforcedError: () => widget.viewModel.scorePoint(
                      PlayerSide.player2,
                      tag: PointTag.unforcedError,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PlayerTapCard(
                    name: config.player2Name,
                    pointLabel: snap.pointLabel(PlayerSide.player2),
                    isServing: server == PlayerSide.player2,
                    isSecondServe:
                        server == PlayerSide.player2 && snap.isSecondServe,
                    servingLabel: strings.serving,
                    secondServeLabel: strings.secondServeBadge,
                    actionLabel: strings.pointBtn,
                    showProActions: config.trackStats,
                    winnerLabel: strings.winner,
                    errorLabel: strings.errorShort,
                    accent: CourtColors.clay,
                    onScorePoint: () =>
                        widget.viewModel.scorePoint(PlayerSide.player2),
                    onWinner: () => widget.viewModel.scorePoint(
                      PlayerSide.player2,
                      tag: PointTag.winner,
                    ),
                    // Player 2 committed an unforced error -> point goes to Player 1!
                    onUnforcedError: () => widget.viewModel.scorePoint(
                      PlayerSide.player1,
                      tag: PointTag.unforcedError,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildServeBar({
    required PlayerSide server,
    required String serverName,
    required bool isSecondServe,
    required AppStrings strings,
  }) {
    return Row(
      children: [
        Expanded(
          child: _QuickTagButton(
            label: '${strings.ace} • $serverName',
            icon: Icons.flash_on_rounded,
            color: CourtColors.volt,
            onTap: () => widget.viewModel.scorePoint(server, tag: PointTag.ace),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickTagButton(
            label: isSecondServe
                ? strings.doubleFaultShort
                : strings.faultShort,
            icon: isSecondServe
                ? Icons.close_rounded
                : Icons.warning_amber_rounded,
            color: isSecondServe ? CourtColors.danger : CourtColors.clay,
            active: isSecondServe,
            onTap: widget.viewModel.recordFault,
          ),
        ),
      ],
    );
  }

  Widget _buildMatchCompletePanel(
    ActiveMatchSession session,
    AppStrings strings,
  ) {
    final winnerName = session.current.winner == PlayerSide.player1
        ? session.config.player1Name
        : session.config.player2Name;
    final duration = MatchViewModel.formatDuration(session.elapsedSeconds);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              CourtColors.gold.withValues(alpha: 0.16),
              CourtColors.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: CourtColors.gold.withValues(alpha: 0.5),
            width: 1.4,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: CourtColors.gold,
              size: 52,
            ),
            const SizedBox(height: 8),
            Text(
              strings.matchComplete,
              style: const TextStyle(
                color: CourtColors.gold,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              winnerName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CourtColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${strings.durationLabel}: $duration',
              style: const TextStyle(
                color: CourtColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => widget.viewModel.shareMatchResult(
                      config: session.config,
                      snapshot: session.current,
                      durationSeconds: session.elapsedSeconds,
                    ),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(strings.shareResult),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showStatsSheet,
                    icon: const Icon(Icons.bar_chart_rounded, size: 18),
                    label: Text(strings.stats),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.viewModel.rematch,
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: Text(strings.rematch),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      widget.viewModel.discardActiveMatch();
                      widget.onGoToSetup();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(strings.newMatchBtn),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControlBar(
    ActiveMatchSession session,
    AppStrings strings,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: CourtColors.surface,
        border: Border(top: BorderSide(color: CourtColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: session.canUndo ? widget.viewModel.undo : null,
              icon: const Icon(Icons.undo_rounded, size: 20),
              label: Text(
                strings.undo,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: session.canRedo ? widget.viewModel.redo : null,
              child: const Icon(Icons.redo_rounded, size: 20),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: _showStatsSheet,
              icon: const Icon(
                Icons.bar_chart_rounded,
                size: 20,
                color: CourtColors.volt,
              ),
              label: Text(
                strings.stats,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalloutBadge extends StatelessWidget {
  const _CalloutBadge({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTagButton extends StatelessWidget {
  const _QuickTagButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? color.withValues(alpha: 0.22) : CourtColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? color : CourtColors.border,
              width: active ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? color : CourtColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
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

class _PlayerTapCard extends StatelessWidget {
  const _PlayerTapCard({
    required this.name,
    required this.pointLabel,
    required this.isServing,
    required this.isSecondServe,
    required this.servingLabel,
    required this.secondServeLabel,
    required this.actionLabel,
    required this.showProActions,
    required this.winnerLabel,
    required this.errorLabel,
    required this.accent,
    required this.onScorePoint,
    required this.onWinner,
    required this.onUnforcedError,
  });

  final String name;
  final String pointLabel;
  final bool isServing;
  final bool isSecondServe;
  final String servingLabel;
  final String secondServeLabel;
  final String actionLabel;
  final bool showProActions;
  final String winnerLabel;
  final String errorLabel;
  final Color accent;
  final VoidCallback onScorePoint;
  final VoidCallback onWinner;
  final VoidCallback onUnforcedError;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactCard = constraints.maxHeight < 185;
        final ultraCompact = constraints.maxHeight < 110;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: isServing ? 0.18 : 0.08),
                CourtColors.surface,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(
              color: isServing
                  ? accent.withValues(alpha: 0.85)
                  : CourtColors.border,
              width: isServing ? 2 : 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Main giant point tap zone
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onScorePoint,
                    splashColor: accent.withValues(alpha: 0.25),
                    highlightColor: accent.withValues(alpha: 0.12),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        ultraCompact ? 6 : 12,
                        ultraCompact ? 4 : (compactCard ? 8 : 12),
                        ultraCompact ? 6 : 12,
                        showProActions ? 6 : (ultraCompact ? 4 : 12),
                      ),
                      child: Column(
                        children: [
                          if (!compactCard)
                            SizedBox(
                              height: 22,
                              child: isServing
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const TennisBallDot(
                                          size: 9,
                                          active: true,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            isSecondServe
                                                ? secondServeLabel
                                                : servingLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isSecondServe
                                                  ? CourtColors.clay
                                                  : CourtColors.volt,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.7,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          if (!ultraCompact) ...[
                            SizedBox(height: compactCard ? 0 : 4),
                            Text(
                              name,
                              maxLines: compactCard ? 1 : 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: CourtColors.textPrimary,
                                fontSize: compactCard ? 13 : 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical:
                                      ultraCompact ? 0 : (compactCard ? 2 : 4),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    pointLabel,
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 66,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              vertical:
                                  ultraCompact ? 3 : (compactCard ? 6 : 10),
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(
                                compactCard ? 10 : 14,
                              ),
                            ),
                            child: Text(
                              actionLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF0A1404),
                                fontSize:
                                    ultraCompact ? 11 : (compactCard ? 12 : 14),
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Per-player one-tap Winner & Unforced Error buttons (Pro Stats mode only)
              if (showProActions && !ultraCompact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MiniCardAction(
                          label: winnerLabel,
                          icon: Icons.star_rounded,
                          color: CourtColors.emerald,
                          onTap: onWinner,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MiniCardAction(
                          label: errorLabel,
                          icon: Icons.error_outline_rounded,
                          color: CourtColors.danger,
                          onTap: onUnforcedError,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniCardAction extends StatelessWidget {
  const _MiniCardAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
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
