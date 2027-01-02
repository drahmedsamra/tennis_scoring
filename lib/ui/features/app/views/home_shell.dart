import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../history/views/history_view.dart';
import '../../match/view_models/match_view_model.dart';
import '../../match/views/scoreboard_view.dart';
import '../../setup/view_models/setup_view_model.dart';
import '../../setup/views/setup_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.matchViewModel,
    required this.setupViewModel,
  });

  final MatchViewModel matchViewModel;
  final SetupViewModel setupViewModel;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  void _openSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CourtColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ListenableBuilder(
        listenable: widget.matchViewModel,
        builder: (ctx, _) {
          final settings = widget.matchViewModel.settings;
          final strings = widget.matchViewModel.strings;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                  Text(
                    strings.settingsTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: CourtColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.translate_rounded,
                      color: CourtColors.volt,
                    ),
                    title: Text(
                      strings.languageLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ar', label: Text('عربي')),
                      ],
                      selected: {settings.languageCode},
                      onSelectionChanged: (selection) {
                        widget.matchViewModel.updateSettings(
                          settings.copyWith(languageCode: selection.first),
                        );
                      },
                    ),
                  ),
                  const Divider(color: CourtColors.border),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(
                      Icons.vibration_rounded,
                      color: CourtColors.volt,
                    ),
                    value: settings.hapticsEnabled,
                    activeThumbColor: CourtColors.volt,
                    activeTrackColor: CourtColors.voltDim,
                    title: Text(
                      strings.hapticsLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      strings.hapticsSub,
                      style: const TextStyle(
                        color: CourtColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    onChanged: (v) => widget.matchViewModel.updateSettings(
                      settings.copyWith(hapticsEnabled: v),
                    ),
                  ),
                  const Divider(color: CourtColors.border),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(
                      Icons.record_voice_over_rounded,
                      color: CourtColors.volt,
                    ),
                    value: settings.voiceEnabled,
                    activeThumbColor: CourtColors.volt,
                    activeTrackColor: CourtColors.voltDim,
                    title: Text(
                      strings.voiceUmpireLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      strings.voiceUmpireSub,
                      style: const TextStyle(
                        color: CourtColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    onChanged: (v) => widget.matchViewModel.updateSettings(
                      settings.copyWith(voiceEnabled: v),
                    ),
                  ),
                  const Divider(color: CourtColors.border),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: CourtColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CourtColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: CourtColors.emerald,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.offlinePrivacyTitle,
                                style: const TextStyle(
                                  color: CourtColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                strings.offlinePrivacySub,
                                style: const TextStyle(
                                  color: CourtColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.matchViewModel,
      builder: (context, _) {
        final strings = widget.matchViewModel.strings;
        final hasActiveMatch = widget.matchViewModel.activeSession != null &&
            !widget.matchViewModel.activeSession!.current.isMatchOver;

        final scaffold = Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: CourtColors.voltDim,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: CourtColors.volt.withValues(alpha: 0.6),
                    ),
                  ),
                  child: const Icon(
                    Icons.sports_tennis_rounded,
                    color: CourtColors.volt,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    strings.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: widget.matchViewModel.toggleLanguage,
                style: TextButton.styleFrom(
                  foregroundColor: CourtColors.volt,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  widget.matchViewModel.settings.isArabic ? 'EN' : 'عربي',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                onPressed: _openSettingsSheet,
                icon: const Icon(
                  Icons.settings_rounded,
                  color: CourtColors.textSecondary,
                ),
              ),
            ],
          ),
          body: !widget.matchViewModel.isInitialized
              ? const Center(
                  child: CircularProgressIndicator(color: CourtColors.volt),
                )
              : IndexedStack(
                  index: _tabIndex,
                  children: [
                    SetupView(
                      setupViewModel: widget.setupViewModel,
                      matchViewModel: widget.matchViewModel,
                      onStartMatch: () async {
                        await widget.matchViewModel.startNewMatch(
                          widget.setupViewModel.config,
                        );
                        if (mounted) {
                          setState(() => _tabIndex = 1);
                        }
                      },
                      onResumeMatch: () => setState(() => _tabIndex = 1),
                    ),
                    ScoreboardView(
                      viewModel: widget.matchViewModel,
                      onGoToSetup: () => setState(() => _tabIndex = 0),
                    ),
                    HistoryView(viewModel: widget.matchViewModel),
                  ],
                ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: CourtColors.surface,
              border: Border(top: BorderSide(color: CourtColors.border)),
            ),
            child: BottomNavigationBar(
              currentIndex: _tabIndex,
              onTap: (index) => setState(() => _tabIndex = index),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.tune_rounded),
                  label: strings.navNewMatch,
                ),
                BottomNavigationBarItem(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.scoreboard_rounded),
                      if (hasActiveMatch)
                        Positioned(
                          right: -3,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: CourtColors.volt,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: strings.navLive,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.history_rounded),
                  label: strings.navHistory,
                ),
              ],
            ),
          ),
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 560 || constraints.maxHeight < 680) {
              return scaffold;
            }
            return ColoredBox(
              color: const Color(0xFF040907),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 430,
                      maxHeight: 880,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: CourtColors.border,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.6),
                            blurRadius: 36,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: scaffold,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
