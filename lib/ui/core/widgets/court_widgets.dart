import 'package:material_ui/material_ui.dart';

import '../../../domain/models/match_config.dart';
import '../../../domain/models/tennis_models.dart';
import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

class TennisBallDot extends StatelessWidget {
  const TennisBallDot({super.key, this.size = 11, this.active = true});

  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? CourtColors.volt : Colors.transparent,
        border: Border.all(
          color: active ? CourtColors.volt : CourtColors.border,
          width: 1.5,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: CourtColors.volt.withValues(alpha: 0.55),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }
}

class BroadcastScoreTable extends StatelessWidget {
  const BroadcastScoreTable({
    super.key,
    required this.config,
    required this.snapshot,
    this.compact = false,
  });

  final MatchConfig config;
  final MatchSnapshot snapshot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final showCurrentSet = !snapshot.isMatchOver;
    final showRegularGames = showCurrentSet && !snapshot.isInSuperTiebreak;

    return Directionality(
      // Broadcast tennis scoreboards always read left-to-right for set progression.
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: CourtColors.surface,
          borderRadius: BorderRadius.circular(compact ? 14 : 20),
          border: Border.all(color: CourtColors.border, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeaderRow(
              showCurrentSet: showCurrentSet,
              showRegularGames: showRegularGames,
            ),
            const Divider(height: 1, color: CourtColors.border),
            _buildPlayerRow(
              side: PlayerSide.player1,
              name: config.player1Name,
              accent: CourtColors.volt,
              showCurrentSet: showCurrentSet,
              showRegularGames: showRegularGames,
            ),
            const Divider(height: 1, color: CourtColors.border),
            _buildPlayerRow(
              side: PlayerSide.player2,
              name: config.player2Name,
              accent: CourtColors.clay,
              showCurrentSet: showCurrentSet,
              showRegularGames: showRegularGames,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderRow({
    required bool showCurrentSet,
    required bool showRegularGames,
  }) {
    const labelStyle = TextStyle(
      color: CourtColors.textMuted,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 6 : 8,
      ),
      child: Row(
        children: [
          const Expanded(child: Text('PLAYER', style: labelStyle)),
          for (var i = 0; i < snapshot.completedSets.length; i++)
            SizedBox(
              width: snapshot.completedSets[i].isSuperTiebreak ? 42 : 34,
              child: Text(
                snapshot.completedSets[i].isSuperTiebreak ? 'STB' : 'S${i + 1}',
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ),
          if (showRegularGames)
            SizedBox(
              width: 38,
              child: Text(
                'S${snapshot.completedSets.length + 1}',
                textAlign: TextAlign.center,
                style: labelStyle.copyWith(color: CourtColors.volt),
              ),
            ),
          if (showCurrentSet)
            SizedBox(
              width: compact ? 48 : 58,
              child: Text(
                snapshot.isInSuperTiebreak
                    ? 'STB'
                    : (snapshot.isInTiebreak ? 'TB' : 'PTS'),
                textAlign: TextAlign.center,
                style: labelStyle.copyWith(
                  color: snapshot.isInTiebreak
                      ? CourtColors.hardCourtBlue
                      : CourtColors.volt,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow({
    required PlayerSide side,
    required String name,
    required Color accent,
    required bool showCurrentSet,
    required bool showRegularGames,
  }) {
    final isP1 = side == PlayerSide.player1;
    final isServing = !snapshot.isMatchOver && snapshot.currentServer == side;
    final isWinner = snapshot.isMatchOver && snapshot.winner == side;
    final currentGames =
        isP1 ? snapshot.currentP1Games : snapshot.currentP2Games;
    final pointStr = snapshot.pointLabel(side);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: isWinner
            ? accent.withValues(alpha: 0.12)
            : (isServing ? accent.withValues(alpha: 0.05) : Colors.transparent),
        borderRadius: isP1
            ? BorderRadius.zero
            : BorderRadius.vertical(
                bottom: Radius.circular(compact ? 14 : 20),
              ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: compact ? 22 : 28,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          if (!snapshot.isMatchOver) ...[
            TennisBallDot(size: compact ? 9 : 11, active: isServing),
            const SizedBox(width: 8),
          ] else if (isWinner) ...[
            const Icon(
              Icons.emoji_events_rounded,
              color: CourtColors.gold,
              size: 18,
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isWinner || !snapshot.isMatchOver
                    ? CourtColors.textPrimary
                    : CourtColors.textSecondary,
                fontSize: compact ? 15 : 17,
                fontWeight: isWinner || isServing
                    ? FontWeight.w800
                    : FontWeight.w600,
              ),
            ),
          ),
          for (final set in snapshot.completedSets)
            _buildCompletedSetCell(set: set, isP1: isP1),
          if (showRegularGames)
            SizedBox(
              width: 38,
              child: Text(
                '$currentGames',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CourtColors.textPrimary,
                  fontSize: compact ? 18 : 22,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          if (showCurrentSet)
            Container(
              width: compact ? 48 : 58,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: snapshot.isInTiebreak
                    ? CourtColors.hardCourtBlueDim
                    : CourtColors.surfaceBright,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: pointStr == 'AD'
                      ? CourtColors.volt
                      : (snapshot.isInTiebreak
                          ? CourtColors.hardCourtBlue.withValues(alpha: 0.5)
                          : CourtColors.border),
                ),
              ),
              child: Text(
                pointStr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: pointStr == 'AD'
                      ? CourtColors.volt
                      : (snapshot.isInTiebreak
                          ? CourtColors.hardCourtBlue
                          : CourtColors.volt),
                  fontSize: compact ? 18 : 22,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedSetCell({
    required SetScore set,
    required bool isP1,
  }) {
    final myGames = isP1 ? set.p1Games : set.p2Games;
    final oppGames = isP1 ? set.p2Games : set.p1Games;
    final wonSet = myGames > oppGames;
    final myTb = isP1 ? set.p1TiebreakPoints : set.p2TiebreakPoints;

    return SizedBox(
      width: set.isSuperTiebreak ? 42 : 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$myGames',
            style: TextStyle(
              color: wonSet ? CourtColors.textPrimary : CourtColors.textMuted,
              fontSize: compact ? 16 : 19,
              fontWeight: wonSet ? FontWeight.w800 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (set.hasTiebreakScore && !wonSet && myTb != null)
            Text(
              '$myTb',
              style: const TextStyle(
                color: CourtColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

class StatsComparisonSheet extends StatelessWidget {
  const StatsComparisonSheet({
    super.key,
    required this.config,
    required this.snapshot,
    required this.durationSeconds,
    required this.strings,
    this.onShare,
  });

  final MatchConfig config;
  final MatchSnapshot snapshot;
  final int durationSeconds;
  final AppStrings strings;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final p1 = snapshot.p1Stats;
    final p2 = snapshot.p2Stats;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: CourtColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.matchStatsTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: CourtColors.textPrimary,
                    ),
                  ),
                ),
                if (onShare != null)
                  FilledButton.tonalIcon(
                    onPressed: onShare,
                    style: FilledButton.styleFrom(
                      backgroundColor: CourtColors.surfaceBright,
                      foregroundColor: CourtColors.volt,
                    ),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(strings.shareResult),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            BroadcastScoreTable(
              config: config,
              snapshot: snapshot,
              compact: true,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    config.player1Name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CourtColors.volt,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    config.player2Name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: CourtColors.clay,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _StatBarRow(
              label: strings.totalPoints,
              leftValue: p1.pointsWon,
              rightValue: p2.pointsWon,
            ),
            if (config.trackStats ||
                p1.aces > 0 ||
                p2.aces > 0 ||
                p1.doubleFaults > 0 ||
                p2.doubleFaults > 0 ||
                p1.winners > 0 ||
                p2.winners > 0 ||
                p1.unforcedErrors > 0 ||
                p2.unforcedErrors > 0) ...[
              _StatBarRow(
                label: strings.firstServePctLabel,
                leftValue: p1.firstServePercent,
                rightValue: p2.firstServePercent,
                leftDisplay:
                    '${p1.firstServePercent}% (${p1.firstServesIn}/${p1.servePointsTotal})',
                rightDisplay:
                    '${p2.firstServePercent}% (${p2.firstServesIn}/${p2.servePointsTotal})',
              ),
              _StatBarRow(
                label: strings.acesLabel,
                leftValue: p1.aces,
                rightValue: p2.aces,
              ),
              _StatBarRow(
                label: strings.doubleFaultsLabel,
                leftValue: p1.doubleFaults,
                rightValue: p2.doubleFaults,
              ),
              _StatBarRow(
                label: strings.winnersLabel,
                leftValue: p1.winners,
                rightValue: p2.winners,
              ),
              _StatBarRow(
                label: strings.unforcedErrorsLabel,
                leftValue: p1.unforcedErrors,
                rightValue: p2.unforcedErrors,
              ),
            ],
            _StatBarRow(
              label: strings.breakPointsLabel,
              leftValue: p1.breakPointsWon,
              rightValue: p2.breakPointsWon,
              leftDisplay: '${p1.breakPointsWon}/${p1.breakPointsTotal}',
              rightDisplay: '${p2.breakPointsWon}/${p2.breakPointsTotal}',
            ),
            _StatBarRow(
              label: strings.serviceGamesLabel,
              leftValue: p1.serviceGamesWon,
              rightValue: p2.serviceGamesWon,
              leftDisplay: '${p1.serviceGamesWon}/${p1.serviceGamesTotal}',
              rightDisplay: '${p2.serviceGamesWon}/${p2.serviceGamesTotal}',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBarRow extends StatelessWidget {
  const _StatBarRow({
    required this.label,
    required this.leftValue,
    required this.rightValue,
    this.leftDisplay,
    this.rightDisplay,
  });

  final String label;
  final int leftValue;
  final int rightValue;
  final String? leftDisplay;
  final String? rightDisplay;

  @override
  Widget build(BuildContext context) {
    final total = leftValue + rightValue;
    final leftRatio = total == 0 ? 0.5 : leftValue / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                leftDisplay ?? '$leftValue',
                style: const TextStyle(
                  color: CourtColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: CourtColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                rightDisplay ?? '$rightValue',
                style: const TextStyle(
                  color: CourtColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 7,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    Expanded(
                      flex: (leftRatio * 1000).round().clamp(1, 999),
                      child: Container(
                        color: total == 0
                            ? CourtColors.surfaceBright
                            : CourtColors.volt,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      flex: ((1 - leftRatio) * 1000).round().clamp(1, 999),
                      child: Container(
                        color: total == 0
                            ? CourtColors.surfaceBright
                            : CourtColors.clay,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RuleChoiceChip extends StatelessWidget {
  const RuleChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent = CourtColors.volt,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.16)
          : CourtColors.surfaceElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : CourtColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? accent : CourtColors.textSecondary,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
