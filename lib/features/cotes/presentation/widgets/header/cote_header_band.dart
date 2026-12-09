import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_band_pickers.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_band_title.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_closed_banner.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_mode_switch.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_step_frise.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le bandeau sait de la classe ouverte.
class CoteBandClass {
  final CoteClasse classe;
  final String classroomName;

  /// « 7ème (CTEB) ».
  final String? levelLabel;
  final int students;
  final CoteStepBoard board;
  final CoteStep step;

  const CoteBandClass({
    required this.classe,
    required this.classroomName,
    required this.levelLabel,
    required this.students,
    required this.board,
    required this.step,
  });
}

/// Le bandeau de la saisie (spec §4.1, un seul pour les deux modes) : titre
/// de la classe et de l'étape, bascule de mode, fiche centralisatrice, les
/// cinq listes, la frise des étapes, et le bandeau vert d'une étape close.
class CoteHeaderBand extends StatelessWidget {
  final List<ClassesListCycleOption> cycleOptions;
  final String? classroomId;
  final ValueChanged<OfflineClassroom> onClassroom;
  final CoteCourseSelection selection;

  /// La classe ouverte ; `null` avant, ou pendant son chargement.
  final CoteBandClass? opened;
  final ValueChanged<String> onStep;

  /// « Fiche centralisatrice » ; `null` sans le droit de lire les résultats.
  final VoidCallback? onFiche;

  const CoteHeaderBand({
    super.key,
    required this.cycleOptions,
    required this.classroomId,
    required this.onClassroom,
    required this.selection,
    required this.opened,
    required this.onStep,
    this.onFiche,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = opened;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final title = CoteBandTitle(
          title: open == null
              ? l10n.coteBandTitleNoClass
              : l10n.coteBandTitle(
                  open.classroomName,
                  CoteStepLabels.long(l10n, open.classe, open.step),
                ),
          detail: open == null
              ? null
              : [
                  if (open.levelLabel != null) open.levelLabel!,
                  l10n.coteBandStudents(open.students),
                ].join(' · '),
          progress: open?.step.progress,
        );
        final fiche = onFiche == null || open == null
            ? null
            : OutlinedButton.icon(
                onPressed: onFiche,
                icon: const Icon(Icons.print_outlined),
                label: Text(l10n.coteFicheAction),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  side: const BorderSide(color: AppColors.rtbOutlineButton),
                  shape: const StadiumBorder(),
                  textStyle: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
        final mode = open == null
            ? null
            : CoteModeSwitch(selection: selection, compact: compact);
        final Widget head;
        if (compact) {
          head = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              if (mode != null) ...[
                const SizedBox(height: AppDimensions.spacingM),
                mode,
              ],
              if (fiche != null) ...[
                const SizedBox(height: AppDimensions.spacingS),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: fiche,
                ),
              ],
            ],
          );
        } else {
          // Le titre à gauche, la bascule et la fiche à droite tant qu'ils
          // tiennent ensemble ; sinon, les actions passent dessous — quelle
          // que soit la police ou la taille du texte.
          head = Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: AppDimensions.spacingM,
            runSpacing: AppDimensions.spacingM,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: title,
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppDimensions.spacingS,
                runSpacing: AppDimensions.spacingS,
                children: [?mode, ?fiche],
              ),
            ],
          );
        }
        return EteeloEntrance(
          index: 0,
          child: Container(
            decoration: ResultsPanel.decoration(
              radius: AppDimensions.rtbBannerRadius,
            ),
            padding: EdgeInsets.all(
              compact ? AppDimensions.spacingM : AppDimensions.spacingL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                const SizedBox(height: AppDimensions.spacingM),
                CoteBandPickers(
                  cycleOptions: cycleOptions,
                  classroomId: classroomId,
                  onClassroom: onClassroom,
                  classe: open?.classe,
                  board: open?.board,
                  stepId: open?.step.id,
                  onStep: onStep,
                ),
                if (open != null) ...[
                  const SizedBox(height: AppDimensions.spacingM),
                  CoteStepFrise(
                    classe: open.classe,
                    board: open.board,
                    selectedId: open.step.id,
                    onPick: onStep,
                  ),
                  if (open.step.closed) ...[
                    const SizedBox(height: AppDimensions.spacingM),
                    CoteClosedBanner(
                      stepName: CoteStepLabels.long(
                        l10n,
                        open.classe,
                        open.step,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
