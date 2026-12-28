import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La couleur, l'icône et le nom d'un cycle, partout sur la page.
class ClassDashCycleStyle {
  final Color tone;
  final Color ink;
  final Color soft;
  final IconData icon;

  const ClassDashCycleStyle._(this.tone, this.ink, this.soft, this.icon);

  static ClassDashCycleStyle of(CycleFamily family) => switch (family) {
    CycleFamily.maternelle => const ClassDashCycleStyle._(
      AppColors.clsDashMaternelle,
      AppColors.clsDashMaternelle,
      AppColors.clsDashMaternelleSoft,
      Icons.auto_awesome_outlined,
    ),
    CycleFamily.primaire => const ClassDashCycleStyle._(
      AppColors.clsDashPrimaire,
      AppColors.clsDashPrimaire,
      AppColors.clsDashPrimaireSoft,
      Icons.menu_book_outlined,
    ),
    CycleFamily.cteb => const ClassDashCycleStyle._(
      AppColors.clsDashCteb,
      AppColors.clsDashCteb,
      AppColors.clsDashCtebSoft,
      Icons.layers_outlined,
    ),
    CycleFamily.humanites => const ClassDashCycleStyle._(
      AppColors.clsDashHumanites,
      AppColors.clsDashHumanitesInk,
      AppColors.clsDashHumanitesSoft,
      Icons.school_outlined,
    ),
    CycleFamily.other => const ClassDashCycleStyle._(
      AppColors.bleuArdoise,
      AppColors.bleuArdoise,
      AppColors.bleuArdoiseSoft,
      Icons.category_outlined,
    ),
  };

  /// [name] est celui du référentiel : il ne sert qu'à un cycle hors des
  /// quatre familles.
  static String nameOf(
    CycleFamily family,
    String name,
    AppLocalizations l10n,
  ) => switch (family) {
    CycleFamily.maternelle => l10n.clsDashCycleMaternelle,
    CycleFamily.primaire => l10n.clsDashCyclePrimaire,
    CycleFamily.cteb => l10n.clsDashCycleCteb,
    CycleFamily.humanites => l10n.clsDashCycleHumanites,
    CycleFamily.other => name,
  };

  static String codeOf(
    CycleFamily family,
    String name,
    AppLocalizations l10n,
  ) => switch (family) {
    CycleFamily.maternelle => l10n.clsDashCodeMaternelle,
    CycleFamily.primaire => l10n.clsDashCodePrimaire,
    CycleFamily.cteb => l10n.clsDashCodeCteb,
    CycleFamily.humanites => l10n.clsDashCodeHumanites,
    CycleFamily.other => name,
  };
}
