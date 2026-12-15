import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';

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

  /// La classe de l'an dernier qui filtre « À relancer » (I9).
  static const reClassParam = 'classe_an_dernier';

  static const keys = [
    viewParam,
    periodParam,
    fromParam,
    toParam,
    reClassParam,
    ...InsTdbStudentFilter.keys,
  ];

  static const defaultPeriod = RhythmPeriod(RhythmPeriodKind.week);

  static const _periodWords = {
    RhythmPeriodKind.today: 'aujourdhui',
    RhythmPeriodKind.week: 'semaine',
    RhythmPeriodKind.month: 'mois',
    RhythmPeriodKind.opening: 'ouverture',
    RhythmPeriodKind.custom: 'precise',
  };

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Le serveur refuse en 400 un identifiant qui n'est pas un UUID.
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final InsTdbView view;
  final RhythmPeriod period;

  /// Les filtres de l'onglet Élèves ; ils ne s'écrivent que sur cet onglet.
  final InsTdbStudentFilter students;

  /// Ne s'écrit que sur l'onglet Réinscription.
  final String? reClass;

  const InsTdbAddress({
    this.view = InsTdbView.overview,
    this.period = defaultPeriod,
    this.students = InsTdbStudentFilter.none,
    this.reClass,
  });

  static const Object _keep = Object();

  InsTdbAddress copyWith({
    InsTdbView? view,
    RhythmPeriod? period,
    InsTdbStudentFilter? students,
    Object? reClass = _keep,
  }) => InsTdbAddress(
    view: view ?? this.view,
    period: period ?? this.period,
    students: students ?? this.students,
    reClass: identical(reClass, _keep) ? this.reClass : reClass as String?,
  );

  Map<String, String?> toParams() => {
    viewParam: view == InsTdbView.overview ? null : view.word,
    periodParam: period == defaultPeriod ? null : _periodWords[period.kind],
    fromParam: period.from,
    toParam: period.to,
    reClassParam: view == InsTdbView.reenrollment ? reClass : null,
    ...(view == InsTdbView.students
        ? students.toParams()
        : InsTdbStudentFilter.none.toParams()),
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
    final view = InsTdbView.of(values[viewParam]);
    return InsTdbAddress(
      view: view,
      period: period,
      students: view == InsTdbView.students
          ? InsTdbStudentFilter.fromParams(values)
          : InsTdbStudentFilter.none,
      reClass: view == InsTdbView.reenrollment
          ? values[reClassParam]?.trim().nullIfNotUuid
          : null,
    );
  }

  @override
  List<Object?> get props => [view, period, students, reClass];
}

extension on String {
  String? get nullIfNotUuid =>
      InsTdbAddress._uuid.hasMatch(this) ? toLowerCase() : null;
}
