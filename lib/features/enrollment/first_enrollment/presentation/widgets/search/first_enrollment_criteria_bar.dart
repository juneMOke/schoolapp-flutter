import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_text_link.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Critères : » puis une puce effaçable par critère posé, puis « Tout
/// effacer » (B, I5). Rien quand aucun critère n'est posé.
class FirstEnrollmentCriteriaBar extends StatelessWidget {
  final List<FeChip> chips;
  final FirstEnrollmentQuery query;
  final ValueChanged<FirstEnrollmentQuery> onQuery;

  const FirstEnrollmentCriteriaBar({
    super.key,
    required this.chips,
    required this.query,
    required this.onQuery,
  });

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.feCriteria,
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
        for (final chip in chips)
          ResultsFilterChip(
            label: chip.label,
            clearLabel: l10n.feChipRemove(chip.label),
            onClear: () => onQuery(chip.without),
          ),
        EteeloTextLink(
          label: l10n.feClearAll,
          underline: true,
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
          onPressed: () => onQuery(clearedQuery(query)),
        ),
      ],
    );
  }
}
