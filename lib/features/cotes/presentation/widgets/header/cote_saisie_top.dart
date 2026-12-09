import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_header_band.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_fiche_launcher.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de la page : l'en-tête (Résultats · Saisie des notes) et le
/// bandeau. Il suit chaque note (le % saisi bouge à la frappe) sans
/// reconstruire la zone de saisie en dessous.
class CoteSaisieTop extends StatelessWidget {
  final String yearName;
  final List<ClassesListCycleOption> cycleOptions;
  final String? classroomId;
  final String classroomName;
  final CoteCourseSelection selection;
  final ValueChanged<OfflineClassroom> onClassroom;
  final ValueChanged<String> onStep;

  const CoteSaisieTop({
    super.key,
    required this.yearName,
    required this.cycleOptions,
    required this.classroomId,
    required this.classroomName,
    required this.selection,
    required this.onClassroom,
    required this.onStep,
  });

  String? _levelOf(String? classroomId) {
    for (final cycle in cycleOptions) {
      for (final level in cycle.levels) {
        if (level.classrooms.any((c) => c.id == classroomId)) {
          return level.label;
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is CoteSaisieReady &&
              current is CoteSaisieReady &&
              (previous.cells != current.cells ||
                  previous.year != current.year ||
                  previous.eleves != current.eleves ||
                  previous.cours != current.cours ||
                  previous.classe != current.classe)),
      builder: (context, state) => ListenableBuilder(
        listenable: selection,
        builder: (context, _) {
          final ready = state is CoteSaisieReady ? state : null;
          final board = ready?.stepBoard;
          final step = board?.resolve(selection.unitId);
          final opened = ready == null || board == null || step == null
              ? null
              : CoteBandClass(
                  classe: ready.classe,
                  classroomName: classroomName,
                  levelLabel: _levelOf(classroomId),
                  students: ready.eleves.length,
                  board: board,
                  step: step,
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EteeloPageHeader(
                eyebrow: l10n.menuResultats,
                title: l10n.subMenuResultatsSaisie,
                titleStyle: AppTypography.displayMedium.copyWith(
                  color: AppColors.bleuProfond,
                ),
                subtitle: ready == null
                    ? l10n.coteBandSubtitleNoClass(yearName)
                    : l10n.coteBandSubtitle(
                        yearName,
                        CoteStepLabels.decoupage(l10n, ready.classe),
                      ),
              ),
              const SizedBox(height: AppDimensions.spacingL),
              CoteHeaderBand(
                cycleOptions: cycleOptions,
                classroomId: classroomId,
                onClassroom: onClassroom,
                selection: selection,
                opened: opened,
                onStep: onStep,
                onFiche: coteFichesAllowed(context)
                    ? () => openCoteFiches(context)
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
