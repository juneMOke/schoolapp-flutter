import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/enrollment_dashboard_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_classes_panel.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_pending_panel.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_rate_panel.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_situations_panel.dart';

/// F · Réinscription (onglet conditionnel) : taux et situations côte à
/// côte dès 976 dp, puis la réinscription par classe et « À relancer ».
class InsTdbReenrollmentTab extends StatelessWidget {
  final bool compact;
  final String currentYearName;
  final VoidCallback onExport;
  final VoidCallback onOpenModule;

  const InsTdbReenrollmentTab({
    super.key,
    required this.compact,
    required this.currentYearName,
    required this.onExport,
    required this.onOpenModule,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EnrollmentReenrollmentCubit>();
    return BlocBuilder<
      EnrollmentReenrollmentCubit,
      EnrollmentReenrollmentState
    >(
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) {
          if (state.failure case final failure?) {
            return EnrollmentDashboardErrorState(
              failure: failure,
              onRetry: () => cubit.load(force: true),
            );
          }
          // Lue, et rien à suivre : la page retombe sur la vue d'ensemble.
          if (state.loaded) return const SizedBox.shrink();
          return const EteeloSkeletonBox(
            height: AppDimensions.insTdbRhythmChartHeight,
            borderRadius: AppRadius.brMd,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _top(overview),
            const SizedBox(height: AppSpacing.sectionGap),
            InsTdbReClassesPanel(
              overview: overview,
              compact: compact,
              selected: state.classFilter,
              onClass: cubit.toggleClass,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            InsTdbRePendingPanel(
              state: state,
              compact: compact,
              className: _className(overview, state.classFilter),
              onPage: cubit.goToPage,
              onRetry: cubit.retryPending,
              onExport: onExport,
              onOpenModule: onOpenModule,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
        );
      },
    );
  }

  static String? _className(ReenrollmentOverview o, String? id) {
    if (id == null) return null;
    for (final c in o.classes) {
      if (c.previousClassroomId == id) {
        return c.previousClassroomName ?? c.previousLevelLabel;
      }
    }
    return null;
  }

  Widget _top(ReenrollmentOverview overview) {
    final rate = InsTdbReRatePanel(
      overview: overview,
      currentYearName: currentYearName,
    );
    final situations = InsTdbReSituationsPanel(
      overview: overview,
      compact: compact,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.sideBySideMin) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              rate,
              const SizedBox(height: AppSpacing.sectionGap),
              situations,
            ],
          );
        }
        // Hauteurs libres : une hauteur commune demanderait une mesure
        // intrinsèque, que les `LayoutBuilder` des panneaux refusent.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: rate),
            const SizedBox(width: AppSpacing.sectionGap),
            Expanded(flex: 5, child: situations),
          ],
        );
      },
    );
  }
}
