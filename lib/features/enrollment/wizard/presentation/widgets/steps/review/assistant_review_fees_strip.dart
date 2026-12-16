import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fee_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rappel des frais sous les cartes de Vérifier, montants en gras.
class AssistantReviewFeesStrip extends StatelessWidget {
  final AssistantState state;
  final VoidCallback onDetail;

  const AssistantReviewFeesStrip({
    super.key,
    required this.state,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levelId = state.form.target.levelId;
    if (levelId == null || state.tariffs == null) {
      return const SizedBox.shrink();
    }
    final summary = EnrollmentFeeSummary.of(
      tariffs: state.tariffs!,
      schoolLevelId: levelId,
    );
    if (summary.isEmpty) return const SizedBox.shrink();
    final cycle = state.structure
        .where((g) => g.group.id == state.form.target.levelGroupId)
        .firstOrNull
        ?.group
        .name;
    final due = summary.dueAtEnrollment.isEmpty
        ? l10n.asstReviewNone
        : formatMoneys(summary.dueAtEnrollment);
    final year = formatMoneys(summary.yearTotal);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.orDoux.withValues(alpha: 0.10),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.payments_outlined,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.asstStepFees,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              _boldParts(
                l10n.asstReviewFees(due, year, (cycle ?? '').toLowerCase()),
                [due, year],
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onDetail,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.asstStepFees,
              textStyle: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(l10n.asstFeesDetail),
          ),
        ],
      ),
    );
  }
}

/// Le texte, avec [strong] en gras là où ils apparaissent (les montants).
TextSpan _boldParts(String text, List<String> strong) {
  final spans = <TextSpan>[];
  var rest = text;
  while (rest.isNotEmpty) {
    final hits = [
      for (final s in strong)
        if (s.isNotEmpty && rest.contains(s)) (rest.indexOf(s), s),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (hits.isEmpty) {
      spans.add(TextSpan(text: rest));
      break;
    }
    final (at, hit) = hits.first;
    if (at > 0) spans.add(TextSpan(text: rest.substring(0, at)));
    spans.add(
      TextSpan(
        text: hit,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
    rest = rest.substring(at + hit.length);
  }
  return TextSpan(children: spans);
}
