import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

enum ShopDashView { overview, journal }

/// L'état de la page tel qu'il vit dans l'adresse (Q2). Un défaut n'y figure
/// pas ; une valeur illisible retombe sur le défaut.
class ShopDashAddress extends Equatable {
  static const viewParam = 'onglet';
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';
  static const statusParam = 'statut';
  static const byParam = 'vue';
  static const queryParam = 'recherche';
  static const currencyParam = 'devise';
  static const familyParam = 'famille';
  static const articleParam = 'article';
  static const overdueParam = 'retard';
  static const pageParam = 'page';

  static const journalWord = 'journal';
  static const _studentWord = 'eleve';
  static const _yes = 'oui';

  static const keys = [
    viewParam,
    periodParam,
    fromParam,
    toParam,
    statusParam,
    byParam,
    queryParam,
    currencyParam,
    familyParam,
    articleParam,
    overdueParam,
    pageParam,
  ];

  static const _periodWords = {
    ShopPeriod.today: 'aujourdhui',
    ShopPeriod.week: 'semaine',
    ShopPeriod.month: 'mois',
    ShopPeriod.year: 'annee',
    ShopPeriod.all: 'tout',
  };

  static const _statusWords = {
    SaleStatus.delivered: 'remises',
    SaleStatus.toDeliver: 'a-remettre',
    SaleStatus.cancelled: 'annulees',
  };

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _id = RegExp(r'^[0-9a-fA-F-]{36}$');

  final ShopDashView view;
  final ShopDashWindow window;
  final ShopJournalFilter filter;
  final int page;

  const ShopDashAddress({
    this.view = ShopDashView.overview,
    this.window = ShopDashWindow.month,
    this.filter = ShopJournalFilter.none,
    this.page = 0,
  });

  /// La période des chiffres : « tout » n'existe qu'au journal.
  ShopPeriod get dashPeriod =>
      window.period == ShopPeriod.all ? ShopPeriod.year : window.period;

  ShopDashAddress copyWith({
    ShopDashView? view,
    ShopDashWindow? window,
    ShopJournalFilter? filter,
    int page = 0,
  }) => ShopDashAddress(
    view: view ?? this.view,
    window: window ?? this.window,
    filter: filter ?? this.filter,
    page: page,
  );

  ShopDashAddress _open(ShopJournalFilter filter, {ShopDashWindow? window}) =>
      ShopDashAddress(
        view: ShopDashView.journal,
        window: window ?? this.window.plain,
        filter: filter,
      );

  // Ce qu'ouvrent les tuiles, les points et les graphiques (I2 à I6).

  ShopDashAddress openSales() => _open(ShopJournalFilter.none);

  ShopDashAddress openStudents() =>
      _open(const ShopJournalFilter(view: ShopJournalView.student));

  /// Ce qui reste dû ne s'arrête pas à l'année : la liste non plus.
  ShopDashAddress openToDeliver({bool overdue = false}) => _open(
    ShopJournalFilter(status: SaleStatus.toDeliver, overdue: overdue),
    window: const ShopDashWindow(ShopPeriod.all),
  );

  ShopDashAddress openCancelled() =>
      _open(const ShopJournalFilter(status: SaleStatus.cancelled));

  ShopDashAddress openBar(String currency, ShopBar bar) => _open(
    ShopJournalFilter(currency: currency),
    window: ShopDashWindow.days(dashPeriod, bar.from, bar.to),
  );

  ShopDashAddress openFamily(ArticleFamily family) =>
      _open(ShopJournalFilter(family: family));

  ShopDashAddress openArticle(String articleId) =>
      _open(ShopJournalFilter(articleId: articleId));

  Map<String, String?> toParams() => {
    viewParam: view == ShopDashView.journal ? journalWord : null,
    periodParam: window.period == ShopPeriod.month
        ? null
        : _periodWords[window.period],
    fromParam: window.hasDays ? ShopDashWindow.isoDay(window.from!) : null,
    toParam: window.hasDays ? ShopDashWindow.isoDay(window.to!) : null,
    statusParam: _statusWords[filter.status],
    byParam: filter.view == ShopJournalView.student ? _studentWord : null,
    queryParam: filter.query.trim().isEmpty ? null : filter.query.trim(),
    currencyParam: filter.currency,
    familyParam: filter.family?.wire.toLowerCase(),
    articleParam: filter.articleId,
    overdueParam: filter.overdue ? _yes : null,
    pageParam: page == 0 ? null : '${page + 1}',
  };

  factory ShopDashAddress.fromParams(Map<String, String?> values) {
    String? v(String key) {
      final text = values[key]?.trim() ?? '';
      return text.isEmpty ? null : text;
    }

    T? word<T>(Map<T, String> words, String key) =>
        words.entries.where((e) => e.value == v(key)).firstOrNull?.key;

    final currency = v(currencyParam)?.toUpperCase();
    final article = v(articleParam);
    final page = int.tryParse(v(pageParam) ?? '') ?? 1;
    return ShopDashAddress(
      view: v(viewParam) == journalWord
          ? ShopDashView.journal
          : ShopDashView.overview,
      window: _window(
        word(_periodWords, periodParam) ?? ShopPeriod.month,
        v(fromParam),
        v(toParam),
      ),
      filter: ShopJournalFilter(
        status: word(_statusWords, statusParam),
        view: v(byParam) == _studentWord
            ? ShopJournalView.student
            : ShopJournalView.sale,
        query: v(queryParam) ?? '',
        currency: currency == 'USD' || currency == 'CDF' ? currency : null,
        family: ArticleFamily.fromWire(v(familyParam)?.toUpperCase()),
        articleId: article != null && _id.hasMatch(article) ? article : null,
        overdue: v(overdueParam) == _yes,
      ),
      page: page < 1 ? 0 : page - 1,
    );
  }

  static ShopDashWindow _window(ShopPeriod period, String? from, String? to) {
    if (from == null ||
        to == null ||
        !_day.hasMatch(from) ||
        !_day.hasMatch(to)) {
      return ShopDashWindow(period);
    }
    final a = DateTime.tryParse(from);
    final b = DateTime.tryParse(to);
    return a == null || b == null || b.isBefore(a)
        ? ShopDashWindow(period)
        : ShopDashWindow.days(period, a, b);
  }

  @override
  List<Object?> get props => [view, window, filter, page];
}
