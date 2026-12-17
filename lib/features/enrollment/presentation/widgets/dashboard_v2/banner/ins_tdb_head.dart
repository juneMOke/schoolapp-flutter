import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/enrollment_dashboard_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de page et ses états : squelette au premier chargement, erreur
/// sans chiffres, et sinon le bandeau — avec la mention hors ligne quand il
/// montre la dernière photo. Une relecture qui échoue garde les chiffres (F2)
/// et le dit.
class InsTdbHead extends StatelessWidget {
  final InsTdbBannerLayout layout;

  /// Sous 760 : « Ensemble », onglets pleine largeur, sans compteur.
  final bool narrow;
  final InsTdbView view;
  final ValueChanged<InsTdbView> onView;
  final VoidCallback onRetry;

  const InsTdbHead({
    super.key,
    required this.layout,
    required this.narrow,
    required this.view,
    required this.onView,
    required this.onRetry,
  });

  /// L'onglet Réinscription n'existe qu'avec le module (R2).
  static bool offersReenrollment(EnrollmentOverview overview) =>
      overview.formerStudentSource == FormerStudentSource.reenrollmentModule;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EnrollmentOverviewCubit, EnrollmentOverviewState>(
      listenWhen: (p, c) =>
          c.failure != null && c.overview != null && p.failure != c.failure,
      listener: (context, _) => ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.insTdbRefreshFailed),
          ),
        ),
      buildWhen: (p, c) =>
          p.overview != c.overview ||
          p.firstLoad != c.firstLoad ||
          (p.overview == null && p.failure != c.failure),
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) {
          final failure = state.failure;
          if (failure != null && !state.loading) {
            return EnrollmentDashboardErrorState(
              failure: failure,
              onRetry: onRetry,
            );
          }
          return const EteeloSkeletonBox(
            height: AppDimensions.enrollmentBannerSkeleton,
            borderRadius: AppRadius.brCard,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (overview.fromCache) ...[
              DashboardOfflineNote(message: _offline(context, overview)),
              const SizedBox(height: AppSpacing.md),
            ],
            // À l'arrivée (M1), le bandeau monte en fondu pendant que ses
            // chiffres défilent.
            DashboardArrival(
              index: 0,
              enabled: DashboardMotion.of(context).figuresMove,
              child: InsTdbBanner(
                overview: overview,
                layout: layout,
                tabs: _tabs(context, overview),
              ),
            ),
          ],
        );
      },
    );
  }

  String _offline(BuildContext context, EnrollmentOverview overview) {
    final l10n = AppLocalizations.of(context)!;
    final at = SchoolTime.wallClock(overview.situationAt);
    String two(int v) => v.toString().padLeft(2, '0');
    return l10n.insTdbOffline(
      formatLongDay(at, l10n),
      '${two(at.hour)}:${two(at.minute)}',
    );
  }

  Widget _tabs(BuildContext context, EnrollmentOverview overview) {
    final l10n = AppLocalizations.of(context)!;
    final withReenrollment = offersReenrollment(overview);
    final shown = view == InsTdbView.reenrollment && !withReenrollment
        ? InsTdbView.overview
        : view;
    return InsTdbTabs<InsTdbView>(
      semanticsLabel: l10n.insTdbTabsLabel,
      expand: narrow,
      selected: shown,
      onSelected: onView,
      tabs: [
        InsTdbTab(
          value: InsTdbView.overview,
          label: narrow ? l10n.insTdbTabOverviewShort : l10n.insTdbTabOverview,
          icon: narrow ? null : Icons.grid_view_outlined,
        ),
        InsTdbTab(
          value: InsTdbView.students,
          label: l10n.insTdbTabStudents,
          icon: narrow ? null : Icons.people_outline,
          count: narrow ? null : overview.headcount.total,
        ),
        if (withReenrollment)
          InsTdbTab(
            value: InsTdbView.reenrollment,
            label: l10n.insTdbTabReenrollment,
            icon: narrow ? null : Icons.replay_outlined,
          ),
      ],
    );
  }
}
