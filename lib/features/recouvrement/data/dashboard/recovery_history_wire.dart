import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';

/// Le fil des lectures du lot 4 (Recouvrement v3) : arriérés des années
/// antérieures et courbe du taux. Lu à la main ; un champ requis absent est
/// une réponse illisible.
abstract final class RecoveryHistoryWire {
  /// `[]` quand le champ manque : une photo d'avant le lot 4.
  static List<RecoveryPriorArrear> priorArrearsFromJson(Object? json) => [
    if (json is List)
      for (final raw in json)
        if (raw is Map)
          RecoveryPriorArrear(
            currency: _str(raw['currency']),
            outstandingInCents: _int(raw['outstandingInCents']),
            students: _int(raw['students']),
          ),
  ];

  static RecoveryEvolution evolutionFromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('Recouvrement : courbe illisible.');
    }
    final points = json['points'];
    return RecoveryEvolution(
      asOf: _day(json['asOf']),
      granularity: RecoveryEvolutionGranularity.fromWire(
        json['granularity'] as String?,
      ),
      points: [
        if (points is List)
          for (final p in points)
            if (p is Map)
              RecoveryEvolutionPoint(
                periodEnd: _day(p['periodEnd']),
                currencies: [
                  for (final c in (p['currencies'] as List? ?? const []))
                    if (c is Map)
                      RecoveryEvolutionAmount(
                        currency: _str(c['currency']),
                        dueInCents: _int(c['dueInCents']),
                        paidInCents: _int(c['paidInCents']),
                        ratePercent: (c['ratePercent'] as num?)?.toInt(),
                      ),
                ],
              ),
      ],
    );
  }

  static String _str(Object? json) {
    if (json is String) return json;
    throw const FormatException('Recouvrement : texte attendu.');
  }

  static int _int(Object? json) {
    if (json is num) return json.toInt();
    throw const FormatException('Recouvrement : nombre attendu.');
  }

  /// Une date civile, lue par ses champs de calendrier.
  static DateTime _day(Object? json) {
    final d = DateTime.parse(_str(json));
    return DateTime(d.year, d.month, d.day);
  }
}
