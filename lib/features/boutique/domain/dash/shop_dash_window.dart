import 'package:equatable/equatable.dart';

/// Les périodes du tableau de bord ; [all] ne sert qu'au journal : il couvre
/// aussi les années passées (ce qui reste à remettre ne s'oublie pas).
enum ShopPeriod {
  today('TODAY'),
  week('WEEK'),
  month('MONTH'),
  year('YEAR'),
  all('ALL');

  const ShopPeriod(this.wire);
  final String wire;

  static ShopPeriod? fromWire(Object? wire) =>
      values.where((p) => p.wire == wire).firstOrNull;
}

/// La fenêtre du journal : une période, ou les jours d'une barre du rythme.
class ShopDashWindow extends Equatable {
  final ShopPeriod period;

  /// Posés ensemble ou pas du tout (400 sinon). La [period] du tableau de bord
  /// reste derrière : retirer le jour y revient.
  final DateTime? from;
  final DateTime? to;

  const ShopDashWindow(this.period) : from = null, to = null;

  const ShopDashWindow.days(this.period, DateTime this.from, DateTime this.to);

  static const month = ShopDashWindow(ShopPeriod.month);

  bool get hasDays => from != null && to != null;

  /// Sans les jours.
  ShopDashWindow get plain => ShopDashWindow(period);

  Map<String, dynamic> toQuery() => hasDays
      ? {'from': isoDay(from!), 'to': isoDay(to!)}
      : {'period': period.wire};

  static String isoDay(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [period, from, to];
}
