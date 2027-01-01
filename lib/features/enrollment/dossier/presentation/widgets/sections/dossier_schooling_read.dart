import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_cells.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_schooling_boxes.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 3 en lecture (R9, D4) : l'année précédente (ou « Première
/// scolarisation », ou le pointillé), une flèche, puis la classe demandée
/// avec « Inscrit le {date} par {agent} ».
class DossierSchoolingRead extends StatelessWidget {
  final DossierFacts facts;
  final VoidCallback? onEdit;

  /// « Changer de classe » (G3), posé dans l'encadré « Classe demandée ».
  final Widget? targetAction;

  const DossierSchoolingRead({
    super.key,
    required this.facts,
    this.onEdit,
    this.targetAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final previous = _previous(l10n);
    final target = DossierTargetBox(facts: facts, action: targetAction);
    return LayoutBuilder(
      builder: (context, box) {
        if (!dossierWideCard(box.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              previous,
              const SizedBox(height: AppSpacing.md),
              target,
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: previous),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.bleuArdoise,
                ),
              ),
              Expanded(child: target),
            ],
          ),
        );
      },
    );
  }

  Widget _previous(AppLocalizations l10n) {
    final tone = DossierSection.schooling.tone;
    final e = facts.view.detail.enrollment;
    if (facts.view.firstSchooling) {
      return DossierDashedEmpty(
        icon: Icons.auto_awesome_outlined,
        title: l10n.pdFirstSchooling,
        tone: tone,
        centered: false,
      );
    }
    if (!hasPreviousYear(e)) {
      return DossierDashedEmpty(
        icon: Icons.history_edu_outlined,
        title: l10n.pdEmptyPreviousYear,
        tone: tone,
        onTap: onEdit,
      );
    }
    return DossierPreviousBox(enrollment: e, tone: tone);
  }

  /// Une seule valeur de l'année précédente suffit à la montrer.
  static bool hasPreviousYear(LocalEnrollment e) =>
      [
        e.previousSchoolName,
        e.previousAcademicYear,
        e.previousSchoolLevelGroup,
        e.previousSchoolLevel,
      ].any((v) => (v ?? '').trim().isNotEmpty) ||
      e.previousRate != null ||
      e.previousRank != null ||
      e.validatedPreviousYear != null;
}
