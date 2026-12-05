import 'package:equatable/equatable.dart';

/// Une tablette du registre de l'école, telle que la direction la voit
/// (`GET /finance/devices`, contrat S1 §1).
class SchoolTablet extends Equatable {
  final String id;

  /// Code de caisse (`C2`), imprimé dans les numéros ; jamais réattribué.
  final String code;
  final String label;
  final DateTime? enrolledAt;

  /// `null` tant que la tablette est en service.
  final DateTime? revokedAt;

  const SchoolTablet({
    required this.id,
    required this.code,
    required this.label,
    this.enrolledAt,
    this.revokedAt,
  });

  bool get isActive => revokedAt == null;

  static SchoolTablet fromJson(Map<String, dynamic> json) => SchoolTablet(
    id: json['id'] as String,
    code: (json['code'] as String?) ?? '',
    label: (json['label'] as String?) ?? '',
    enrolledAt: DateTime.tryParse((json['enrolledAt'] as String?) ?? ''),
    revokedAt: DateTime.tryParse((json['revokedAt'] as String?) ?? ''),
  );

  @override
  List<Object?> get props => [id, code, label, enrolledAt, revokedAt];
}
