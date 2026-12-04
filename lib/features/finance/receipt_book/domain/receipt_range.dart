import 'package:equatable/equatable.dart';

/// Une plage du carnet, telle que le serveur la réserve (contrat S1 §2) :
/// `prefix` + numéro sur six chiffres, de [first] à [last].
class ReceiptRange extends Equatable {
  /// L'id de la DEMANDE (clé d'idempotence de la réservation).
  final String requestId;
  final String rangeId;
  final String deviceId;
  final String prefix;
  final int first;
  final int last;
  final DateTime? closedAt;

  const ReceiptRange({
    required this.requestId,
    required this.rangeId,
    required this.deviceId,
    required this.prefix,
    required this.first,
    required this.last,
    this.closedAt,
  });

  factory ReceiptRange.fromJson(Map<String, dynamic> j) => ReceiptRange(
    requestId: j['id'] as String,
    rangeId: j['rangeId'] as String,
    deviceId: j['deviceId'] as String,
    prefix: j['prefix'] as String,
    first: (j['first'] as num).toInt(),
    last: (j['last'] as num).toInt(),
    closedAt: DateTime.tryParse((j['closedAt'] as String?) ?? ''),
  );

  /// Le numéro complet, `CF-RC-2627-C2-000123`.
  static String format(String prefix, int number) =>
      '$prefix${number.toString().padLeft(6, '0')}';

  @override
  List<Object?> get props => [
    requestId,
    rangeId,
    deviceId,
    prefix,
    first,
    last,
    closedAt,
  ];
}
