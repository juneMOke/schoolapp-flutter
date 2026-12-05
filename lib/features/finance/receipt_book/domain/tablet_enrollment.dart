import 'package:equatable/equatable.dart';

/// La tablette, enregistrée auprès de l'école (audit FAC-01, contrat S1) :
/// sa clé publique est connue du serveur, et son **code de caisse** (`C2`)
/// entre dans chaque numéro du carnet.
class TabletEnrollment extends Equatable {
  /// `uuid5(installation, "<école>:<génération>")` — celui que portent les
  /// versements (doublons FAC-11), avant comme après l'enregistrement.
  final String deviceId;

  /// Attribué par le serveur, jamais réattribué.
  final String code;
  final String label;
  final int generation;
  final DateTime? enrolledAt;
  final DateTime? revokedAt;

  const TabletEnrollment({
    required this.deviceId,
    required this.code,
    required this.label,
    required this.generation,
    this.enrolledAt,
    this.revokedAt,
  });

  bool get isRevoked => revokedAt != null;

  TabletEnrollment revoked(DateTime at) => TabletEnrollment(
    deviceId: deviceId,
    code: code,
    label: label,
    generation: generation,
    enrolledAt: enrolledAt,
    revokedAt: at,
  );

  Map<String, Object?> toJson() => {
    'deviceId': deviceId,
    'code': code,
    'label': label,
    'generation': generation,
    'enrolledAt': enrolledAt?.toUtc().toIso8601String(),
    'revokedAt': revokedAt?.toUtc().toIso8601String(),
  };

  static TabletEnrollment? tryFromJson(Map<String, dynamic> j) {
    final deviceId = j['deviceId'];
    final code = j['code'];
    if (deviceId is! String || code is! String) return null;
    return TabletEnrollment(
      deviceId: deviceId,
      code: code,
      label: (j['label'] as String?) ?? '',
      generation: (j['generation'] as num?)?.toInt() ?? 0,
      enrolledAt: DateTime.tryParse((j['enrolledAt'] as String?) ?? ''),
      revokedAt: DateTime.tryParse((j['revokedAt'] as String?) ?? ''),
    );
  }

  @override
  List<Object?> get props => [
    deviceId,
    code,
    label,
    generation,
    enrolledAt,
    revokedAt,
  ];
}
