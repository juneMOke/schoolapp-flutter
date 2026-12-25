import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève en tête de sa fiche : photo cerclée de son rang, nom, pastilles
/// et l'anneau de sa moyenne.
class ClassSheetStudent extends StatelessWidget {
  final ClassResultsIdentity identity;
  final ClassResultsHeader? header;
  final ClassResultsStudent? student;
  final ClassResultsSheet? sheet;

  const ClassSheetStudent({
    super.key,
    required this.identity,
    required this.header,
    required this.student,
    required this.sheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seuil = header?.seuil ?? 50;
    final eleve = sheet?.eleve;
    final unranked = student?.nonClasse ?? eleve?.nonClasse ?? false;
    final percent = student?.pourcentage ?? eleve?.pourcentage;
    final place = student?.place ?? eleve?.place;
    final mention = student?.mention ?? eleve?.mention;
    final evolution = student?.evolution ?? eleve?.evolution;
    final since = header?.comparaison?.code;
    final moves = evolution?.deltaPlaces ?? 0;
    return ResultsSheetStudent(
      avatar: (size) => ClassStudentAvatar(identity: identity, size: size),
      name: identity.fullName,
      place: unranked ? null : place,
      percent: unranked ? null : percent,
      seuil: seuil,
      pills: [
        if (unranked)
          ResultsSheetPill(text: l10n.rclUnranked)
        else if (place != null)
          ResultsSheetPill(
            text: l10n.rcvSheetRank(
              place,
              eleve?.classes ?? header?.elevesClasses ?? 0,
            ),
          ),
        if (!unranked && mention != null)
          ResultsSheetPill(
            text: ResultsMentionLook.label(l10n, mention),
            ink: AppColors.rcvMentionInk,
            fill: AppColors.rcvMentionVeil,
          ),
        if (!unranked && moves != 0 && since != null)
          ResultsSheetPill(
            text:
                '${moves > 0 ? '▲' : '▼'} '
                '${l10n.rcvSheetMove(moves.abs(), since)}',
            ink: moves > 0 ? AppColors.rdTileUp : AppColors.resultsBannerDanger,
          ),
      ],
    );
  }
}
