import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'historique des clôtures et réouvertures, le plus récent d'abord :
/// « P4 clôturée le 12 avr. 2027 par M. Kalala ; motif : « … » ».
class ResultsClosureHistory extends StatelessWidget {
  final List<ResultsClosureEvent> events;

  const ResultsClosureHistory({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sorted = [...events]
      ..sort((a, b) {
        final x = a.le, y = b.le;
        if (x == null || y == null) return 0;
        return y.compareTo(x);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in sorted)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingXS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  e.geste == ResultsClosureGesture.cloture
                      ? Icons.lock_outline
                      : Icons.lock_open_outlined,
                  size: AppDimensions.rtbStatusIcon,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Text(
                    _text(context, l10n, e),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _text(
    BuildContext context,
    AppLocalizations l10n,
    ResultsClosureEvent e,
  ) {
    final day = e.le == null ? '—' : ResultsFormat.day(context, e.le!);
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
