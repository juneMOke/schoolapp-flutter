import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe sœur : « ● 5e B 100 % ».
class ResultsFillSibling extends StatelessWidget {
  final ResultsClassFill classe;
  final bool selected;
  final VoidCallback onTap;

  const ResultsFillSibling({
    super.key,
    required this.classe,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final look = ResultsFillLook.of(
      AppLocalizations.of(context)!,
      classe.state,
    );
    final percent = classe.counts.percent;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.bleuProfond : AppColors.surfaceRaised,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.bleuProfond : AppColors.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(context, AppSpacing.xxl),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ResultsFillDot(
                    color: look.color,
                    text: classe.name,
                    style: AppTypography.labelMedium.copyWith(
                      color: selected
                          ? AppColors.kubaBannerOn
                          : AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.tight),
                  Text(
                    percent == null ? '—' : '$percent %',
                    style: AppTypography.bodySmall.copyWith(
                      color: selected
                          ? AppColors.kubaBannerOnMuted
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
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
