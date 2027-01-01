import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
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

  /// La classe choisie part dans l'adresse (I9).
  final ValueChanged<String?> onClass;
  final VoidCallback onOpenModule;

  const InsTdbReenrollmentTab({
    super.key,
    required this.compact,
    required this.currentYearName,
    required this.onExport,
    required this.onOpenModule,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EnrollmentReenrollmentCubit>();
    return BlocConsumer<
      EnrollmentReenrollmentCubit,
      EnrollmentReenrollmentState
    >(
      // Une relecture en échec garde les chiffres d'avant : on le dit,
      // comme la vue d'ensemble.
      listenWhen: (p, c) =>
          c.failure != null && c.overview != null && p.failure != c.failure,
      listener: (context, _) => ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.insTdbRefreshFailed),
          ),
        ),
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) {
          if (state.failure case final failure?) {
            return EnrollmentDashboardErrorState(
              failure: failure,
              onRetry: () => cubit.load(force: true),
            );
          }
          // Lue, et rien à suivre : pas d'année précédente (404
          // NO_PREVIOUS_YEAR), par exemple la première année de l'école.
          if (state.loaded) {
            final l10n = AppLocalizations.of(context)!;
            return EteeloEmptyResult(
              label: l10n.insTdbReNothingTitle,
              description: l10n.insTdbReNothingBody,
              medallionIcon: Icons.autorenew_rounded,
              fullWidthCard: true,
            );
          }
          return const EteeloSkeletonBox(
            height: AppDimensions.insTdbRhythmChartHeight,
            borderRadius: AppRadius.brMd,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloScrollReveal(index: 0, child: _top(overview)),
            const SizedBox(height: AppSpacing.sectionGap),
            EteeloScrollReveal(
              index: 1,
              child: InsTdbReClassesPanel(
                overview: overview,
                compact: compact,
                selected: state.classFilter,
                // Toucher une classe filtre ; la retoucher retire le filtre.
                onClass: (id) => onClass(state.classFilter == id ? null : id),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            EteeloScrollReveal(
              index: 2,
              child: InsTdbRePendingPanel(
                state: state,
                compact: compact,
                className: _className(overview, state.classFilter),
                onPage: cubit.goToPage,
                onRetry: cubit.retryPending,
                onExport: onExport,
                onOpenModule: onOpenModule,
              ),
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
        // Même hauteur pour les deux panneaux, comme la maquette.
        return EqualHeightRow(
          flexes: const [2, 5],
          gap: AppSpacing.sectionGap,
          children: [rate, situations],
        );
      },
    );
  }
}
