import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/motion/et_shine.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_given.dart';
import 'package:school_app_flutter/core/components/popins/kuba_head.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_resize.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_summary_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le récapitulatif (R7) : une ligne par frais coché, « À recevoir » par
/// devise payée — jamais additionnées —, « À rendre au parent », puis
/// « Encaisser » ou la raison qui le retient.
class CollectSummary extends StatelessWidget {
  final String studentName;
  final CollectPlan plan;

  /// Ce que le tiroir verra (aperçu du guichet) ; à défaut, la somme des
  /// lignes.
  final CollectCash? cash;
  final Color Function(String feeKey) edgeOf;

  /// L'argent posé par devise, pour la monnaie à rendre (local).
  final Map<String, int>? given;
  final void Function(String currency, int? cents)? onGiven;

  /// La raison qui retient « Encaisser » ; `null` = actif.
  final String? blocked;
  final VoidCallback onSubmit;

  /// Une correction : l'argent est déjà entré, il n'y a rien à redemander au
  /// parent ni de monnaie à calculer.
  final bool correcting;

  const CollectSummary({
    super.key,
    required this.studentName,
    required this.plan,
    this.cash,
    this.given,
    this.onGiven,
    required this.edgeOf,
    required this.blocked,
    required this.onSubmit,
    this.correcting = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppDimensions.rtbPanelRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KubaHead(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.finCollectHeadPadding,
                  vertical: AppDimensions.finCollectGap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KubaBannerOvertitle(l10n.finCollectSummary, caps: false),
                    Text(
                      studentName,
                      style: CollectLook.serif(
                        AppColors.kubaBannerOn,
                        AppDimensions.finCollectStepTitle,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.finCollectHeadPadding,
                  AppSpacing.md,
                  AppDimensions.finCollectHeadPadding,
                  AppSpacing.md,
                ),
                child: _content(context, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n) {
    final receive = cash?.collected ?? plan.toReceive;
    final change = cash == null
        ? plan.changeCdfCents
        : cash!.changeGiven?.amountInCents ?? 0;
    final caption = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              l10n.finCollectSummaryEmpty,
              textAlign: TextAlign.center,
              style: AppTypography.finance.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        CollectResize(
          child: Column(
            children: [
              for (final o in plan.outcomes)
                CollectSummaryLine(
                  key: ValueKey(o.line.key),
                  outcome: o,
                  edge: edgeOf(o.line.fee.key),
                ),
            ],
          ),
        ),
        if (!plan.isEmpty) const SizedBox(height: AppSpacing.md),
        Text(
          correcting ? l10n.finCorrectAmount : l10n.finCollectToReceive,
          style: caption,
        ),
        if (receive.isEmpty)
          Text(
            l10n.finCollectNoAmount,
            style:
                CollectLook.text(
                  AppColors.textMuted,
                  weight: FontWeight.w700,
                ).copyWith(
                  fontSize: AppDimensions.finCollectBig,
                  height: AppDimensions.finCollectBigLine,
                ),
          ),
        for (final m in CollectLook.ordered(receive.entries))
          CollectBigAmount(
            key: ValueKey(m.currency),
            amount: m,
            ink: CollectLook.ink(m.currency),
          ),
        if (change > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.finCollectToGiveBack, style: caption),
          CollectBigAmount(
            amount: Money(change, CurrencyCode.cdf),
            ink: AppColors.terreCuite,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        EtShine(
          enabled: blocked == null,
          borderRadius: AppRadius.brPill,
          child: KubaButton(
            label: correcting
                ? l10n.paymentCorrectionSubmit
                : l10n.finCollectSubmit,
            icon: Icons.check_circle_outline,
            height: AppDimensions.finCollectButton,
            fadedWhenDisabled: true,
            onPressed: blocked == null ? onSubmit : null,
          ),
        ),
        if (blocked case final reason?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            reason,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.boutiqueActesOchre,
            ),
          ),
        ],
        if (!correcting &&
            given != null &&
            onGiven != null &&
            receive.isNotEmpty)
          CollectGiven(due: receive, given: given!, onGiven: onGiven!),
      ],
    );
  }
}
