import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une section de la page agent : sa teinte, son titre et la phrase qui dit
/// ce qu'on y trouve.
class StaffStepStyle {
  final Color color;

  /// Le voile de l'en-tête des blocs.
  final Color soft;
  final IconData icon;

  const StaffStepStyle._(this.color, this.soft, this.icon);

  static const List<StaffStepStyle> _steps = [
    StaffStepStyle._(
      AppColors.bleuArdoise,
      AppColors.bleuArdoiseSoft,
      Icons.person_outline,
    ),
    StaffStepStyle._(
      AppColors.vertSavane,
      AppColors.staffConventionneSoft,
      Icons.place_outlined,
    ),
    StaffStepStyle._(
      AppColors.terreCuite,
      AppColors.staffStepJobSoft,
      Icons.work_outline,
    ),
    StaffStepStyle._(
      AppColors.staffStepDocuments,
      AppColors.staffStepDocumentsSoft,
      Icons.school_outlined,
    ),
  ];

  static StaffStepStyle of(int step) => _steps[step.clamp(0, 3)];

  static List<String> titles(AppLocalizations l10n) => [
    l10n.staffStepIdentity,
    l10n.staffStepAddress,
    l10n.staffStepJob,
    l10n.staffStepDocuments,
  ];

  static String phrase(AppLocalizations l10n, int step) => switch (step) {
    0 => l10n.hrAgentIdentityPhrase,
    1 => l10n.hrAgentAddressPhrase,
    2 => l10n.hrAgentJobPhrase,
    _ => l10n.hrAgentDocumentsPhrase,
  };
}
