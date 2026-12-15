import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// D7 : l'état du dossier (une pastille) et ce qui manque ; un brouillon dit
/// son étape et son ancienneté. [withGuardian] ajoute « Sans tuteur » quand
/// le tuteur n'a pas sa colonne ; [withFees] les frais de l'année dessous.
class FeDossierCell extends StatelessWidget {
  final FirstEnrollmentRow row;
  final DateTime today;
  final bool withGuardian;
  final bool withFees;

  const FeDossierCell({
    super.key,
    required this.row,
    required this.today,
    this.withGuardian = false,
    this.withFees = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final small = AppTypography.bodySmall;
    final lines = <Widget>[];
    switch (row.state) {
      case DossierState.draft:
        final (step, total, label) = FirstEnrollmentRowText.draftStep(
          row,
          l10n,
        );
        lines
          ..add(
            fePill(
              Icons.edit_outlined,
              l10n.feDraftStep(step, total),
              AppColors.bleuArdoise,
            ),
          )
          ..add(
            Text(
              [
                label,
                ?FirstEnrollmentRowText.started(row, today, l10n),
              ].join(' · '),
              style: small.copyWith(color: AppColors.textMutedAa),
            ),
          );
      case DossierState.deactivated:
        lines.add(
          fePill(
            Icons.pause_circle_outline_rounded,
            l10n.insTdbDossierDeactivated,
            AppColors.textSecondary,
          ),
        );
      case DossierState.incomplete:
        lines
          ..add(
            fePill(
              Icons.error_outline_rounded,
              l10n.insTdbDossierIncomplete,
              AppColors.insOcre,
            ),
          )
          ..add(
            Text(
              l10n.insTdbMissingList(
                DossierGapLabels.join(l10n, row.gaps).toLowerCase(),
              ),
              style: small.copyWith(color: AppColors.insOcre),
            ),
          );
      case DossierState.complete:
        lines.add(
          fePill(
            Icons.check_rounded,
            l10n.insTdbDossierComplete,
            AppColors.success,
          ),
        );
    }
    if (withGuardian && row.isWithoutGuardian) {
      lines.add(
        fePill(
          Icons.person_off_outlined,
          l10n.insTdbGuardianWithout,
          AppColors.error,
        ),
      );
    }
    if (withFees) lines.add(FeFees(row: row, condensed: true));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          line,
        ],
      ],
    );
  }
}

/// Les frais de l'année (U1/U2, R9) : par devise, « Payés » et le montant,
/// ou « {reste} dus » et « {payé} payés sur {dû} » / « rien payé sur
/// {dû} ». Un brouillon : « après confirmation ». Rien sans créance.
///
/// [condensed] : sous l'état du dossier, dans la colonne « Dossier · Frais »
/// (img18, img20) — la seule pastille « {reste} dus » d'une dette ; rien
/// pour un élève soldé ni pour un brouillon.
class FeFees extends StatelessWidget {
  final FirstEnrollmentRow row;
  final bool condensed;
  const FeFees({super.key, required this.row, this.condensed = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final small = AppTypography.bodySmall;
    if (condensed) return _condensed(l10n);
    if (row.isDraft) {
      return Text(
        l10n.feFeesAfterConfirmation,
        style: small.copyWith(color: AppColors.textMutedAa),
      );
    }
    final lines = row.fees.byCurrency.where((l) => l.dueCents > 0).toList();
    if (lines.isEmpty) return const SizedBox.shrink();
    String money(int cents, String currency) =>
        MoneyFormat.compact(Money(cents, currency));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final l in lines) ...[
          if (l.status == FeeStatus.paid)
            fePill(
              Icons.check_circle_outline,
              l10n.feFeesPaid,
              AppColors.success,
            )
          else
            fePill(
              Icons.payments_outlined,
              l10n.feFeesDue(money(l.remainingCents, l.currency)),
              AppColors.error,
            ),
          Text(
            switch (l.status) {
              FeeStatus.paid => money(l.paidCents, l.currency),
              FeeStatus.partial => l10n.feFeesPaidOf(
                money(l.paidCents, l.currency),
                money(l.dueCents, l.currency),
              ),
              FeeStatus.nothingPaid => l10n.feFeesNothingPaid(
                money(l.dueCents, l.currency),
              ),
            },
            style: small.copyWith(
              color: AppColors.textMutedAa,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _condensed(AppLocalizations l10n) {
    final dues = [
      for (final l in row.fees.byCurrency)
        if (!row.isDraft && l.remainingCents > 0) l,
    ];
    if (dues.isEmpty) return const SizedBox.shrink();
    // Une seule pastille, les devises côte à côte (jamais additionnées) :
    // deux pastilles empilées doublaient la hauteur de la ligne.
    return fePill(
      Icons.payments_outlined,
      l10n.feFeesDue(
        dues
            .map(
              (l) => MoneyFormat.compact(Money(l.remainingCents, l.currency)),
            )
            .join(' · '),
      ),
      AppColors.error,
    );
  }
}
