import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_day_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_period_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_location.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_navigation.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_blocks.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_day_pane.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_day_view.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_scope_tabs.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/evening_strip.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_location_sync.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/period/period_view.dart';

export 'closing_day_view.dart' show ClosingCallbacks;

/// Trésorerie ▸ Clôture de caisse (v2.1) : le bandeau et sa frise « Ce
/// soir », puis la journée, la semaine ou le mois.
class ClosingScreen extends StatefulWidget {
  final ClosingCallbacks callbacks;
  final bool online;

  const ClosingScreen({
    super.key,
    required this.callbacks,
    required this.online,
  });

  @override
  State<ClosingScreen> createState() => ClosingScreenState();
}

class ClosingScreenState extends State<ClosingScreen> {
  /// Journalier à l'ouverture ; le filtre n'est pas mémorisé d'une visite à
  /// l'autre (B1), mais l'adresse le garde (F5, lien).
  var _scope = ClosingScope.day;

  /// La semaine ou le mois affiché, pour les relire avec la journée.
  CashPeriodCubit? _period;

  /// Le premier jour de la semaine ou du mois affiché ; `null` pour la
  /// période en cours.
  DateTime? _periodFrom;

  /// La vue d'où l'on a ouvert la journée affichée : le retour Android y
  /// remonte au lieu de quitter l'écran.
  ClosingScope? _returnTo;

  /// La caisse à amener en vue : celle qu'on a touchée au tableau de bord, ou
  /// dans les tuiles du bandeau.
  late String? _target = TreasuryNavigation.takeRegister();

  /// La dernière journée lue : la frise reste en place pendant qu'une autre
  /// se charge.
  TreasuryDay? _lastDay;

  var _started = false;

