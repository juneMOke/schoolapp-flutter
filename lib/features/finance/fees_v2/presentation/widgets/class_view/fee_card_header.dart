import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une carte de frais : nom, pastille de devise, « en une fois »
/// ou « n échéances », total, chevron (M8) — le tout replie la carte — et le
/// crayon (36 dessinés, cible de 48).
class FeeCardHeader extends StatelessWidget {
  final ClassFee fee;
  final Color amountInk;
  final bool collapsed;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;

  const FeeCardHeader({
    super.key,
    required this.fee,
    required this.amountInk,
    required this.collapsed,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onEdit = this.onEdit;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            expanded: !collapsed,
            hint: l10n.finFeesFoldA11y(fee.item.name),
            child: InkWell(
              onTap: onToggle,
              borderRadius: AppRadius.brMd,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                // Sous [AppDimensions.finFeesInstallmentStackMax], le total
                // passe sous le nom (360, texte ×1,3).
                child: LayoutBuilder(
                  builder: (context, c) => _title(
                    context,
                    l10n,
                    c.maxWidth <
                        AppDimensions.finFeesInstallmentStackMax -
                            AppDimensions.minTouchTarget,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onEdit == null)
          const SizedBox(width: AppSpacing.md)
        else
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.tight),
            child: _Pencil(
              tooltip: l10n.finFeesEditFeeA11y(fee.item.name),
              onPressed: onEdit,
            ),
          ),
      ],
    );
  }

  Widget _title(BuildContext context, AppLocalizations l10n, bool stacked) {
    final (pillBg, pillInk) = FinFeesTone.ofCurrency(fee.item.currency);
    final count = fee.installments.length;
    final amount = Text(
      FinFeesText.money(fee.total),
      style: AppTypography.titleMedium.copyWith(
        color: amountInk,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                fee.item.name,
                style: FinFeesType.title.copyWith(
                  fontSize: AppDimensions.finFeesFeeName,
                ),
              ),
              Wrap(
                spacing: AppSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FinFeesPill(
                    label: FinFeesText.currencyWord(fee.item.currency, l10n),
                    background: pillBg,
                    ink: pillInk,
                  ),
                  Text(
                    count <= 1
                        ? l10n.finFeesOnce
                        : l10n.finFeesInstallmentCount(count),
                    style: FinFeesType.note.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (stacked) amount,
            ],
          ),
        ),
        if (!stacked) ...[const SizedBox(width: AppSpacing.sm), amount],
        const SizedBox(width: AppSpacing.sm),
        AnimatedRotation(
          turns: collapsed ? AppDimensions.finFeesChevronHalfTurn : 0,
          duration: etDuration(context, AppMotion.chevronTurn),
          child: const Icon(
            Icons.keyboard_arrow_up_rounded,
            size: AppDimensions.finFeesChevron,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

class _Pencil extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const _Pencil({required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(AppDimensions.finFeesPencil),
      minimumSize: const Size.square(AppDimensions.finFeesPencil),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: AppColors.finFeesPencilSoft,
      side: const BorderSide(color: AppColors.finFeesNextBorder),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
    ),
    icon: const Icon(
      Icons.edit_outlined,
      size: AppDimensions.finFeesEditIcon,
      color: AppColors.terreCuite,
    ),
  );
}
