import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_checks.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état d'une ligne (R7) : À saisir, Saisie, À vérifier avec « C'est juste »,
/// « De 0 à 20 », Absent, Dispensé, Verrouillée.
class CoteRowState extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteEleve eleve;

  const CoteRowState({super.key, required this.data, required this.eleve});

  /// Vrai si la ligne demande un geste : la liste du téléphone ne montre
  /// l'état que dans ce cas.
  static bool speaks(CoteCourseSheetData data, CoteEleve eleve) {
    final row = data.row(eleve);
    return row.status == CoteRowStatus.invalid ||
        row.status == CoteRowStatus.partial ||
        data.alert(eleve) != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final row = data.row(eleve);
    final alert = data.alert(eleve);
    if (alert != null) return _Alert(data: data, eleve: eleve, alert: alert);
    if (row.status == CoteRowStatus.invalid) return _invalid(l10n, row);
    if (data.locked) {
      return _Pill(
        icon: Icons.lock_outline,
        label: data.cours.arrete ? l10n.coteCourseStopped : l10n.coteRowLocked,
        ink: AppColors.textSecondary,
        surface: AppColors.bleuArdoiseSoft,
      );
    }
    final statut = row.statut;
    if (statut != null) {
      return _Pill(
        icon: Icons.person_off_outlined,
        label: statut == CoteStatut.absent
            ? l10n.coteRowAbsent
            : l10n.coteRowExempt,
        ink: AppColors.textSecondary,
        surface: AppColors.coteStatutSurface,
      );
    }
    return switch (row.status) {
      CoteRowStatus.complete => _Pill(
        icon: Icons.check_rounded,
        label: l10n.coteCourseStateEntered,
        ink: AppColors.vertSavane,
        surface: AppColors.coteEnteredSurface,
      ),
      CoteRowStatus.partial => _Pill(
        icon: Icons.timelapse_rounded,
        label: l10n.coteRowPartial,
        ink: AppColors.warningInk,
        surface: AppColors.coteBelowSoft,
      ),
      _ => _Pill(
        label: l10n.coteRowEmpty,
        ink: AppColors.textMutedAa,
        surface: AppColors.coteGridHeader,
      ),
    };
  }

  /// Hors barème, ou refusée par le serveur : la raison dans les deux cas.
  Widget _invalid(AppLocalizations l10n, CoteCourseEntry row) {
    for (final column in data.inputs) {
      final cell = data.state.cells.cell(
        eleve.studentId,
        data.cours.coursId,
        column.id,
      );
      if (cell == null || !cell.isInvalid) continue;
      final rejected = cell.invalidRaw == null;
      return _Pill(
        icon: Icons.close_rounded,
        label: rejected
            ? l10n.coteRowRejected
            : l10n.coteRowRange(column.maxFor(data.cours)),
        tooltip: rejected
            ? CoteLabels.rejection(l10n, cell.rejectionReason)
            : null,
        ink: AppColors.error,
        surface: AppColors.coteInvalidSurface,
      );
    }
    return const SizedBox.shrink();
  }
}

class _Alert extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteEleve eleve;
  final CoteAlert alert;

  const _Alert({required this.data, required this.eleve, required this.alert});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Pill(
            icon: Icons.warning_amber_rounded,
            label: l10n.coteRowCheck,
            ink: AppColors.warningInk,
            surface: AppColors.coteBelowSoft,
          ),
          Text(
            data.alertText(l10n, eleve, alert),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.warningInk,
            ),
          ),
          OutlinedButton(
            onPressed: () => context.read<CoteSaisieBloc>().add(
              CoteValuesConfirmed(alert.keys),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surfaceRaised,
              foregroundColor: AppColors.warningInk,
              minimumSize: Size(
                0,
                pointerTarget(context, AppDimensions.coteConfirmHeight),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: AppColors.warning),
              shape: const StadiumBorder(),
              textStyle: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(l10n.coteAlertConfirm),
          ),
        ],
      ),
    );
  }
}

/// La pastille d'état ; sans [icon], un point (« À saisir »).
class _Pill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String? tooltip;
  final Color ink;
  final Color surface;

  const _Pill({
    required this.label,
    required this.ink,
    required this.surface,
    this.icon,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final pill = DecoratedBox(
      decoration: BoxDecoration(color: surface, borderRadius: AppRadius.brPill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon == null
                ? Container(
                    width: AppDimensions.coteListDot,
                    height: AppDimensions.coteListDot,
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                  )
                : Icon(icon, size: AppDimensions.resultsFriseIcon, color: ink),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // Une pastille par état : elle surgit quand il change (M4).
    final shown = ResultsPop(key: ValueKey(label), child: pill);
    return tooltip == null ? shown : Tooltip(message: tooltip!, child: shown);
  }
}
