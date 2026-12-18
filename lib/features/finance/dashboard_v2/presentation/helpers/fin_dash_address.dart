import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';

/// Les onglets du tableau de bord.
enum FinDashView {
  overview('ensemble'),
  journal('journal');

  const FinDashView(this.word);
  final String word;

  static FinDashView of(String? word) =>
      values.firstWhere((v) => v.word == word, orElse: () => overview);
}

/// L'état de la page tel qu'il vit dans l'adresse (Q2 = oui) : onglet,
/// période et filtres du journal. Une valeur par défaut n'y figure pas ; une
/// valeur retouchée à la main retombe sur le défaut, jamais sur une erreur.
class FinDashAddress extends Equatable {
  static const viewParam = 'onglet';
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';
  static const statusParam = 'statut';
  static const methodParam = 'moyen';
  static const queryParam = 'recherche';
  static const currencyParam = 'devise';
  static const classroomParam = 'classe';
  static const feeItemParam = 'rubrique';
  static const feeCodeParam = 'nature';
  static const pageParam = 'page';

  /// « Non affectés » dans l'adresse, lisible par un humain.
  static const unassignedValue = 'non-affectes';

  static const keys = [
    viewParam,
    periodParam,
    fromParam,
    toParam,
    statusParam,
    methodParam,
    queryParam,
    currencyParam,
    classroomParam,
    feeItemParam,
    feeCodeParam,
    pageParam,
  ];

  static const _periodWords = {
    FinDashPeriod.today: 'aujourdhui',
    FinDashPeriod.week: 'semaine',
    FinDashPeriod.month: 'mois',
    FinDashPeriod.schoolYear: 'annee',
    FinDashPeriod.custom: 'periode',
  };

  static const _statusWords = {
    FinJournalStatus.valid: 'valides',
    FinJournalStatus.cancelled: 'annules',
    FinJournalStatus.noReason: 'sans-motif',
  };

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
  static final _feeCode = RegExp(r'^[A-Z0-9_]{1,40}$');

  final FinDashView view;
  final FinDashWindow window;
  final FinJournalFilter filter;
  final int pageIndex;

  const FinDashAddress({
    this.view = FinDashView.overview,
    this.window = FinDashWindow.schoolYear,
    this.filter = FinJournalFilter.none,
    this.pageIndex = 0,
  });

  FinDashAddress copyWith({
    FinDashView? view,
    FinDashWindow? window,
    FinJournalFilter? filter,
    int? pageIndex,
  }) => FinDashAddress(
    view: view ?? this.view,
    window: window ?? this.window,
    filter: filter ?? this.filter,
    pageIndex: pageIndex ?? this.pageIndex,
  );

  /// Le journal ouvert sur [filter], page 1 (I2-I5).
  FinDashAddress openJournal(
    FinJournalFilter filter, {
    FinDashWindow? window,
  }) => FinDashAddress(
    view: FinDashView.journal,
    window: window ?? this.window,
    filter: filter,
  );

  Map<String, String?> toParams() {
    final f = filter;
    final classroom = f.classroomId;
    return {
      viewParam: view == FinDashView.overview ? null : view.word,
      periodParam: window.period == FinDashPeriod.schoolYear
          ? null
          : _periodWords[window.period],
      fromParam: window.isCustom ? FinDashWindow.isoDay(window.from!) : null,
      toParam: window.isCustom ? FinDashWindow.isoDay(window.to!) : null,
      statusParam: _statusWords[f.status],
      methodParam: f.method == FinPaymentMethod.mobileMoney
          ? 'mobile-money'
          : null,
      queryParam: f.query.trim().isEmpty ? null : f.query.trim(),
      currencyParam: f.currency,
      classroomParam: classroom == FinJournalFilter.unassignedClassroom
          ? unassignedValue
          : classroom,
      feeItemParam: f.feeItemId,
      feeCodeParam: f.feeItemId == null ? f.feeCode : null,
      pageParam: pageIndex == 0 ? null : '${pageIndex + 1}',
    };
  }

  factory FinDashAddress.fromParams(Map<String, String?> values) {
    String? v(String key) {
      final t = values[key]?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    final currency = v(currencyParam)?.toUpperCase();
    final classroom = v(classroomParam);
    final feeItem = v(feeItemParam);
    final feeCode = v(feeCodeParam)?.toUpperCase();
    final page = int.tryParse(v(pageParam) ?? '');
    return FinDashAddress(
      view: FinDashView.of(v(viewParam)),
      window: _window(v(periodParam), v(fromParam), v(toParam)),
      filter: FinJournalFilter(
        status: _statusWords.entries
            .firstWhere(
              (e) => e.value == v(statusParam),
              orElse: () => const MapEntry(FinJournalStatus.all, ''),
            )
            .key,
        method: v(methodParam) == 'mobile-money'
            ? FinPaymentMethod.mobileMoney
            : FinPaymentMethod.cash,
        query: v(queryParam) ?? '',
        currency: currency == 'USD' || currency == 'CDF' ? currency : null,
        classroomId: classroom == unassignedValue
            ? FinJournalFilter.unassignedClassroom
            : classroom != null && _uuid.hasMatch(classroom)
            ? classroom
            : null,
        feeItemId: feeItem != null && _id.hasMatch(feeItem) ? feeItem : null,
        feeCode:
            feeItem == null && feeCode != null && _feeCode.hasMatch(feeCode)
            ? feeCode
            : null,
      ),
      pageIndex: page == null || page < 1 ? 0 : page - 1,
    );
  }

  static FinDashWindow _window(String? word, String? from, String? to) {
    final period = _periodWords.entries
        .where((e) => e.value == word)
        .map((e) => e.key)
        .firstOrNull;
    switch (period) {
      case null || FinDashPeriod.schoolYear:
        return FinDashWindow.schoolYear;
      case FinDashPeriod.custom:
        if (from == null ||
            to == null ||
            !_day.hasMatch(from) ||
            !_day.hasMatch(to)) {
          return FinDashWindow.schoolYear;
        }
        final a = DateTime.tryParse(from);
        final b = DateTime.tryParse(to);
        if (a == null || b == null) return FinDashWindow.schoolYear;
        final w = FinDashWindow.custom(a, b);
        // Au-delà de ce que le serveur accepte : le défaut, pas un 400.
        return w.dayCount! > DashboardWindow.maxDayCount
            ? FinDashWindow.schoolYear
            : w;
      case final p:
        return FinDashWindow.of(p);
    }
  }

  @override
  List<Object?> get props => [view, window, filter, pageIndex];
}
