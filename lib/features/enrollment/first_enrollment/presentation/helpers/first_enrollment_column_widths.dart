import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Les largeurs des colonnes de la liste. La colonne Élève (`null`) prend
/// ce qui reste ; au-delà de [AppDimensions.feColStudentIdeal], la place
/// libre va d'abord, à parts égales, à Classe, Tuteur et Dossier
/// (jusqu'à [AppDimensions.feColGrowMax] chacune), pour que le tableau se
/// lise d'un bloc au lieu d'un nom isolé à gauche.
abstract final class FirstEnrollmentColumnWidths {
  static List<double?> of({
    required double maxWidth,
    required bool withCheck,
    required bool compact,
    required bool split,
    bool withDraft = false,
  }) {
    final actions = compact && !withDraft
        ? AppDimensions.feColActionsCompact
        : AppDimensions.feColActions;
    final growing = [
      if (split) AppDimensions.feColClassroom,
      if (!compact) AppDimensions.feColGuardian,
      AppDimensions.feColDossier,
    ];
    final fixed = [
      if (withCheck) AppDimensions.feColCheck,
      if (!compact) AppDimensions.feColMatricule,
      ...growing,
      actions,
    ].fold<double>(0, (sum, w) => sum + w);
    final room = maxWidth - 2 * AppSpacing.sm - fixed;
    final spare = compact ? 0.0 : room - AppDimensions.feColStudentIdeal;
    final grow = spare <= 0
        ? 0.0
        : (spare / growing.length).clamp(0.0, AppDimensions.feColGrowMax);
    double widen(double base) => base + grow;
    return [
      if (withCheck) AppDimensions.feColCheck,
      if (!compact) AppDimensions.feColMatricule,
      null,
      if (split) widen(AppDimensions.feColClassroom),
      if (!compact) widen(AppDimensions.feColGuardian),
      widen(AppDimensions.feColDossier),
      actions,
    ];
  }
}
