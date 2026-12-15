import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_no_students.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_panel.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_to_process_panel.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_rhythm_panel.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// L'onglet Vue d'ensemble, sous le bandeau : B · À traiter, C · effectif
/// par classe, D · rythme (A → B → C → D, §4.1). Rien tant que la
/// vue d'ensemble n'est pas lue : le haut de page porte déjà le squelette
/// ou l'erreur.
class InsTdbOverviewTab extends StatelessWidget {
  final bool compact;
  final ValueChanged<InsTdbTarget> onOpen;
  final ValueChanged<CashReportFormat> onExportClasses;
  final ValueChanged<RhythmPeriod> onPeriod;
  final VoidCallback onRetryRhythm;
  final DateTime? yearStart;
  final VoidCallback onOpenFirstRegistration;

  const InsTdbOverviewTab({
    super.key,
    required this.compact,
    required this.onOpen,
    required this.onExportClasses,
    required this.onPeriod,
    required this.onRetryRhythm,
    this.yearStart,
    required this.onOpenFirstRegistration,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnrollmentOverviewCubit, EnrollmentOverviewState>(
      buildWhen: (p, c) =>
          p.overview != c.overview || p.deviceDrafts != c.deviceDrafts,
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) {
          return state.firstLoad
              ? const _GhostPanels()
              : const SizedBox.shrink();
        }
        if (overview.headcount.total == 0) {
          return InsTdbNoStudents(
            yearName: overview.academicYearName,
            onOpenFirstRegistration: onOpenFirstRegistration,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloScrollReveal(
              index: 0,
              child: InsTdbToProcessPanel(
                toProcess: overview.toProcess,
                drafts: state.deviceDrafts,
                compact: compact,
                onOpen: onOpen,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            EteeloScrollReveal(
              index: 1,
              child: InsTdbClassesPanel(
                table: overview.classes,
                arrears: overview.arrearsAvailable,
                compact: compact,
                offline: overview.fromCache,
                onClass: (c) => onOpen(
                  InsTdbStudentsTarget(
                    InsTdbStudentFilter(classroomId: c.classroomId),
                  ),
                ),
                onExport: onExportClasses,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            EteeloScrollReveal(
              index: 2,
              child: InsTdbRhythmPanel(
                compact: compact,
                yearStart: yearStart,
                onPeriod: onPeriod,
                onRetry: onRetryRhythm,
                onSeeAll: (r) => onOpen(
                  InsTdbStudentsTarget(
                    InsTdbStudentFilter(window: r.studentsQuery),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
        );
      },
    );
  }
}

/// Premier chargement : le haut de page porte le squelette du bandeau, et
/// trois panneaux fantômes tiennent la place de B, C et D (§5).
class _GhostPanels extends StatelessWidget {
  const _GhostPanels();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloSkeletonBox(
          height: AppDimensions.insTdbGhostShort,
          borderRadius: AppRadius.brCard,
        ),
        SizedBox(height: AppSpacing.sectionGap),
        EteeloSkeletonBox(
          height: AppDimensions.insTdbGhostTall,
          borderRadius: AppRadius.brCard,
        ),
        SizedBox(height: AppSpacing.sectionGap),
        EteeloSkeletonBox(
          height: AppDimensions.insTdbGhostTall,
          borderRadius: AppRadius.brCard,
        ),
      ],
    );
  }
}
