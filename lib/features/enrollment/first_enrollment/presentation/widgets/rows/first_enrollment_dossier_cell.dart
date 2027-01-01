import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// D7 : l'état du dossier (une pastille) et ce qui manque ; un brouillon dit
/// son étape et son ancienneté. [withGuardian] ajoute « Sans tuteur » quand
/// le tuteur n'a pas sa colonne .
class FeDossierCell extends StatelessWidget {
  final FirstEnrollmentRow row;
  final DateTime today;
  final bool withGuardian;

  const FeDossierCell({
    super.key,
    required this.row,
    required this.today,
    this.withGuardian = false,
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
              // Q17 (v2.2) : la corbeille serre la colonne à 1280 ; le
              // badge passe sur deux lignes plutôt que d'être coupé.
              maxLines: 2,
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
