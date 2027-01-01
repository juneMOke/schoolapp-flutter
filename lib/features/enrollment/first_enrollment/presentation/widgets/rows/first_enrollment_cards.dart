import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cells.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_dossier_cell.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/fe_row_motion.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc E sous 600 de page : une carte par élève (même contenu que la
/// ligne). Case, avatar, nom, œil ; matricule et classe ; pastilles ;
/// imprimer et désactiver en bas à droite (ou « Reprendre »).
class FirstEnrollmentCards extends StatelessWidget {
  final List<FirstEnrollmentRow> rows;
  final DateTime today;
  final FeCheck? check;
  final FeRowCallbacks callbacks;
  final FirstEnrollmentHighlight? highlight;

  /// Les lignes arrivent en cascade (§6) ; une autre question (page, liste,
  /// tri, critère) la rejoue, une relecture non.
  final Object? replayKey;

  const FirstEnrollmentCards({
    super.key,
    required this.rows,
    required this.today,
    required this.check,
    required this.callbacks,
    this.highlight,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        FeRowMotion(
          index: i,
          enrollmentId: row.enrollmentId,
          highlight: highlight,
          replayKey: replayKey,
          child: _card(context, row),
        ),
      ],
    ],
  );

  Widget _card(BuildContext context, FirstEnrollmentRow row) {
    final l10n = AppLocalizations.of(context)!;
    final check = this.check;
    return Material(
      color: check != null && check.isSelected(row)
          ? DashboardTones.teinte(AppColors.bleuArdoise, feSoftPercent ~/ 2)
          : AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Un brouillon ne se reprend qu'avec le droit d'inscrire (U7).
        onTap: row.isDraft && !callbacks.canResume
            ? null
            : () => callbacks.onOpen(row),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (check != null)
                    SizedBox(
                      width: AppDimensions.feColCheck,
                      child: row.isSelectable
                          ? Checkbox(
                              value: check.isSelected(row),
                              semanticLabel: l10n.feSelectRow(row.lastName),
                              onChanged: (_) => check.onToggle(row),
                            )
                          : null,
                    ),
                  Expanded(
                    child: FeIdentity(
                      row: row,
                      meta: FirstEnrollmentRowText.meta(row, today, l10n),
                    ),
                  ),
                  if (!row.isDraft)
                    IconButton.filledTonal(
                      tooltip: l10n.feSeeFile,
                      onPressed: () => callbacks.onOpen(row),
                      icon: const Icon(Icons.visibility_outlined),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppDimensions.feColCheck,
                  top: AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FeMatricule(row: row),
                        Text(FirstEnrollmentRowText.classroom(row, l10n)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _DossierAndActions(
                      dossier: FeDossierCell(
                        row: row,
                        today: today,
                        withGuardian: true,
                      ),
                      actions: FeRowActions(
                        row: row,
                        callbacks: callbacks,
                        withEye: false,
                      ),
                      stacked: row.isDraft,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le dossier et les gestes de la carte (img04) : côte à côte tant que le
/// dossier garde [AppDimensions.feCardDossierMin] ; sinon, et toujours pour
/// « Reprendre », les gestes passent dessous, alignés à droite.
class _DossierAndActions extends StatelessWidget {
  final Widget dossier;
  final Widget actions;
  final bool stacked;

  const _DossierAndActions({
    required this.dossier,
    required this.actions,
    required this.stacked,
  });

  static const _squares = 2 * AppDimensions.minTouchTarget + AppSpacing.xs;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side =
          !stacked && box.maxWidth - _squares >= AppDimensions.feCardDossierMin;
      if (side) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: dossier),
            const SizedBox(width: AppSpacing.sm),
            actions,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: dossier),
          const SizedBox(height: AppSpacing.sm),
          Align(alignment: AlignmentDirectional.centerEnd, child: actions),
        ],
      );
    },
  );
}
