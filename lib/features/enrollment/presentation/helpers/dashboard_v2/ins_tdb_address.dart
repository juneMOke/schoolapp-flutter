import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';

/// Les onglets du tableau de bord.
enum InsTdbView {
  overview('ensemble'),
  students('eleves'),
  reenrollment('reinscription');

  final String word;
  const InsTdbView(this.word);

  static InsTdbView of(String? word) => values.firstWhere(
    (v) => v.word == word,
    orElse: () => InsTdbView.overview,
  );
}

/// L'état de la page tel qu'il vit dans l'adresse (Q2, I11) : un F5 ou
/// Précédent retrouve l'onglet et la période. Une valeur par défaut n'y
/// figure pas ; une valeur retouchée à la main retombe sur le défaut.
class InsTdbAddress extends Equatable {
  static const viewParam = 'onglet';
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';

  static const keys = [viewParam, periodParam, fromParam, toParam];

  static const defaultPeriod = RhythmPeriod(RhythmPeriodKind.week);

  static const _periodWords = {
    RhythmPeriodKind.today: 'aujourdhui',
    RhythmPeriodKind.week: 'semaine',
    RhythmPeriodKind.month: 'mois',
    RhythmPeriodKind.opening: 'ouverture',
    RhythmPeriodKind.custom: 'precise',
  };

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final InsTdbView view;
  final RhythmPeriod period;

  const InsTdbAddress({
    this.view = InsTdbView.overview,
    this.period = defaultPeriod,
  });

  InsTdbAddress copyWith({InsTdbView? view, RhythmPeriod? period}) =>
      InsTdbAddress(view: view ?? this.view, period: period ?? this.period);

  Map<String, String?> toParams() => {
    viewParam: view == InsTdbView.overview ? null : view.word,
    periodParam: period == defaultPeriod ? null : _periodWords[period.kind],
    fromParam: period.from,
    toParam: period.to,
  };

  factory InsTdbAddress.fromParams(Map<String, String?> values) {
    final word = values[periodParam];
    final kind = _periodWords.entries
        .where((e) => e.value == word)
        .map((e) => e.key)
        .firstOrNull;
    RhythmPeriod period = defaultPeriod;
    if (kind == RhythmPeriodKind.custom) {
      final from = values[fromParam];
      final to = values[toParam];
      // Des bornes illisibles ou inversées : la période par défaut, plutôt
      // qu'un 400 du serveur.
      if (from != null &&
          to != null &&
          _day.hasMatch(from) &&
          _day.hasMatch(to) &&
          DateTime.tryParse(from) != null &&
          DateTime.tryParse(to) != null &&
          from.compareTo(to) <= 0) {
        period = RhythmPeriod.custom(from: from, to: to);
      }
    } else if (kind != null) {
      period = RhythmPeriod(kind);
    }
    return InsTdbAddress(
      view: InsTdbView.of(values[viewParam]),
      period: period,
    );
  }

  @override
  List<Object?> get props => [view, period];
}
