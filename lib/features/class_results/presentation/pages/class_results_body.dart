import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_class_view.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_actions.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_picker_layout.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_pickers.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/student_finder_field.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_sheet_view.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le corps : la classe, ou la fiche d'un élève (page à part, C19). Tient
/// les gestes qui changent la question (classe, cible, élève).
class ClassResultsBody extends StatefulWidget {
  const ClassResultsBody({super.key});

  @override
  State<ClassResultsBody> createState() => _ClassResultsBodyState();
}

class _ClassResultsBodyState extends State<ClassResultsBody> {
  /// La première classe n'est choisie qu'une fois, quand les listes sont là.
  bool _defaulted = false;

  String? get _year =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  void _classroom(String id, {String? student}) {
    final year = _year;
    if (year == null) return;
    final results = context.read<ClassResultsCubit>();
    final sheet = context.read<ClassResultsSheetCubit>();
    final cible = results.state.shownCible;
    if (id != results.state.classroomId) {
      context.read<ClassResultsViewCubit>().reset();
    }
    if (student == null) {
      sheet.clear();
    } else {
      unawaited(
        sheet.load((classroomId: id, studentId: student, cibleKey: cible)),
      );
    }
    unawaited(results.load(year, id, cible));
  }

  void _cible(String key) {
    final state = context.read<ClassResultsCubit>().state;
    final year = state.academicYearId;
    final room = state.classroomId;
    if (year == null || room == null) return;
    // « Non classés » ne survit pas au changement d'étape : la nouvelle
    // peut n'en avoir aucun, et le filtre deviendrait invisible.
    final view = context.read<ClassResultsViewCubit>();
    if (view.state.outcome == ClassResultsOutcome.unranked) {
      view.outcome(ClassResultsOutcome.all);
    }
    unawaited(context.read<ClassResultsCubit>().load(year, room, key));
  }

  void _student(String studentId) {
    final state = context.read<ClassResultsCubit>().state;
    final room = state.classroomId;
    if (room == null) return;
    unawaited(
      context.read<ClassResultsSheetCubit>().load((
        classroomId: room,
        studentId: studentId,
        cibleKey: state.shownCible,
      )),
    );
  }

  void _pick(StudentFinderEntry entry) =>
      _classroom(entry.classroomId, student: entry.studentId);

  void _openEntry() => context.go(
    AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
  );

  void _defaultClassroom(ResultsScopeCatalog catalog) {
    if (_defaulted || catalog.classrooms.isEmpty) return;
    if (context.read<ClassResultsCubit>().state.classroomId != null) return;
    _defaulted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<ClassResultsCubit>().state.classroomId != null) return;
      _classroom(catalog.classrooms.first.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSeeClasses = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.classroomRead]),
    );
    final canEnter = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsGradeEnter]),
    );
    return BlocBuilder<ClassroomOfflineBloc, ClassroomOfflineState>(
      buildWhen: (p, c) =>
          p.classrooms != c.classrooms ||
          p.classroomsStatus != c.classroomsStatus,
      builder: (context, rooms) {
        final year = context.watch<AcademicYearContextBloc>().state.context;
        final catalog = ResultsScopeCatalog.of(year, rooms.classrooms);
        _defaultClassroom(catalog);
        return BlocBuilder<ClassResultsSheetCubit, ClassResultsSheetState>(
          buildWhen: (p, c) => (p.question == null) != (c.question == null),
          builder: (context, sheet) =>
              BlocBuilder<ClassResultsCubit, ClassResultsState>(
                builder: (context, state) {
                  final results = state.results;
                  if (state.classroomId == null) {
                    // Les classes de l'appareil illisibles : une erreur
                    // qu'on relance, jamais un squelette sans fin.
                    if (rooms.classroomsStatus == ClassroomStatus.failure) {
                      return ClassResultsErrorState(
                        failure: const StorageFailure(),
                        onRetry: () {
                          final yearId = year?.academicYear.id;
                          if (yearId == null) return;
                          context.read<ClassroomOfflineBloc>().add(
                            OfflineClassroomsRequested(academicYearId: yearId),
                          );
                        },
                      );
                    }
                    if (rooms.classroomsStatus == ClassroomStatus.success &&
                        catalog.classrooms.isEmpty) {
                      return EteeloEmptyResult(
                        medallionIcon: Icons.class_outlined,
                        label: l10n.rclChooseClassTitle,
                        description: l10n.rclChooseClassMessage,
                        fullWidthCard: true,
                      );
                    }
                    return const ResultsDashboardSkeleton();
                  }
                  if (results == null) {
                    if (state.status == ClassResultsStatus.failure) {
                      // Les listes restent au-dessus de l'erreur : une classe
                      // sans grille (NO_COURSE) ou disparue (404) ne bloque
                      // jamais le choix d'une autre.
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            decoration: ResultsPanel.decoration(
                              radius: AppDimensions.rtbBannerRadius,
                            ),
                            padding: const EdgeInsets.all(
                              AppDimensions.spacingM,
                            ),
                            child: ClassResultsPickerRow(
                              pickers: ClassResultsScopePickers.of(
                                context,
                                catalog: catalog,
                                classroomId: state.classroomId,
                                onClassroom: _classroom,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingM),
                          ClassResultsErrorState(
                            failure: state.failure!,
                            onRetry: context.read<ClassResultsCubit>().retry,
                          ),
                        ],
                      );
                    }
                    return const ResultsDashboardSkeleton();
                  }
                  if (sheet.question != null) {
                    return ClassResultsSheetView(
                      results: results,
                      onCible: _cible,
                      onStudent: _student,
                      onOpenEntry: canEnter ? _openEntry : null,
                    );
                  }
                  return BlocBuilder<
                    ClassResultsViewCubit,
                    ClassResultsFilters
                  >(
                    builder: (context, filters) => ClassResultsClassView(
                      results: results,
                      filters: filters,
                      view: context.read<ClassResultsViewCubit>(),
                      generation: state.generation,
                      scopePickers: ClassResultsScopePickers.of(
                        context,
                        catalog: catalog,
                        classroomId: state.classroomId,
                        onClassroom: _classroom,
                      ),
                      finder: StudentFinderField(
                        academicYearId: state.academicYearId,
                        catalog: catalog,
                        allowed: canSeeClasses,
                        onPick: _pick,
                      ),
                      actions: ClassResultsActions(results: results),
                      onCible: _cible,
                      onStudent: _student,
                      onOpenEntry: canEnter ? _openEntry : null,
                    ),
                  );
                },
              ),
        );
      },
    );
  }
}
