import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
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

  const InsTdbOverviewTab({
    super.key,
    required this.compact,
    required this.onOpen,
    required this.onExportClasses,
    required this.onPeriod,
    required this.onRetryRhythm,
    this.yearStart,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnrollmentOverviewCubit, EnrollmentOverviewState>(
      buildWhen: (p, c) =>
          p.overview != c.overview || p.deviceDrafts != c.deviceDrafts,
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InsTdbToProcessPanel(
              toProcess: overview.toProcess,
              drafts: state.deviceDrafts,
              compact: compact,
              onOpen: onOpen,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            InsTdbClassesPanel(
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
            const SizedBox(height: AppSpacing.sectionGap),
            InsTdbRhythmPanel(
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
            const SizedBox(height: AppSpacing.sectionGap),
          ],
        );
      },
    );
  }
}
