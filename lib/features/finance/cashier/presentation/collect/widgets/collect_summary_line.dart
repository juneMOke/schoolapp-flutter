import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne du récapitulatif : barre du frais, nom court, montant dans la
/// devise payée ; un filet pointillé dessous. Elle glisse en apparaissant.
class CollectSummaryLine extends StatelessWidget {
  final CollectOutcome outcome;
  final Color edge;

  const CollectSummaryLine({
    super.key,
    required this.outcome,
    required this.edge,
  });

  @override
  Widget build(BuildContext context) {
    final line = outcome.line;
    return EtRiseIn(
      offset: const Offset(0, -AppSpacing.xs),
      duration: AppMotion.entrance,
      child: CustomPaint(
        foregroundPainter: const _DottedRule(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs + AppSpacing.xs / 2,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.kubaBannerTileEdge,
                height: AppSpacing.md,
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: AppRadius.brSm,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  CollectLook.short(outcome, AppLocalizations.of(context)!),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: CollectLook.text(AppColors.financeInk),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                MoneyFormat.compact(Money(outcome.receivedCents, line.payIn)),
                style: CollectLook.text(
                  CollectLook.ink(line.payIn),
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un grand montant du récapitulatif, qui défile jusqu'à sa valeur.
class CollectBigAmount extends StatelessWidget {
  final Money amount;
  final Color ink;

  const CollectBigAmount({super.key, required this.amount, required this.ink});

  @override
  Widget build(BuildContext context) => EtCountUp(
    value: amount.amountInCents,
    duration: AppMotion.emphasis,
    format: CollectLook.counting(amount.amountInCents, amount.currency),
    style: CollectLook.text(ink, weight: FontWeight.w700).copyWith(
      fontSize: AppDimensions.finCollectBig,
      height: AppDimensions.finCollectBigLine,
    ),
  );
}

class _DottedRule extends CustomPainter {
  const _DottedRule();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.border;
    const dash = AppDimensions.finCollectDash;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawRect(Rect.fromLTWH(x, size.height - 1, dash, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DottedRule old) => false;
}
