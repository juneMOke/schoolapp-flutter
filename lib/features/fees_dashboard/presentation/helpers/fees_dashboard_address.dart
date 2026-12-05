import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_period.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

/// La question de l'écran, telle qu'elle vit dans l'adresse (règle 13) : un F5
/// sur le web ne perd ni la période, ni les filtres, ni la page.
class FeesDashboardAddress extends Equatable {
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';
  static const queryParam = 'recherche';
  static const currencyParam = 'devise';
  static const classroomParam = 'classe';
  static const feeCodesParam = 'rubriques';
  static const pageParam = 'page';

  /// « Non affectés » dans l'adresse, lisible par un humain.
  static const unassignedValue = 'non-affectes';

  static const keys = [
    periodParam,
    fromParam,
    toParam,
    queryParam,
    currencyParam,
    classroomParam,
    feeCodesParam,
    pageParam,
  ];

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final _feeCode = RegExp(r'^[A-Z0-9_]+$');

  final TillWindow window;
  final FeesPaymentsFilter filter;
  final int pageIndex;

  const FeesDashboardAddress({
    this.window = const TillWindow.day(),
    this.filter = FeesPaymentsFilter.none,
    this.pageIndex = 0,
  });

  /// L'adresse d'un état ; une valeur par défaut n'y figure pas.
  Map<String, String?> toParams() {
    final custom = window.isCustom;
    final classroom = filter.classroomId;
    return {
      periodParam: window.period == TillPeriod.day
          ? null
          : window.period.apiValue,
      fromParam: custom ? SchoolDayCalendar.dayOf(window.from!) : null,
      toParam: custom ? SchoolDayCalendar.dayOf(window.to!) : null,
      queryParam: filter.query.trim().isEmpty ? null : filter.query.trim(),
      currencyParam: filter.currency,
      classroomParam: classroom == FeesPaymentsFilter.unassignedClassroom
          ? unassignedValue
          : classroom,
      feeCodesParam: filter.feeCodes.isEmpty ? null : filter.feeCodes.join(','),
      pageParam: pageIndex == 0 ? null : '${pageIndex + 1}',
    };
  }

  /// Lit une adresse, en retombant sur le défaut pour toute valeur douteuse :
  /// une adresse retouchée à la main ne doit jamais faire échouer l'écran.
  factory FeesDashboardAddress.fromParams(Map<String, String?> values) {
    final page = int.tryParse(values[pageParam] ?? '');
    final classroom = values[classroomParam]?.trim();
    final currency = values[currencyParam]?.trim().toUpperCase();
    return FeesDashboardAddress(
      window: _window(values[periodParam], values[fromParam], values[toParam]),
      filter: FeesPaymentsFilter(
        query: values[queryParam]?.trim() ?? '',
        currency: currency == 'USD' || currency == 'CDF' ? currency : null,
        // Une classe illisible serait refusée en 400 par le serveur, sans
        // issue : elle est ignorée comme toute valeur retouchée à la main.
        classroomId: classroom == unassignedValue
            ? FeesPaymentsFilter.unassignedClassroom
            : classroom != null && _uuid.hasMatch(classroom)
            ? classroom
            : null,
        feeCodes: [
          for (final code in (values[feeCodesParam] ?? '').split(','))
            if (_feeCode.hasMatch(code.trim().toUpperCase()))
              code.trim().toUpperCase(),
        ],
      ),
      pageIndex: page == null || page < 1 ? 0 : page - 1,
    );
  }

  static TillWindow _window(String? period, String? from, String? to) {
    switch (period) {
      case 'week':
        return const TillWindow.week();
      case 'month':
        return const TillWindow.month();
      case 'year':
        return const TillWindow.year();
      case 'custom':
        if (from == null ||
            to == null ||
            !SchoolDayCalendar.isDay(from) ||
            !SchoolDayCalendar.isDay(to)) {
          return const TillWindow.day();
        }
        var start = DateTime.parse(from);
        var end = DateTime.parse(to);
        if (start.isAfter(end)) (start, end) = (end, start);
        if (DashboardWindow(from: start, to: end).dayCount >
            DashboardWindow.maxDayCount) {
          return const TillWindow.day();
        }
        return TillWindow.custom(from: start, to: end);
      default:
        return const TillWindow.day();
    }
  }

  @override
  List<Object?> get props => [window, filter, pageIndex];
}
