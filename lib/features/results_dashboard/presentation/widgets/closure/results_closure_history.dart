import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La trace des clôtures et réouvertures (A6) : la dernière, puis les plus
/// anciennes à la demande.
class ResultsClosureHistory extends StatefulWidget {
  final List<ResultsClosureEvent> events;

  const ResultsClosureHistory({super.key, required this.events});

  @override
  State<ResultsClosureHistory> createState() => _ResultsClosureHistoryState();
}

class _ResultsClosureHistoryState extends State<ResultsClosureHistory> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sorted = [...widget.events]
      ..sort((a, b) {
        final x = a.le, y = b.le;
        if (x == null || y == null) return 0;
        return y.compareTo(x);
      });
    if (sorted.isEmpty) return const SizedBox.shrink();
    final older = sorted.skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _line(context, l10n, sorted.first),
        if (older.isNotEmpty) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _open = !_open),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: AppDimensions.rdTabIcon,
              ),
              label: Text(l10n.rdOlderTraces(older.length)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                textStyle: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                padding: EdgeInsets.zero,
                minimumSize: Size(
                  0,
                  pointerTarget(context, AppDimensions.rdSplitHeight),
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          EteeloDisclosure(
            open: _open,
            child: Column(
              children: [for (final e in older) _line(context, l10n, e)],
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    ResultsClosureEvent e,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          e.geste == ResultsClosureGesture.cloture
              ? Icons.lock_outline_rounded
              : Icons.replay_rounded,
          size: AppDimensions.rdTilePad,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.tight),
        Expanded(
          child: Text(
            _text(context, l10n, e),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    ),
  );

  static String _text(
    BuildContext context,
    AppLocalizations l10n,
    ResultsClosureEvent e,
  ) {
    final day = e.le == null
        ? '—'
        : ResultsFormat.longDay(context, e.le!.toLocal());
    final who = e.auteur ?? '—';
    final what = e.cycles.isEmpty
        ? e.code
        : l10n.rtbHistoryCodeCycles(e.code, e.cycles.join(', '));
    final base = e.geste == ResultsClosureGesture.cloture
        ? l10n.rtbHistoryClosed(what, day, who)
        : l10n.rtbHistoryReopened(what, day, who);
    final motif = e.motif;
    return motif == null || motif.isEmpty
        ? base
        : l10n.rtbHistoryMotif(base, motif);
  }
}
