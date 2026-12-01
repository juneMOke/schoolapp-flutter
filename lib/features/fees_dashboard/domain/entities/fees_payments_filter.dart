import 'package:equatable/equatable.dart';

/// Les filtres de la liste **et** de ses deux exports (règle 14 : l'écran et
/// le papier ne divergent jamais). Ils ne s'appliquent pas au tableau de bord.
class FeesPaymentsFilter extends Equatable {
  /// Valeur du fil pour « élèves sans affectation active ».
  static const String unassignedClassroom = 'UNASSIGNED';

  /// Contenu dans le nom affiché « NOM Post-nom Prénom » (accents et casse
  /// ignorés, ordre des mots respecté) ou dans le numéro de reçu.
  final String query;

  /// `USD` | `CDF` ; `null` = toutes les devises.
  final String? currency;

  /// uuid | [unassignedClassroom] ; `null` = toutes les classes.
  final String? classroomId;

  /// Rubriques retenues : la **ligne entière** est gardée si l'une des siennes
  /// en fait partie. Vide = toutes.
  final List<String> feeCodes;

  const FeesPaymentsFilter({
    this.query = '',
    this.currency,
    this.classroomId,
    this.feeCodes = const [],
  });

  static const FeesPaymentsFilter none = FeesPaymentsFilter();

  bool get isEmpty =>
      query.trim().isEmpty &&
      currency == null &&
      classroomId == null &&
      feeCodes.isEmpty;

  FeesPaymentsFilter copyWith({
    String? query,
    Object? currency = _keep,
    Object? classroomId = _keep,
    List<String>? feeCodes,
  }) => FeesPaymentsFilter(
    query: query ?? this.query,
    currency: identical(currency, _keep) ? this.currency : currency as String?,
    classroomId: identical(classroomId, _keep)
        ? this.classroomId
        : classroomId as String?,
    feeCodes: feeCodes ?? this.feeCodes,
  );

  /// Les paramètres du fil — `feeCode` répété, une clé vide jamais envoyée.
  Map<String, dynamic> toQueryParameters() => {
    if (query.trim().isNotEmpty) 'q': query.trim(),
    'currency': ?currency,
    'classroomId': ?classroomId,
    if (feeCodes.isNotEmpty) 'feeCode': List<String>.of(feeCodes),
  };

  @override
  List<Object?> get props => [query.trim(), currency, classroomId, feeCodes];
}

const Object _keep = Object();
