import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/match_config.dart';
import '../../../../domain/models/tennis_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/court_widgets.dart';
import '../../match/view_models/match_view_model.dart';
import '../view_models/setup_view_model.dart';

enum _ExpandedRule {
  sets,
  deuce,
  games,
  tiebreak,
  finalSet,
  mode,
}

class SetupView extends StatefulWidget {
  const SetupView({
    super.key,
    required this.setupViewModel,
    required this.matchViewModel,
    required this.onStartMatch,
    required this.onResumeMatch,
  });

  final SetupViewModel setupViewModel;
  final MatchViewModel matchViewModel;
  final VoidCallback onStartMatch;
  final VoidCallback onResumeMatch;

  @override
  State<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends State<SetupView> {
  late final TextEditingController _p1Controller;
  late final TextEditingController _p2Controller;
  _ExpandedRule? _expandedRule;

  @override
  void initState() {
    super.initState();
    _p1Controller = TextEditingController(
      text: widget.setupViewModel.config.player1Name == 'Player 1'
          ? ''
          : widget.setupViewModel.config.player1Name,
    );
    _p2Controller = TextEditingController(
      text: widget.setupViewModel.config.player2Name == 'Player 2'
          ? ''
          : widget.setupViewModel.config.player2Name,
    );
  }

  @override
  void dispose() {
    _p1Controller.dispose();
    _p2Controller.dispose();
    super.dispose();
  }

  void _toggleRule(_ExpandedRule rule) {
    setState(() {
      _expandedRule = _expandedRule == rule ? null : rule;
    });
  }

  void _collapseRule() {
    setState(() => _expandedRule = null);
  }

  void _handleSwapPlayers() {
    final p1Text = _p1Controller.text;
    final p2Text = _p2Controller.text;
    _p1Controller.text = p2Text;
    _p2Controller.text = p1Text;
    widget.setupViewModel.setPlayer1Name(p2Text);
    widget.setupViewModel.setPlayer2Name(p1Text);
    widget.setupViewModel.setInitialServer(
      widget.setupViewModel.config.initialServer.other,
    );
  }

  void _handleStart() {
    widget.setupViewModel.setPlayer1Name(_p1Controller.text);
    widget.setupViewModel.setPlayer2Name(_p2Controller.text);
    widget.onStartMatch();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable:
          Listenable.merge([widget.setupViewModel, widget.matchViewModel]),
      builder: (context, _) {
        final strings = widget.matchViewModel.strings;
        final config = widget.setupViewModel.config;
        final active = widget.matchViewModel.activeSession;

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                children: [
                  if (active != null && !active.current.isMatchOver) ...[
                    _ResumeMatchBanner(
                      session: active,
                      strings: strings,
                      onResume: widget.onResumeMatch,
                      onDiscard: () =>
                          widget.matchViewModel.discardActiveMatch(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _SectionHeader(
                    icon: Icons.people_alt_rounded,
                    title: strings.playersSection,
                  ),
                  const SizedBox(height: 10),
                  _buildPlayersCard(config, strings),
                  const SizedBox(height: 18),
                  _SectionHeader(
                    icon: Icons.tune_rounded,
                    title: strings.matchOptionsTitle,
                  ),
                  const SizedBox(height: 10),
                  _buildAccordionRulesCard(config, strings),
                ],
              ),
            ),
            _buildStartFooter(config, strings),
          ],
        );
      },
    );
  }

  Widget _buildPlayersCard(MatchConfig config, AppStrings strings) {
    final isDoubles = config.mode == MatchMode.doubles;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PlayerInputRow(
              controller: _p1Controller,
              hint: isDoubles ? strings.team1Hint : strings.player1Hint,
              accent: CourtColors.volt,
              isInitialServer: config.initialServer == PlayerSide.player1,
              servesLabel: strings.servesFirst,
              onChanged: widget.setupViewModel.setPlayer1Name,
              onSelectServer: () =>
                  widget.setupViewModel.setInitialServer(PlayerSide.player1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(child: Divider(color: CourtColors.border)),
                  IconButton(
                    onPressed: _handleSwapPlayers,
                    tooltip: 'Swap',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.swap_vert_rounded,
                      color: CourtColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  const Expanded(child: Divider(color: CourtColors.border)),
                ],
              ),
            ),
            _PlayerInputRow(
              controller: _p2Controller,
              hint: isDoubles ? strings.team2Hint : strings.player2Hint,
              accent: CourtColors.clay,
              isInitialServer: config.initialServer == PlayerSide.player2,
              servesLabel: strings.servesFirst,
              onChanged: widget.setupViewModel.setPlayer2Name,
              onSelectServer: () =>
                  widget.setupViewModel.setInitialServer(PlayerSide.player2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccordionRulesCard(MatchConfig config, AppStrings strings) {
    final setsValueLabel = config.superTiebreakOnly
        ? strings.superTbOnlyLabel
        : switch (config.bestOfSets) {
            1 => strings.oneSet,
            3 => strings.bestOf3,
            _ => strings.bestOf5,
          };

    final deuceValueLabel = config.deuceRule == DeuceRule.decidingPoint
        ? strings.decidingShort
        : strings.deuceShort;

    final gamesValueLabel = switch (config.gamesPerSet) {
      4 => strings.fast4Games,
      9 => strings.proSet9Games,
      _ => strings.standard6Games,
    };

    final tiebreakValueLabel = strings.tiebreakSummaryValue(config);
    final earlyTbScore = config.gamesPerSet - 1;
    final fullTbScore = config.gamesPerSet;

    final finalSetValueLabel = switch (config.finalSetFormat) {
      FinalSetFormat.superTiebreak => strings.superTiebreak10,
      FinalSetFormat.tiebreak7 => strings.tiebreak7Final,
      FinalSetFormat.regularSet => strings.fullSet,
    };

    final modeValueLabel =
        config.mode == MatchMode.doubles ? strings.doubles : strings.singles;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // 1. Sets (Default: 1 Set)
          _AccordionRuleRow(
            icon: Icons.layers_rounded,
            label: strings.setsFormatLabel,
            value: setsValueLabel,
            valueAccent: config.superTiebreakOnly
                ? CourtColors.hardCourtBlue
                : CourtColors.volt,
            expanded: _expandedRule == _ExpandedRule.sets,
            onToggle: () => _toggleRule(_ExpandedRule.sets),
            expandedContent: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                RuleChoiceChip(
                  label: strings.oneSet,
                  selected: !config.superTiebreakOnly && config.bestOfSets == 1,
                  onTap: () {
                    widget.setupViewModel.setSetsFormat(
                      bestOfSets: 1,
                      superTiebreakOnly: false,
                    );
                    _collapseRule();
                  },
                ),
                RuleChoiceChip(
                  label: strings.bestOf3,
                  selected: !config.superTiebreakOnly && config.bestOfSets == 3,
                  onTap: () {
                    widget.setupViewModel.setSetsFormat(
                      bestOfSets: 3,
                      superTiebreakOnly: false,
                    );
                    _collapseRule();
                  },
                ),
                RuleChoiceChip(
                  label: strings.bestOf5,
                  selected: !config.superTiebreakOnly && config.bestOfSets == 5,
                  onTap: () {
                    widget.setupViewModel.setSetsFormat(
                      bestOfSets: 5,
                      superTiebreakOnly: false,
                    );
                    _collapseRule();
                  },
                ),
                RuleChoiceChip(
                  label: strings.superTbOnlyLabel,
                  accent: CourtColors.hardCourtBlue,
                  selected: config.superTiebreakOnly,
                  onTap: () {
                    widget.setupViewModel.setSetsFormat(
                      bestOfSets: 1,
                      superTiebreakOnly: true,
                    );
                    _collapseRule();
                  },
                ),
              ],
            ),
          ),

          if (!config.superTiebreakOnly) ...[
            const Divider(height: 1, color: CourtColors.border),
            // 2. Deuce vs Deciding Point (Default: Deuce)
            _AccordionRuleRow(
              icon: Icons.bolt_rounded,
              label: strings.deuceRuleLabel,
              value: deuceValueLabel,
              valueAccent: config.deuceRule == DeuceRule.decidingPoint
                  ? CourtColors.clay
                  : CourtColors.volt,
              expanded: _expandedRule == _ExpandedRule.deuce,
              onToggle: () => _toggleRule(_ExpandedRule.deuce),
              expandedContent: Row(
                children: [
                  Expanded(
                    child: _DeuceOptionCard(
                      title: strings.advantageTitle,
                      subtitle: strings.advantageSub,
                      accent: CourtColors.volt,
                      selected: config.deuceRule == DeuceRule.advantage,
                      onTap: () {
                        widget.setupViewModel.setDeuceRule(DeuceRule.advantage);
                        _collapseRule();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DeuceOptionCard(
                      title: strings.decidingPointTitle,
                      subtitle: strings.decidingPointSub,
                      accent: CourtColors.clay,
                      selected: config.deuceRule == DeuceRule.decidingPoint,
                      onTap: () {
                        widget.setupViewModel
                            .setDeuceRule(DeuceRule.decidingPoint);
                        _collapseRule();
                      },
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: CourtColors.border),
            // 3. Games per Set (Default: 6)
            _AccordionRuleRow(
              icon: Icons.sports_tennis_rounded,
              label: strings.gamesPerSetLabel,
              value: gamesValueLabel,
              expanded: _expandedRule == _ExpandedRule.games,
              onToggle: () => _toggleRule(_ExpandedRule.games),
              expandedContent: Row(
                children: [
                  Expanded(
                    child: RuleChoiceChip(
                      label: strings.fast4Games,
                      selected: config.gamesPerSet == 4,
                      onTap: () {
                        widget.setupViewModel.setGamesPerSet(4);
                        _collapseRule();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RuleChoiceChip(
                      label: strings.standard6Games,
                      selected: config.gamesPerSet == 6,
                      onTap: () {
                        widget.setupViewModel.setGamesPerSet(6);
                        _collapseRule();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RuleChoiceChip(
                      label: strings.proSet9Games,
                      selected: config.gamesPerSet == 9,
                      onTap: () {
                        widget.setupViewModel.setGamesPerSet(9);
                        _collapseRule();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 1, color: CourtColors.border),
          // 4. Tie-break / Super Tie-break target (Default: 7 pts, or 10 pts in Super TB Only)
          _AccordionRuleRow(
            icon: Icons.scoreboard_rounded,
            label: config.superTiebreakOnly
                ? strings.superTbTargetLabel
                : strings.tiebreakRuleLabel,
            value: tiebreakValueLabel,
            valueAccent: config.superTiebreakOnly
                ? CourtColors.hardCourtBlue
                : CourtColors.volt,
            expanded: _expandedRule == _ExpandedRule.tiebreak,
            onToggle: () => _toggleRule(_ExpandedRule.tiebreak),
            expandedContent: config.superTiebreakOnly
                ? Row(
                    children: [
                      Expanded(
                        child: RuleChoiceChip(
                          label: strings.tb10Pts,
                          accent: CourtColors.hardCourtBlue,
                          selected: config.superTiebreakTarget == 10,
                          onTap: () {
                            widget.setupViewModel.setSuperTiebreakTarget(10);
                            _collapseRule();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RuleChoiceChip(
                          label: strings.tb7Pts,
                          accent: CourtColors.hardCourtBlue,
                          selected: config.superTiebreakTarget == 7,
                          onTap: () {
                            widget.setupViewModel.setSuperTiebreakTarget(7);
                            _collapseRule();
                          },
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.tiebreakPointsLabel,
                        style: const TextStyle(
                          color: CourtColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RuleChoiceChip(
                              label: strings.tb7Pts,
                              selected: config.tiebreakTarget == 7,
                              onTap: () =>
                                  widget.setupViewModel.setTiebreakTarget(7),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RuleChoiceChip(
                              label: strings.tb10Pts,
                              selected: config.tiebreakTarget == 10,
                              onTap: () =>
                                  widget.setupViewModel.setTiebreakTarget(10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        strings.tiebreakStartsAtLabel,
                        style: const TextStyle(
                          color: CourtColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RuleChoiceChip(
                              label: '$earlyTbScore-$earlyTbScore',
                              accent: CourtColors.hardCourtBlue,
                              selected: config.tiebreakAt == earlyTbScore,
                              onTap: () {
                                widget.setupViewModel
                                    .setTiebreakAt(earlyTbScore);
                                _collapseRule();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RuleChoiceChip(
                              label: '$fullTbScore-$fullTbScore',
                              accent: CourtColors.hardCourtBlue,
                              selected: config.tiebreakAt == fullTbScore,
                              onTap: () {
                                widget.setupViewModel
                                    .setTiebreakAt(fullTbScore);
                                _collapseRule();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          // 5. Final Set (shown ONLY when Best of 3 or Best of 5)
          if (!config.superTiebreakOnly && config.bestOfSets > 1) ...[
            const Divider(height: 1, color: CourtColors.border),
            _AccordionRuleRow(
              icon: Icons.emoji_events_rounded,
              label: strings.finalSetRuleLabel,
              value: finalSetValueLabel,
              valueAccent:
                  config.finalSetFormat == FinalSetFormat.superTiebreak
                      ? CourtColors.hardCourtBlue
                      : CourtColors.volt,
              expanded: _expandedRule == _ExpandedRule.finalSet,
              onToggle: () => _toggleRule(_ExpandedRule.finalSet),
              expandedContent: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  RuleChoiceChip(
                    label: strings.superTiebreak10,
                    accent: CourtColors.hardCourtBlue,
                    selected:
                        config.finalSetFormat == FinalSetFormat.superTiebreak,
                    onTap: () {
                      widget.setupViewModel
                          .setFinalSetFormat(FinalSetFormat.superTiebreak);
                      _collapseRule();
                    },
                  ),
                  RuleChoiceChip(
                    label: strings.tiebreak7Final,
                    accent: CourtColors.hardCourtBlue,
                    selected: config.finalSetFormat == FinalSetFormat.tiebreak7,
                    onTap: () {
                      widget.setupViewModel
                          .setFinalSetFormat(FinalSetFormat.tiebreak7);
                      _collapseRule();
                    },
                  ),
                  RuleChoiceChip(
                    label: strings.fullSet,
                    selected:
                        config.finalSetFormat == FinalSetFormat.regularSet,
                    onTap: () {
                      widget.setupViewModel
                          .setFinalSetFormat(FinalSetFormat.regularSet);
                      _collapseRule();
                    },
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 1, color: CourtColors.border),
          // 6. Singles / Doubles (Default: Singles)
          _AccordionRuleRow(
            icon: Icons.groups_rounded,
            label: strings.matchModeLabel,
            value: modeValueLabel,
            expanded: _expandedRule == _ExpandedRule.mode,
            onToggle: () => _toggleRule(_ExpandedRule.mode),
            expandedContent: Row(
              children: [
                Expanded(
                  child: RuleChoiceChip(
                    label: strings.singles,
                    selected: config.mode == MatchMode.singles,
                    onTap: () {
                      widget.setupViewModel.setMode(MatchMode.singles);
                      _collapseRule();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RuleChoiceChip(
                    label: strings.doubles,
                    selected: config.mode == MatchMode.doubles,
                    onTap: () {
                      widget.setupViewModel.setMode(MatchMode.doubles);
                      _collapseRule();
                    },
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: CourtColors.border),
          // 7. Quick Stats inline switch
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              secondary: const Icon(
                Icons.bar_chart_rounded,
                color: CourtColors.textSecondary,
                size: 19,
              ),
              value: config.trackStats,
              activeThumbColor: CourtColors.volt,
              activeTrackColor: CourtColors.voltDim,
              title: Text(
                strings.quickStatsShort,
                style: const TextStyle(
                  color: CourtColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                strings.quickStatsSimpleSub,
                style: const TextStyle(
                  color: CourtColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
              onChanged: widget.setupViewModel.setTrackStats,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartFooter(MatchConfig config, AppStrings strings) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: CourtColors.surface,
        border: Border(top: BorderSide(color: CourtColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.compactFormatSummary(config),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CourtColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _handleStart,
            icon: const Icon(Icons.sports_tennis_rounded, size: 22),
            label: Text(strings.startMatch),
          ),
        ],
      ),
    );
  }
}

class _AccordionRuleRow extends StatelessWidget {
  const _AccordionRuleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.expanded,
    required this.onToggle,
    required this.expandedContent,
    this.valueAccent = CourtColors.volt,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget expandedContent;
  final Color valueAccent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: expanded ? valueAccent : CourtColors.textSecondary,
                  size: 19,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: CourtColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: valueAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: valueAccent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          color: valueAccent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: valueAccent,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                  color: CourtColors.background.withValues(alpha: 0.45),
                  child: expandedContent,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ResumeMatchBanner extends StatelessWidget {
  const _ResumeMatchBanner({
    required this.session,
    required this.strings,
    required this.onResume,
    required this.onDiscard,
  });

  final ActiveMatchSession session;
  final AppStrings strings;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CourtColors.volt.withValues(alpha: 0.16),
            CourtColors.surfaceElevated,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CourtColors.volt.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.play_circle_fill_rounded,
            color: CourtColors.volt,
            size: 34,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.resumeMatch,
                  style: const TextStyle(
                    color: CourtColors.volt,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.config.player1Name} vs ${session.config.player2Name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CourtColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onDiscard,
            style: TextButton.styleFrom(foregroundColor: CourtColors.textMuted),
            child: Text(strings.discardBtn),
          ),
          FilledButton(
            onPressed: onResume,
            style: FilledButton.styleFrom(
              backgroundColor: CourtColors.volt,
              foregroundColor: const Color(0xFF0A1404),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(
              strings.resumeBtn,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: CourtColors.volt, size: 19),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: CourtColors.textPrimary,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _DeuceOptionCard extends StatelessWidget {
  const _DeuceOptionCard({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.14)
          : CourtColors.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : CourtColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: selected ? accent : CourtColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: CourtColors.textSecondary,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerInputRow extends StatelessWidget {
  const _PlayerInputRow({
    required this.controller,
    required this.hint,
    required this.accent,
    required this.isInitialServer,
    required this.servesLabel,
    required this.onChanged,
    required this.onSelectServer,
  });

  final TextEditingController controller;
  final String hint;
  final Color accent;
  final bool isInitialServer;
  final String servesLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onSelectServer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 44,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.next,
            style: const TextStyle(
              color: CourtColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onSelectServer,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: isInitialServer
                  ? CourtColors.voltDim
                  : CourtColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isInitialServer ? CourtColors.volt : CourtColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TennisBallDot(size: 10, active: isInitialServer),
                const SizedBox(width: 6),
                Text(
                  servesLabel,
                  style: TextStyle(
                    color: isInitialServer
                        ? CourtColors.volt
                        : CourtColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
