import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';

/// Une carte de la page d'un paiement : l'état en icône, une phrase, ce qu'elle
/// précise, les gestes à droite (dessous à l'étroit), puis son contenu.
class PaymentCard extends StatelessWidget {
  final PaymentLook look;
  final String title;
  final Widget? badge;
  final List<String> hints;

  /// L'encre des précisions : un motif de refus se lit en rouge.
  final Color hintInk;
  final Widget? actions;
  final Widget? child;

  const PaymentCard({
    super.key,
    required this.look,
    required this.title,
    this.badge,
    this.hints = const [],
    this.hintInk = AppColors.textSecondary,
    this.actions,
    this.child,
  });

  /// La part de la carte que les gestes prennent au plus.
  static const double _actionsShare = 0.62;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: LayoutBuilder(builder: _head),
          ),
          if (child case final child?) ...[
            const Divider(height: 1, color: AppColors.border),
            child,
          ],
        ],
      ),
    ),
  );

  Widget _head(BuildContext context, BoxConstraints box) {
    final texts = Row(
      children: [
        Container(
          width: AppDimensions.payCardMark,
          height: AppDimensions.payCardMark,
          decoration: BoxDecoration(
            color: look.soft,
            borderRadius: AppRadius.brMd,
          ),
          child: Icon(look.icon, color: look.ink, size: AppSpacing.xl),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ?badge,
                ],
              ),
              for (final hint in hints)
                Text(
                  hint,
                  style: AppTypography.bodySmall.copyWith(color: hintInk),
                ),
            ],
          ),
        ),
      ],
    );
    final actions = this.actions;
    if (actions == null) return texts;
    if (box.maxWidth < AppBreakpoints.detailCompactMax) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [texts, actions],
      );
    }
    return Row(
      children: [
        Expanded(child: texts),
        const SizedBox(width: AppSpacing.lg),
        // Les gestes passent à la ligne plutôt que d'écraser la phrase.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * _actionsShare),
          child: actions,
        ),
      ],
    );
  }
}
