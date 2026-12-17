import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/student_charge_designation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une barre de progression arrondie (frais payés).
class DossierBar extends StatelessWidget {
  final double ratio;
  final Color fill;
  final Color track;
  final double height;

  const DossierBar({
    super.key,
    required this.ratio,
    required this.fill,
    required this.track,
    this.height = PdDim.feeBar,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brPill,
    child: SizedBox(
      height: height,
      child: LinearProgressIndicator(
        value: ratio.clamp(0.0, 1.0),
        backgroundColor: track,
        valueColor: AlwaysStoppedAnimation(fill),
      ),
    ),
  );
}

/// La bande d'une devise : « Payé 463 $ · Reste dû 347 $ · sur 810 $ ·
/// 57 % ».
class DossierFeeBand extends StatelessWidget {
  final DossierFeeTotal total;

  /// Montants et barre sur une ligne ; sinon la barre passe dessous.
  final bool inline;

  const DossierFeeBand({super.key, required this.total, required this.inline});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String m(int c) => DossierTexts.money(c, total.currency);
    Widget figure(String label, String value, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTypography.headlineMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
    final figures = Wrap(
      spacing: AppSpacing.lg,
      children: [
        figure(l10n.pdFeesPaid, m(total.paidCents), AppColors.vertSavane),
        figure(l10n.pdFeesRemaining, m(total.remainingCents), AppColors.error),
      ],
    );
    final bar = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.pdFeesOn(m(total.expectedCents)),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              l10n.pdPercent('${total.percent}'),
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        DossierBar(
          ratio: total.percent / 100,
          fill: AppColors.vertSavane,
          track: AppColors.border,
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.gestureDangerSoft.withValues(alpha: 0.5),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: PdTones.line(AppColors.error)),
      ),
      child: inline
          ? Row(
              children: [
                figures,
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: bar),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                figures,
                const SizedBox(height: AppSpacing.md),
                bar,
              ],
            ),
    );
  }
}

/// Une ligne du barème : libellé, montant, payé, état.
class DossierFeeLineRow extends StatelessWidget {
  final DossierFeeLine line;
  final bool wide;
  final bool divider;

  const DossierFeeLineRow({
    super.key,
    required this.line,
    required this.wide,
    required this.divider,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String m(int c) => DossierTexts.money(c, line.currency);
    final label = Text(
      feeDesignation(
        label: line.label,
        feeCode: line.feeCode,
        feeTariffCode: line.feeTariffCode,
        l10n: l10n,
      ),
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
    );
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final pill = DossierFeePill(state: line.state);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: AppColors.border))
            : null,
      ),
      child: wide
          ? Row(
              children: [
                Expanded(flex: 9, child: label),
                Expanded(
                  flex: 2,
                  child: Text(
                    m(line.expectedCents),
                    textAlign: TextAlign.end,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    l10n.pdFeeLinePaid(m(line.paidCents)),
                    textAlign: TextAlign.end,
                    style: muted.copyWith(
                      fontSize: AppTypography.bodyMedium.fontSize,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(alignment: Alignment.centerRight, child: pill),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label,
                      Text(
                        l10n.pdFeesPaidOf(
                          m(line.paidCents),
                          m(line.expectedCents),
                        ),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                pill,
              ],
            ),
    );
  }
}

/// Pastille Payé / Partiel / À payer.
class DossierFeePill extends StatelessWidget {
  final DossierFeeState state;

  const DossierFeePill({super.key, required this.state});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: state.fill,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      state.label(AppLocalizations.of(context)!),
      style: AppTypography.labelSmall.copyWith(
        color: state.ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
