import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_level_picker.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_student_chip.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_stepper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne du panier. Retirée, elle glisse et s'efface avant que le panier
/// ne se resserre et que le total ne change (M10).
class PosCartLine extends StatefulWidget {
  final CartLine line;

  /// Ce qui sera remis plus tard.
  final int later;

  /// Les niveaux de l'année, par identifiant.
  final Map<String, String> levelLabels;

  /// Change à chaque ajout qui touche la ligne ; `null` : pas d'éclat.
  final Object? flash;
  final VoidCallback onPickStudent;
  final VoidCallback onClearStudent;
  final ValueChanged<String?> onLevel;
  final ValueChanged<int> onQuantity;

  /// La sortie commence ; `false` : la vente s'écrit, la ligne reste.
  final bool Function() onLeave;
  final VoidCallback onRemove;

  const PosCartLine({
    super.key,
    required this.line,
    required this.later,
    required this.levelLabels,
    required this.flash,
    required this.onPickStudent,
    required this.onClearStudent,
    required this.onLevel,
    required this.onQuantity,
    required this.onLeave,
    required this.onRemove,
  });

  @override
  State<PosCartLine> createState() => _PosCartLineState();
}

class _PosCartLineState extends State<PosCartLine> {
  bool _leaving = false;

  Future<void> _remove() async {
    if (_leaving || !widget.onLeave()) return;
    if (!etReduceMotion(context)) {
      setState(() => _leaving = true);
      await Future<void>.delayed(AppMotion.rowLeave);
      // Panier quitté pendant la sortie : le geste vaut quand même.
    }
    widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = widget.line;
    final needed = !line.isResolved;
    return EteeloRowLeave(
      leaving: _leaving,
      child: EteeloRowFlash(
        color: widget.flash == null ? null : AppColors.orDoux,
        trigger: widget.flash,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: needed ? AppColors.orDoux : AppColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _summary(l10n, line),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PosStudentChip(
                          student: line.beneficiary,
                          label: l10n.boutiquePosStudent,
                          needed: needed,
                          onPick: widget.onPickStudent,
                          onClear: widget.onClearStudent,
                        ),
                        if (line.article.requiresLevel &&
                            line.beneficiary == null)
                          PosLevelPicker(
                            line: line,
                            levelLabels: widget.levelLabels,
                            onLevel: widget.onLevel,
                          ),
                      ],
                    ),
                    BoutiqueStepper(
                      value: line.quantity,
                      semanticLabel: line.article.label,
                      onChanged: (value) =>
                          value < 1 ? _remove() : widget.onQuantity(value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(AppLocalizations l10n, CartLine line) {
    final unit = line.unitPriceInCents;
    final total = line.lineTotalInCents;
    final currency = line.article.currency;
    final size = line.size;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppDimensions.boutiquePosCardBar,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: BoutiqueFamilyStyle.accentOf(line.article.family),
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      line.article.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (size != null)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: EtTone.neutral.soft,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          child: Text(
                            articleSizeText(l10n, size),
                            style: AppTextStyles.badge.copyWith(
                              color: AppColors.financeInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Text.rich(
                  TextSpan(
                    text: unit == null
                        ? l10n.boutiquePosLineByLevel
                        : l10n.boutiquePosLinePrice(
                            line.quantity,
                            PosText.money(unit, currency),
                          ),
                    children: [
                      if (widget.later > 0)
                        TextSpan(
                          text: ' · ${l10n.boutiquePosLineLater(widget.later)}',
                          style: TextStyle(
                            color: EtTone.warn.strong,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            total == null ? PosText.none : PosText.money(total, currency),
            style: AppTypography.bodyMedium.copyWith(
              color: total == null ? EtTone.warn.strong : AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: IconButton(
              onPressed: _remove,
              tooltip: l10n.boutiquePosRemoveLine(line.article.label),
              icon: const Icon(
                Icons.close,
                size: AppDimensions.boutiquePosCardIcon,
              ),
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
