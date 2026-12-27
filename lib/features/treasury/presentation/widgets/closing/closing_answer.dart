import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La question de la clôture et ses deux grandes réponses (sémantique radio),
/// côte à côte ; l'une sous l'autre sur une popin étroite.
class ClosingAnswerPicker extends StatelessWidget {
  final String shownExpected;
  final ClosingAnswer? answer;
  final bool enabled;
  final ValueChanged<ClosingAnswer> onChanged;

  const ClosingAnswerPicker({
    super.key,
    required this.shownExpected,
    required this.answer,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final yes = _AnswerTile(
      icon: Icons.check,
      title: l10n.treasuryAnswerYes,
      hint: l10n.treasuryAnswerYesHint,
      tone: TreasuryTones.inflow,
      selected: answer == ClosingAnswer.matches,
      autofocus: true,
      onTap: enabled ? () => onChanged(ClosingAnswer.matches) : null,
    );
    final no = _AnswerTile(
      icon: Icons.close,
      title: l10n.treasuryAnswerNo,
      hint: l10n.treasuryAnswerNoHint,
      tone: TreasuryTones.outflow,
      selected: answer == ClosingAnswer.differs,
      onTap: enabled ? () => onChanged(ClosingAnswer.differs) : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.treasuryCloseQuestion(shownExpected),
          style: AppTypography.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          l10n.treasuryCloseQuestionHint,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, box) =>
              box.maxWidth < AppDimensions.treasuryAnswersTwoColumnsMin
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    yes,
                    const SizedBox(height: AppSpacing.sm),
                    no,
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: yes),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: no),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _AnswerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final TreasuryTone tone;
  final bool selected;
  final bool autofocus;
  final VoidCallback? onTap;

  const _AnswerTile({
    required this.icon,
    required this.title,
    required this.hint,
    required this.tone,
    required this.selected,
    required this.onTap,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.fast;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: AnimatedContainer(
        duration: duration,
        decoration: BoxDecoration(
          color: selected ? tone.soft : AppColors.surfaceRaised,
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: selected ? tone.ink : AppColors.border,
            width: 2,
          ),
          boxShadow: selected ? AppElevation.shadowCard : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            autofocus: autofocus,
            borderRadius: AppRadius.brMd,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: duration,
                    width: AppDimensions.treasuryAnswerDot,
                    height: AppDimensions.treasuryAnswerDot,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? tone.ink : tone.soft,
                    ),
                    child: Icon(
                      icon,
                      size: AppDimensions.financeRowIconSize,
                      color: selected ? AppColors.surfaceRaised : tone.ink,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: AppTypography.titleSmall.copyWith(
                            color: selected ? tone.ink : null,
                          ),
                        ),
                        Text(
                          hint,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
