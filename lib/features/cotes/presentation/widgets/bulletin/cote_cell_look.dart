import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';

/// L'arrondi d'une case du bulletin.
const coteCellRadius = BorderRadius.all(
  Radius.circular(AppDimensions.coteCellRadius),
);

/// Six apparences. Le chiffre prend l'encre de sa note (`coteScoreInk`) ; une
/// frappe hors barème garde son rouge d'erreur, cadre et fond compris.
class CoteCellLook {
  final Color surface;
  final Color border;
  final Color ink;
  final double borderWidth;
  final bool dashed;

  const CoteCellLook({
    required this.surface,
    required this.border,
    required this.ink,
    this.borderWidth = 1,
    this.dashed = false,
  });

  factory CoteCellLook.of({
    required CoteCell? cell,
    required CoteColumn column,
    required bool focused,
    required bool changed,
    required bool empty,
    bool large = false,
    Color? scoreInk,
  }) {
    final exam = column.isExamen;
    if (cell?.isInvalid ?? false) {
      return const CoteCellLook(
        surface: AppColors.coteInvalidSurface,
        border: AppColors.error,
        ink: AppColors.error,
        borderWidth: AppDimensions.coteCellStrongBorder,
      );
    }
    if (focused) {
      return CoteCellLook(
        surface: AppColors.surfaceRaised,
        border: AppColors.bleuArdoise,
        ink: scoreInk ?? AppColors.bleuProfond,
        borderWidth: AppDimensions.coteCellStrongBorder,
      );
    }
    if (changed) {
      return CoteCellLook(
        surface: AppColors.coteChangedSurface,
        border: AppColors.coteChangedBorder,
        ink: scoreInk ?? AppColors.bleuProfond,
        borderWidth: AppDimensions.coteCellStrongBorder,
      );
    }
    // La grande case garde un cadre plein, même vide (maquette v2).
    if (empty && !large) {
      return const CoteCellLook(
        surface: AppColors.coteEmptySurface,
        border: AppColors.coteEmptyBorder,
        ink: AppColors.textMuted,
        dashed: true,
      );
    }
    final surface = exam ? AppColors.coteExamSurface : AppColors.surfaceRaised;
    final border = exam ? AppColors.coteExamBorder : AppColors.coteCellBorder;
    if (cell?.isCalculated ?? false) {
      return CoteCellLook(
        surface: surface,
        border: border,
        ink: scoreInk ?? AppColors.textSecondary,
        dashed: true,
      );
    }
    return CoteCellLook(
      surface: surface,
      border: border,
      ink: scoreInk ?? (exam ? AppColors.coteExamInk : AppColors.bleuProfond),
    );
  }
}
