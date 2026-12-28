import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../domain/models/tennis_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/court_widgets.dart';
import '../../match/view_models/match_view_model.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.viewModel});

  final MatchViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final strings = viewModel.strings;
        final items = viewModel.history;

        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: CourtColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: CourtColors.border),
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      color: CourtColors.textMuted,
                      size: 46,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.noHistoryTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: CourtColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.noHistorySub,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: CourtColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return Center(
                child: TextButton.icon(
                  onPressed: () => _confirmClearAll(context),
                  style: TextButton.styleFrom(
                    foregroundColor: CourtColors.textMuted,
                  ),
                  icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                  label: Text(strings.clearAllHistory),
                ),
              );
            }
            final match = items[index];
            return _HistoryMatchCard(
              match: match,
              viewModel: viewModel,
              onInspect: () => _openStats(context, match),
              onShare: () => viewModel.shareMatchResult(
                config: match.config,
                snapshot: match.finalSnapshot,
                durationSeconds: match.durationSeconds,
              ),
              onDelete: () => viewModel.deleteHistoryMatch(match.id),
            );
          },
        );
      },
    );
  }

  void _openStats(BuildContext context, CompletedMatch match) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: CourtColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatsComparisonSheet(
        config: match.config,
        snapshot: match.finalSnapshot,
        durationSeconds: match.durationSeconds,
        strings: viewModel.strings,
        onShare: () => viewModel.shareMatchResult(
          config: match.config,
          snapshot: match.finalSnapshot,
          durationSeconds: match.durationSeconds,
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final strings = viewModel.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CourtColors.surface,
        title: Text(strings.clearAllHistory),
        content: Text(
          strings.clearHistoryConfirm,
          style: const TextStyle(color: CourtColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CourtColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await viewModel.clearAllHistory();
    }
  }
}

class _HistoryMatchCard extends StatelessWidget {
  const _HistoryMatchCard({
    required this.match,
    required this.viewModel,
    required this.onInspect,
    required this.onShare,
    required this.onDelete,
  });

  final CompletedMatch match;
  final MatchViewModel viewModel;
  final VoidCallback onInspect;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = viewModel.strings;
    final dateStr = DateFormat('MMM d, yyyy • HH:mm').format(match.finishedAt);
    final durationStr = MatchViewModel.formatDuration(match.durationSeconds);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onInspect,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$dateStr  •  $durationStr',
                      style: const TextStyle(
                        color: CourtColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onShare,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.share_rounded,
                      size: 18,
                      color: CourtColors.volt,
                    ),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: CourtColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              BroadcastScoreTable(
                config: match.config,
                snapshot: match.finalSnapshot,
                compact: true,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: CourtColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      strings.compactFormatSummary(match.config),
                      style: const TextStyle(
                        color: CourtColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.stats,
                        style: const TextStyle(
                          color: CourtColors.volt,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: CourtColors.volt,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
