import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_session.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/dashboard_v2/ins_tdb_page_actions.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/dashboard_v2/ins_tdb_tab_body.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_head.dart';

/// Inscriptions ▸ Tableau de bord (v2). L'onglet et la période vivent dans
/// l'adresse (Q2) ; F5, Ctrl+R ou la page tirée relisent tout en les gardant
/// (I11). Changer de période ne relit que le rythme (A3).
class InsTdbPage extends StatefulWidget {
  const InsTdbPage({super.key});

  @override
  State<InsTdbPage> createState() => _InsTdbPageState();
}

class _InsTdbPageState extends State<InsTdbPage> {
  InsTdbAddress? _address;

  /// Le tempo de la page : les chiffres défilent au premier affichage de la
  /// session seulement (Q12).
  final DashboardMotion _motion = DashboardMotion.v21.copyWith(
    figuresMove: InsTdbSession.firstShow(),
  );

  /// La dernière écriture de l'adresse vient d'une correction de l'écran :
  /// elle remplace l'entrée d'historique (Précédent ne ramène pas le filtre
  /// refusé). Un geste la remet à faux.
  bool _correcting = false;

  InsTdbAddress get address => _address ?? const InsTdbAddress();

  String? _year(BuildContext context) =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_address != null) return;
    final router = LocationQuery.ownedBy(context);
    _address = router == null
        ? const InsTdbAddress()
        : InsTdbAddress.fromParams({
            for (final key in InsTdbAddress.keys)
              key: LocationQuery.read(router, key),
          });
    _load();
  }

  /// Relit la vue d'ensemble et le rythme ; sans année connue, rien ne part
  /// (l'écouteur de l'année relancera).
  Future<void> _load({bool force = false}) async {
    final year = _year(context);
    if (year == null) return;
    final directory = context.read<StudentDirectoryCubit>();
    final reenrollment = context.read<EnrollmentReenrollmentCubit>();
    if (address.view == InsTdbView.reenrollment) {
      reenrollment.selectClass(address.reClass);
    }
    await Future.wait([
      if (address.view == InsTdbView.reenrollment || reenrollment.state.loaded)
        reenrollment.load(force: force),
      if (force && directory.state.status != StudentDirectoryStatus.initial)
        directory.retry(),
      context.read<EnrollmentOverviewCubit>().load(year),
      context.read<EnrollmentRhythmCubit>().select(
        address.period,
        force: force,
      ),
    ]);
  }

  void _apply(InsTdbAddress next) {
    if (next == address) return;
    final periodChanged = next.period != address.period;
    setState(() => _address = next);
    if (periodChanged) {
      context.read<EnrollmentRhythmCubit>().select(next.period);
    }
    if (next.view == InsTdbView.reenrollment) {
      context.read<EnrollmentReenrollmentCubit>()
        ..selectClass(next.reClass)
        ..load();
    }
  }

  void _showView(InsTdbView view) => _apply(address.copyWith(view: view));

  /// Un point « À traiter » (I2) : l'onglet Élèves filtré, l'onglet
  /// Réinscription, ou Première inscription ▸ Brouillons à terminer.
  Future<void> _open(InsTdbTarget target) async {
    if (target is InsTdbListTarget) {
      final checkbox = await _isCheckboxSchool();
      if (!mounted) return;
      target = target.resolve(checkbox: checkbox);
    }
    switch (target) {
      case InsTdbStudentsTarget(:final filter):
        _apply(address.copyWith(view: InsTdbView.students, students: filter));
      case InsTdbReenrollmentTarget():
        _showView(InsTdbView.reenrollment);
      case InsTdbListTarget(:final query):
        InsTdbPageActions.openFirstEnrollmentList(context, query);
    }
  }

  /// L'école coche « Ancien élève » (`CHECKBOX`) : Première inscription
  /// compte alors toute l'école (avenant U8). Inconnue ⇒ non.
  static Future<bool> _isCheckboxSchool() async {
    if (!getIt.isRegistered<FormerStudentSourceReader>()) return false;
    final source = await getIt<FormerStudentSourceReader>()
        .formerStudentSource();
    return FormerStudentSource.fromWire(source) == FormerStudentSource.checkbox;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (context, _) => _load(force: true),
      child: LocationParamsSync(
        current: address.toParams(),
        // La recherche suit la frappe : elle remplace l'entrée au lieu d'en
        // empiler une par pause.
        quietKeys: {
          InsTdbStudentFilter.searchParam,
          if (_correcting) InsTdbStudentFilter.arrearsParam,
        },
        onLocation: (values) => _apply(InsTdbAddress.fromParams(values)),
        child: PageRefreshScope(
          onRefresh: () => _load(force: true),
          child: DashboardMotionScope(
            motion: _motion,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              scrollable: true,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final layout = InsTdbBannerLayout.of(
                    receivedWidth: constraints.maxWidth,
                    windowHeight: MediaQuery.sizeOf(context).height,
                  );
                  final narrow =
                      constraints.maxWidth < AppBreakpoints.detailCompactMax;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InsTdbHead(
                        layout: layout,
                        narrow: narrow,
                        view: address.view,
                        onView: _showView,
                        onRetry: () => _load(force: true),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      // Le contenu d'un onglet monte de 12 px en apparaissant,
                      // pendant que le curseur glisse (M2).
                      EteeloEntrance(
                        key: ValueKey(address.view),
                        index: 0,
                        duration: AppMotion.tabContent,
                        offsetY: AppDimensions.tabContentRise,
                        curve: AppMotion.glide,
                        child: InsTdbTabBody(
                          address: address,
                          narrow: narrow,
                          onOpen: _open,
                          onPeriod: (period) =>
                              _apply(address.copyWith(period: period)),
                          onRetryRhythm: () => context
                              .read<EnrollmentRhythmCubit>()
                              .select(address.period, force: true),
                          onFilter: (filter) {
                            _correcting = false;
                            _apply(address.copyWith(students: filter));
                          },
                          onCorrect: (filter) {
                            _correcting = true;
                            _apply(address.copyWith(students: filter));
                          },
                          onReClass: (id) =>
                              _apply(address.copyWith(reClass: id)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
