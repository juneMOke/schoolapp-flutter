import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/helpers/classes_list_page_helpers.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/selection/cote_selection_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte de sélection (Cycle → Niveau → Classe), la même que celle du
/// palmarès, puis ce qui suit ([builder]) avec le nom et l'effectif de la
/// classe ouverte.
class BulletinsSelection extends StatelessWidget {
  final String? initialClassroomId;
  final int openCount;
  final ValueChanged<OfflineClassroom> onOpen;
  final Widget Function(String classe, int effectif) builder;

  const BulletinsSelection({
    super.key,
    required this.initialClassroomId,
    required this.openCount,
    required this.onOpen,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final yearContext = context.watch<AcademicYearContextBloc>().state.context;
    final classrooms = context.watch<ClassroomOfflineBloc>().state.classrooms;
    final cycleOptions = yearContext == null
        ? const <ClassesListCycleOption>[]
        : ClassesListPageHelpers.buildCycleOptions(
            yearContext.schoolLevelGroups,
            classrooms,
          );
    return BlocBuilder<BulletinsCubit, BulletinsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.classroomId != current.classroomId ||
          previous.unites != current.unites,
      builder: (context, state) {
        final classroom = classrooms
            .where((c) => c.id == state.classroomId)
            .firstOrNull;
        final name = classroom?.name ?? '';
        final opened = state.status != BulletinsStatus.idle;
        final detail = state.unites.isEmpty
            ? ''
            : state.unites.parEtape
            ? l10n.bulletinsUnitByStage
            : l10n.bulletinsUnitByPeriod;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CoteSelectionCard(
              cycleOptions: cycleOptions,
              initialClassroomId: initialClassroomId,
              isOpening: state.status == BulletinsStatus.loading,
              onOpen: onOpen,
              openCount: openCount,
              eyebrow: l10n.bulletinsEyebrow,
              title: l10n.bulletinsTitle,
              openLabel: l10n.bulletinsOpen,
              openIcon: Icons.description_outlined,
              summary: !opened
                  ? null
                  : [name, detail].where((p) => p.isNotEmpty).join(' · '),
            ),
            builder(name, classroom?.totalCount ?? 0),
          ],
        );
      },
    );
  }
}
