import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_reports_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_reports_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_location_sync.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_panel.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/evolution_panel.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/reports_panel.dart';

/// Les deux vues du tableau de bord. Leurs lectures vivent au-dessus des
/// onglets : passer de l'une à l'autre ne redemande rien, et les rapports
/// « Période » générés pendant la session restent (le serveur ne les garde
/// pas, D31).
class TreasuryDashboardViews extends StatefulWidget {
  final TreasuryOverview overview;

  /// L'heure des soldes lus **en direct** : quand elle change, la page a été
  /// relue et les deux vues se relisent. `null` sur une photo — rien de
  /// nouveau à demander sans réseau.
  final DateTime? readAt;
  final bool reportsShown;
  final bool online;

  /// L'heure dite par la bande « hors ligne », quand elle est affichée.
  final DateTime? announcedAt;

  /// Les rapports « Période » déjà générés, gardés par l'écran.
  final List<CashReport> periodReports;
  final ValueChanged<List<CashReport>>? onPeriodReports;
  final TreasuryEvolutionCubit Function(DateTime today)? evolutionCubit;
  final CashReportsCubit Function(DateTime today)? reportsCubit;

  const TreasuryDashboardViews({
    super.key,
    required this.overview,
    required this.readAt,
    required this.reportsShown,
    required this.online,
    this.announcedAt,
    this.periodReports = const [],
    this.onPeriodReports,
    this.evolutionCubit,
    this.reportsCubit,
  });

  @override
  State<TreasuryDashboardViews> createState() => _TreasuryDashboardViewsState();
}

class _TreasuryDashboardViewsState extends State<TreasuryDashboardViews> {
  late final TreasuryEvolutionCubit _evolution;
  late final CashReportsCubit _reports;
  late final StreamSubscription<CashReportsState> _kept;

  @override
  void initState() {
    super.initState();
    // Nés une fois le jour du serveur connu : les plages libres en partent,
    // jamais de l'horloge de la tablette (R15).
    final today = widget.overview.businessDate;
    final getIt = GetIt.instance;
    _evolution =
        widget.evolutionCubit?.call(today) ??
        TreasuryEvolutionCubit(
          getIt<TreasuryDashboardRepository>(),
          today: today,
          snapshots: getIt<TreasurySnapshots>(),
        );
    _reports =
        widget.reportsCubit?.call(today) ??
        CashReportsCubit(getIt<TreasuryReportsRepository>(), today: today);
    _reports.restorePeriodReports(widget.periodReports);
    _kept = _reports.stream.listen(
      (state) => widget.onPeriodReports?.call(state.periodReports),
    );
  }

  @override
  void didUpdateWidget(TreasuryDashboardViews oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.readAt == null || widget.readAt == oldWidget.readAt) return;
    _evolution.load();
    _reports.load(_reports.state.requestedPage);
  }

  @override
  void dispose() {
    _kept.cancel();
    _evolution.close();
    _reports.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = widget.overview.academicYear.startDate;
    final today = widget.overview.businessDate;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _evolution),
        BlocProvider.value(value: _reports),
      ],
      // Ils lancent les premières lectures, sur l'adresse.
      child: EvolutionLocationSync(
        child: ReportsLocationSync(
          // Le contenu d'un onglet monte de 12 px (M2).
          child: EteeloEntrance(
            key: ValueKey(widget.reportsShown),
            index: 0,
            duration: AppMotion.tabContent,
            offsetY: AppDimensions.tabContentRise,
            curve: AppMotion.glide,
            child: TreasuryPanel(
              child: widget.reportsShown
                  ? ReportsPanel(
                      firstDay: firstDay,
                      today: today,
                      online: widget.online,
                    )
                  : EvolutionPanel(
                      firstDay: firstDay,
                      today: today,
                      online: widget.online,
                      announcedAt: widget.announcedAt,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
