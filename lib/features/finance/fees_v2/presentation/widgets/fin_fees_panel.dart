import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';

/// Un panneau de la vue par classe : icône encadrée, titre, précision,
/// action à droite, puis un filet de la teinte du bloc qui s'efface.
class FinFeesPanel extends StatelessWidget {
  final IconData icon;

  /// Crème (les frais) plutôt que bleu (l'échéancier, la comparaison).
  final bool warm;
  final String title;
  final String subtitle;

  /// Une précision passagère (« Survol : … ») dessinée à la place de
  /// [subtitle], qui garde sa hauteur : rien ne bouge sous la souris.
  final String? passing;
  final Widget? action;
  final Widget child;

  const FinFeesPanel({
    super.key,
    required this.icon,
    this.warm = false,
    required this.title,
    required this.subtitle,
    this.passing,
    this.action,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => _build(c.maxWidth < AppBreakpoints.phoneNarrowMax),
  );

  Widget _build(bool compact) {
    final (ink, soft, border) = warm
        ? (
            AppColors.insOcre,
            AppColors.finFeesIconSoft,
            AppColors.finFeesIconBorder,
          )
        : (
            AppColors.bleuArdoise,
            AppColors.finFeesIconBlueSoft,
            AppColors.finFeesIconBlueBorder,
          );
    final action = this.action;
    final passing = this.passing;
    final note = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final head = Row(
      children: [
        Container(
          width: AppDimensions.finFeesPanelIcon,
          height: AppDimensions.finFeesPanelIcon,
          decoration: BoxDecoration(
            color: soft,
            borderRadius: AppRadius.brMd,
            border: Border.all(color: border),
          ),
          child: Icon(icon, size: AppDimensions.finFeesPanelGlyph, color: ink),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: FinFeesType.title),
              ),
              const SizedBox(height: AppDimensions.finFeesPillPadV),
              Stack(
                children: [
                  Visibility.maintain(
                    visible: passing == null,
                    child: Text(subtitle, style: note),
                  ),
                  if (passing != null)
                    Positioned.fill(
                      child: Text(
                        passing,
                        overflow: TextOverflow.ellipsis,
                        style: note,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (action != null && !compact) ...[
          const SizedBox(width: AppSpacing.md),
          action,
        ],
      ],
    );
    final side = compact ? AppSpacing.lg : AppDimensions.finFeesPanelPad;
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: EdgeInsets.fromLTRB(side, AppSpacing.md, side, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: head,
          ),
          if (action != null && compact)
            Align(alignment: AlignmentDirectional.centerStart, child: action),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: AppDimensions.finFeesPanelRule,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [border, border.withValues(alpha: 0)],
                stops: const [0, AppDimensions.finFeesPanelRuleStop],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
