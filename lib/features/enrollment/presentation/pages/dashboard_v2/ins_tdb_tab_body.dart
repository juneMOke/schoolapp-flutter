import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/dashboard_v2/ins_tdb_page_actions.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_head.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_overview_tab.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_reenrollment_tab.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_tab.dart';

/// Le corps de l'onglet choisi, sous le bandeau. Sans réinscription à
/// suivre, l'onglet Réinscription retombe sur la vue d'ensemble, comme les
/// onglets du bandeau.
class InsTdbTabBody extends StatelessWidget {
  final InsTdbAddress address;
  final bool narrow;
  final ValueChanged<InsTdbTarget> onOpen;
  final ValueChanged<RhythmPeriod> onPeriod;
  final VoidCallback onRetryRhythm;
  final ValueChanged<InsTdbStudentFilter> onFilter;

  /// Une correction de l'écran, sans geste (filtre refusé par le serveur).
  final ValueChanged<InsTdbStudentFilter> onCorrect;
  final ValueChanged<String?> onReClass;

  const InsTdbTabBody({
    super.key,
    required this.address,
    required this.narrow,
    required this.onOpen,
    required this.onPeriod,
    required this.onRetryRhythm,
    required this.onFilter,
    required this.onCorrect,
    required this.onReClass,
  });

  @override
  Widget build(BuildContext context) {
    final year = context.read<AcademicYearContextBloc>().state.context;
    return BlocBuilder<EnrollmentOverviewCubit, EnrollmentOverviewState>(
      buildWhen: (p, c) => p.overview != c.overview,
      builder: (context, state) {
        final overview = state.overview;
        final view =
            address.view == InsTdbView.reenrollment &&
                overview != null &&
                !InsTdbHead.offersReenrollment(overview)
            ? InsTdbView.overview
            : address.view;
        switch (view) {
          case InsTdbView.students:
            // Une entrée au montage seulement : remonter l'onglet relirait la
            // liste (EteeloScrollReveal le ferait en apparaissant).
            return EteeloEntrance(
              index: 0,
              child: InsTdbStudentsTab(
                filter: address.students,
                arrears: overview?.arrearsAvailable,
                total: overview?.headcount.total,
                classes: [
                  for (final cycle in overview?.classes.cycles ?? const [])
                    for (final c in cycle.classes)
                      (id: c.classroomId, name: c.name),
                ],
                compact: narrow,
                onFilter: onFilter,
                onCorrect: onCorrect,
              ),
            );
          case InsTdbView.reenrollment:
            return InsTdbReenrollmentTab(
              compact: narrow,
              currentYearName:
                  overview?.academicYearName ?? year?.academicYear.name ?? '',
              onExport: () => InsTdbPageActions.exportPending(context),
              onOpenModule: () => InsTdbPageActions.openReenrollment(context),
              onClass: onReClass,
            );
          case InsTdbView.overview:
            return InsTdbOverviewTab(
              compact: narrow,
              onOpen: onOpen,
              onExportClasses: (f) =>
                  InsTdbPageActions.exportClasses(context, f),
              onPeriod: onPeriod,
              onRetryRhythm: onRetryRhythm,
              yearStart: year?.academicYear.startDate,
              onOpenFirstRegistration: () =>
                  InsTdbPageActions.openFirstRegistration(context),
            );
        }
      },
    );
  }
}