  /// La première lecture part sur la journée de l'adresse (F5, lien) : une
  /// seule requête au montage, pas aujourd'hui puis la journée demandée.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    context.read<CashClosingCubit>().load(closingDayOf(context));
  }

  void _openDay(DateTime day) {
    setState(() {
      _returnTo = _scope == ClosingScope.day ? null : _scope;
      _scope = ClosingScope.day;
    });
    context.read<CashClosingCubit>().load(day);
  }

  /// Une tuile du bandeau (R24) : la journée en cours, à la hauteur de la
  /// caisse touchée.
  void _openToday(String? registerId) {
    setState(() {
      _scope = ClosingScope.day;
      _returnTo = null;
      _target = registerId;
    });
    context.read<CashClosingCubit>().goToday();
  }

  /// F5 ou la page tirée : la journée, et la semaine ou le mois s'ils sont
  /// affichés.
  Future<void> refresh() async {
    final period = _scope == ClosingScope.day ? null : _period;
    await Future.wait([
      context.read<CashClosingCubit>().refresh(),
      context.read<TreasuryOverviewCubit>().load(),
      if (period != null && !period.isClosed) period.load(),
    ]);
  }

  void _scopeChanged(ClosingScope scope) => setState(() {
    _scope = scope;
    _periodFrom = null;
    _returnTo = null;
  });

  /// Retour depuis une journée ouverte dans la semaine ou le mois : la même
  /// période revient (son début est gardé).
  void _backToPeriod() => setState(() {
    _scope = _returnTo ?? _scope;
    _returnTo = null;
  });

  /// L'adresse a changé (F5, Précédent, lien) : l'écran la suit.
  void _followLocation(Map<String, String?> values) {
    final scope = TreasuryLocation.scopeOf(values[TreasuryLocation.viewParam]);
    final cubit = context.read<CashClosingCubit>();
    if (scope == ClosingScope.day) {
      if (_scope != scope) setState(() => _scope = scope);
      final day = TreasuryLocation.dayOf(values[TreasuryLocation.dayParam]);
      if (day == null) {
        cubit.goToday();
      } else if (day != cubit.state.date) {
        cubit.load(day);
      }
      return;
    }
    final from = TreasuryLocation.dayOf(values[TreasuryLocation.periodParam]);
    if (scope != _scope) {
      setState(() {
        _scope = scope;
        _periodFrom = from;
      });
      return;
    }
    final period = _period;
    if (period != null && !period.isClosed) period.goTo(from);
  }

  @override
  Widget build(BuildContext context) => ScreenBackScope(
    canPop: _returnTo == null || _scope != ClosingScope.day,
    onBack: _backToPeriod,
    // La page tirée se pose au-dessus du défilement, dans la page.
    child: PageRefreshScope(
      onRefresh: refresh,
      pull: false,
      child: BlocBuilder<CashClosingCubit, CashClosingState>(
        builder: (context, state) {
          _lastDay =
              state.day ??
              (state.status == CashClosingStatus.loading ? _lastDay : null);
          return LocationParamsSync(
            current: TreasuryLocation.closing(
              scope: _scope,
              date: state.date,
              today: state.businessDate,
              periodFrom: _periodFrom,
            ),
            onLocation: _followLocation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _banner(context, state),
                const SizedBox(height: AppSpacing.sectionGap),
                _content(context, state),
              ],
            ),
          );
        },
      ),
    ),
  );

  /// En direct : le réseau est là, et la journée n'est pas une photo. Hors de
  /// là, tout se lit et rien ne se clôture.
  bool _live(CashClosingState state) =>
      widget.online && state.snapshotAt == null;

  Widget _banner(BuildContext context, CashClosingState state) {
    final day = _lastDay;
    final shown = _scope == ClosingScope.day;
    return ClosingBanner(
      online: widget.online,
      snapshotAt: state.snapshotAt,
      failed: state.status == CashClosingStatus.failure,
      elsewhere:
          !shown ||
          (state.businessDate != null && state.date != state.businessDate),
      onOpenToday: _openToday,
      onReports: () => TreasuryNavigation.openReports(context),
      strip: day == null || day.registers.isEmpty || !shown
          ? null
          : _strip(state, day),
    );
  }

  Widget _strip(CashClosingState state, TreasuryDay day) {
    final close = widget.callbacks.close;
    final live = _live(state);
    final openReport = widget.callbacks.openReport;
    return EveningStrip(
      // Un autre jour se pose : seul un changement d'état surgit (M8).
      key: ValueKey(day.date),
      day: day,
      blocks: closingBlocksOf(
        state,
        day,
        canClose: close != null,
        // Pendant une lecture, la frise montre la journée d'avant : elle se
        // lit, elle ne se touche pas.
        online: live && state.day != null,
      ),
      onClose: (summary) => close?.call(summary),
      onOpenReport: !live || !day.dayClosed || openReport == null
          ? null
          : () => openReport(day),
    );
  }

  Widget _content(BuildContext context, CashClosingState state) {
    final businessDate = state.businessDate;
    final historyStart = state.historyStart;
    // Semaine et mois ne s'offrent qu'une fois les caisses connues : leurs
    // bornes viennent du jour du serveur et de la première mise en service.
    if (_scope != ClosingScope.day &&
        businessDate != null &&
        historyStart != null) {
      return _periodView(businessDate, historyStart);
    }
    // Le bandeau grandit quand ses tuiles arrivent : la caisse visée attend
    // qu'il soit en place pour venir en vue.
    final settled = context.select<TreasuryOverviewCubit, bool>(
      (cubit) => cubit.state.status != TreasuryOverviewStatus.loading,
    );
    return ClosingDayPane(
      state: state,
      callbacks: widget.callbacks,
      online: _live(state),
      filters: _tabs(),
      targetRegister:
          settled && (businessDate == null || state.date == businessDate)
          ? _target
          : null,
      onTargetReached: () {
        if (mounted) setState(() => _target = null);
      },
    );
  }

  Widget _periodView(DateTime businessDate, DateTime historyStart) =>
      BlocProvider(
        key: ValueKey(_scope),
        create: (_) => _period = CashPeriodCubit(
          GetIt.instance<TreasuryDayRepository>(),
          scope: _scope,
          today: businessDate,
          historyStart: historyStart,
          from: _periodFrom,
        )..load(),
        child: BlocListener<CashPeriodCubit, CashPeriodState>(
          listenWhen: (previous, current) => previous.from != current.from,
          listener: (context, period) => setState(
            () => _periodFrom = context.read<CashPeriodCubit>().isCurrent
                ? null
                : period.from,
          ),
          child: PeriodView(
            onOpenDay: _openDay,
            today: businessDate,
            filters: _tabs(),
            online: widget.online,
          ),
        ),
      );

  Widget _tabs() => ClosingScopeTabs(scope: _scope, onChanged: _scopeChanged);
}
