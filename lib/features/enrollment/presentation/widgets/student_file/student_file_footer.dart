import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_sheet_action.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// F · Pied de la consultation (§4.6) : « Fermer » à gauche ; à droite la
/// Fiche d'inscription (contour, masquée sous 760 : l'icône de la barre la
/// porte) et « Modifier le dossier » (plein, terre cuite), « Modifier »
/// sous 760. Reste fixe pendant que la feuille défile.
class StudentFileFooter extends StatelessWidget {
  final VoidCallback onClose;

  /// `null` sans le droit de modifier (Q1).
  final VoidCallback? onEditAll;

  /// La fiche, quand le dossier en a une (dossier complété).
  final EnrollmentSheetAction? sheet;

  const StudentFileFooter({
    super.key,
    required this.onClose,
    this.onEditAll,
    this.sheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final full =
        MediaQuery.sizeOf(context).width >=
        AppBreakpoints.enrollmentDossierFooterFullMin;
    final sheet = this.sheet;
    final onEditAll = this.onEditAll;
    return Material(
      color: AppColors.surface,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: StudentFileSheetFrame(
              child: Row(
                children: [
                  EteeloButton.ghost(
                    label: l10n.studentFileClose,
                    fullWidth: false,
                    onPressed: onClose,
                  ),
                  const Spacer(),
                  if (full && sheet != null) ...[
                    sheet,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (onEditAll != null)
                    EteeloButton.primary(
                      label: full
                          ? l10n.studentFileEditAll
                          : l10n.studentFileEdit,
                      icon: Icons.edit_outlined,
                      fullWidth: false,
                      onPressed: onEditAll,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
