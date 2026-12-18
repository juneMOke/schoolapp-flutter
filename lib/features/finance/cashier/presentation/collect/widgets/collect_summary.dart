import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_amount_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le récapitulatif (R7) : une ligne par tranche cochée, « À recevoir » par
/// devise payée — jamais additionnées —, « À rendre au parent », puis
/// « Encaisser » ou la raison qui le retient.
class CollectSummary extends StatelessWidget {
  final String studentName;
  final CollectPlan plan;

  /// Ce que le tiroir verra (aperçu du guichet) ; à défaut, la somme des
  /// lignes.
  final CollectCash? cash;
  final Color Function(String feeKey) edgeOf;

  /// Le moyen (espèces / mobile money), posé en tête.
  final Widget? method;

  /// Espèces : l'argent posé par devise, pour la monnaie à rendre (local).
  final Map<String, int>? given;
  final void Function(String currency, int? cents)? onGiven;

  /// La raison qui retient « Encaisser » ; `null` = actif.
  final String? blocked;
  final VoidCallback onSubmit;

  const CollectSummary({
    super.key,
    required this.studentName,
    required this.plan,
    this.cash,
    this.method,
    this.given,
    this.onGiven,
    required this.edgeOf,
    required this.blocked,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receive = cash?.collected ?? plan.toReceive;
    final change = cash == null
        ? plan.changeCdfCents
        : cash!.changeGiven?.amountInCents ?? 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.bleuArdoise,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.finCollectSummary,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.insOcre,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    studentName,
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.textOnDark,
                      fontFamily: AppTypography.displayMedium.fontFamily,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (method case final m?) ...[
                    m,
                    const SizedBox(height: AppSpacing.md),
                  ],
                  for (final o in plan.outcomes) _line(o),
                  if (!plan.isEmpty) const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.finCollectToReceive,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (receive.isEmpty)
                    _big(const Money(0, CurrencyCode.usd), AppColors.textMuted),
                  for (final m in receive.entries)
                    _big(
                      m,
                      m.currency == CurrencyCode.cdf
                          ? AppColors.vertSavane
                          : AppColors.bleuArdoise,
                    ),
                  if (given != null && onGiven != null)
                    for (final m in receive.entries)
                      _GivenField(
                        due: m,
                        given: given![m.currency],
                        onChanged: (c) => onGiven!(m.currency, c),
                      ),
                  if (change > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.finCollectToGiveBack,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    _big(Money(change, CurrencyCode.cdf), AppColors.terreCuite),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  EteeloButton.primary(
                    label: l10n.finCollectSubmit,
                    icon: Icons.check_circle_outline,
                    size: EteeloButtonSize.regular,
                    onPressed: blocked == null ? onSubmit : null,
                  ),
                  if (blocked case final reason?) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      reason,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(CollectOutcome o) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Container(
          width: AppDimensions.kubaBannerTileEdge,
          height: AppSpacing.md,
          decoration: BoxDecoration(
            color: edgeOf(o.line.fee.key),
            borderRadius: AppRadius.brSm,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            o.line.fee.installments.length > 1
                ? '${o.line.fee.name} · ${o.line.installment.label}'
                : o.line.fee.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          MoneyFormat.compact(Money(o.receivedCents, o.line.payIn)),
          style: AppTypography.labelMedium.copyWith(
            color: o.line.converted
                ? AppColors.vertSavane
                : AppColors.bleuArdoise,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _big(Money m, Color ink) => EtCountUp(
    value: m.amountInCents,
    // Un montant rond défile par unités entières (comme le bandeau du compte).
    format: (v) => MoneyFormat.compact(
      Money(
        m.amountInCents % 100 == 0 ? (v / 100).round() * 100 : v.round(),
        m.currency,
      ),
    ),
    style: AppTypography.headlineMedium.copyWith(
      color: ink,
      fontWeight: FontWeight.w800,
    ),
  );
}

/// « Argent donné » dans une devise et ce qu'il donne : la monnaie à rendre,
/// ou ce qui manque. Rien ne part au serveur (§2.5).
class _GivenField extends StatelessWidget {
  final Money due;
  final int? given;
  final ValueChanged<int?> onChanged;

  const _GivenField({
    required this.due,
    required this.given,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final g = given;
    final diff = g == null ? null : g - due.amountInCents;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CollectAmountField(
            label: l10n.finCollectGiven,
            currency: due.currency,
            cents: g,
            onChanged: onChanged,
          ),
          if (diff != null && diff != 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                diff > 0
                    ? '${l10n.finCollectChangeDue} · '
                          '${MoneyFormat.compact(Money(diff, due.currency))}'
                    : l10n.finCollectGivenShort(
                        MoneyFormat.compact(Money(-diff, due.currency)),
                      ),
                style: AppTypography.labelLarge.copyWith(
                  color: diff > 0 ? AppColors.terreCuite : AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
