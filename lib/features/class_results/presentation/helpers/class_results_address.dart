import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';

/// La page telle qu'elle vit dans l'adresse (règle 13) : la classe, la
/// cible, la vue et les filtres, puis l'élève dont la fiche est ouverte.
///
/// Les documents (bulletin, feuille d'évolution) n'y sont **pas** : la
/// feuille est une pièce numérotée, un F5 en consommerait un numéro de plus.
/// Une valeur douteuse retombe sur le défaut, jamais sur une erreur.
class ClassResultsAddress extends Equatable {
  static const classParam = 'classe';
  static const cibleParam = 'cible';
  static const studentParam = 'eleve';
  static const viewParam = 'vue';
  static const outcomeParam = 'filtre';

  static const keys = [
    classParam,
    cibleParam,
    studentParam,
    viewParam,
    outcomeParam,
  ];

  static final _key = RegExp(r'^[A-Z0-9_:]{1,64}$');
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final String? classroomId;
  final String? cibleKey;
  final String? studentId;
  final ClassResultsFilters filters;

  const ClassResultsAddress({
    this.classroomId,
    this.cibleKey,
    this.studentId,
    this.filters = const ClassResultsFilters(),
  });

  Map<String, String?> toParams() => {
    classParam: classroomId,
    cibleParam: classroomId == null ? null : cibleKey,
    studentParam: classroomId == null ? null : studentId,
    viewParam: filters.tab == ClassResultsTab.courses ? 'cours' : null,
    outcomeParam: switch (filters.outcome) {
      ClassResultsOutcome.all => null,
      ClassResultsOutcome.support => 'echec',
      ClassResultsOutcome.rising => 'progres',
      ClassResultsOutcome.falling => 'baisse',
      ClassResultsOutcome.unranked => 'non-classes',
    },
  };

  factory ClassResultsAddress.fromParams(Map<String, String?> values) {
    final classroom = _uuidOf(values[classParam]);
    return ClassResultsAddress(
      classroomId: classroom,
      cibleKey: classroom == null ? null : _keyOf(values[cibleParam]),
      studentId: classroom == null ? null : _uuidOf(values[studentParam]),
      filters: ClassResultsFilters(
        tab: values[viewParam] == 'cours'
            ? ClassResultsTab.courses
            : ClassResultsTab.ranking,
        outcome: switch (values[outcomeParam]) {
          'echec' => ClassResultsOutcome.support,
          'progres' => ClassResultsOutcome.rising,
          'baisse' => ClassResultsOutcome.falling,
          'non-classes' => ClassResultsOutcome.unranked,
          _ => ClassResultsOutcome.all,
        },
      ),
    );
  }

  static String? _keyOf(String? raw) {
    final value = raw?.trim();
    return value != null && _key.hasMatch(value) ? value : null;
  }

  static String? _uuidOf(String? raw) {
    final value = raw?.trim();
    return value != null && _uuid.hasMatch(value) ? value : null;
  }

  @override
  List<Object?> get props => [classroomId, cibleKey, studentId, filters];
}
