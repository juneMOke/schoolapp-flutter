import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_card_header.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_installment_line.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_find_target.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_filet_box.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte d'un frais (fbm-card) : liseré de la teinte du frais, en-tête
/// repliable, ses échéances. Survol : la carte se soulève (M2) ; retrouvée :
/// défilement et halo (M3).
class FeeCard extends StatefulWidget {
  final ClassFee fee;
  final Color tone;
  final bool collapsed;
  final DateTime today;
  final FinFeesHighlight? highlight;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final ValueChanged<bool> onHover;

  const FeeCard({
    super.key,
    required this.fee,
    required this.tone,
    required this.collapsed,
    required this.today,
    required this.highlight,
    required this.onToggle,
    required this.onEdit,
    required this.onHover,
  });

  @override
  State<FeeCard> createState() => _FeeCardState();
}

class _FeeCardState extends State<FeeCard> {
  bool _hover = false;

  void _setHover(bool v) {
    if (_hover == v) return;
    setState(() => _hover = v);
    widget.onHover(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fee = widget.fee;
    final h = widget.highlight;
    final mine = h != null && h.feeItemId == fee.item.id;
    final total = fee.totalCents;
    final cdf = CurrencyCode.normalize(fee.item.currency) == CurrencyCode.cdf;
    final card = AnimatedContainer(
      duration: etDuration(context, AppMotion.standard),
      curve: AppMotion.easeOut,
      transform: Matrix4.translationValues(
        0,
        _hover ? -AppDimensions.finFeesCardLift : 0,
        0,
      ),
      child: FinFeesFiletBox(
        color: AppColors.surfaceRaised,
        border: AppColors.border,
        filet: widget.tone,
        filetWidth: AppDimensions.finFeesCardFilet,
        radius: AppRadius.brLg,
        padding: const EdgeInsets.all(AppSpacing.lg),
        shadow: [
          if (_hover)
            const BoxShadow(
              color: AppColors.gestureShadow,
              blurRadius: AppDimensions.finFeesCardShadowBlur,
              offset: Offset(0, AppDimensions.finFeesCardShadowY),
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FeeCardHeader(
              fee: fee,
              amountInk: cdf ? AppColors.vertSavane : AppColors.bleuProfond,
              collapsed: widget.collapsed,
              onToggle: widget.onToggle,
              onEdit: widget.onEdit,
            ),
            if (!widget.collapsed)
              for (final i in fee.installments) ...[
                const SizedBox(height: AppSpacing.sm),
                FinFeesFindTarget(
                  haloId: mine && h.rank == i.rank ? h.seq : null,
                  borderRadius: AppRadius.brMd,
                  child: FeeInstallmentLine(
                    rank: i.rank,
                    day: i.dueDay == null
                        ? '—'
                        : FinFeesText.longDay(i.dueDay!, l10n),
                    due: FeeScheduleRules.isDue(i, widget.today),
                    percent: total == 0
                        ? 0
                        : (i.amountInCents * 100 / total).round(),
                    amount: FinFeesText.money2(
                      i.amountInCents,
                      fee.item.currency,
                    ),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: FinFeesFindTarget(
        haloId: mine && h.rank == null ? h.seq : null,
        borderRadius: AppRadius.brLg,
        child: card,
      ),
    );
  }
}
