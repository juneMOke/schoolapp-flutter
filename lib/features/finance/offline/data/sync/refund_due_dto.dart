import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// Un remboursement à faire (`RefundDueDelta`, contrat §1.6). Une ligne sans
/// id, élève, devise ou montant est écartée ; le reste de la page passe.
class RefundDueDto {
  final String id;
  final String studentId;
  final String? academicYearId;
  final String currency;
  final int amountInCents;

  /// `DUE`, `SETTLED` ou `CANCELLED`.
  final String status;
  final String? revisionId;
  final String? createdAt;

  const RefundDueDto({
    required this.id,
    required this.studentId,
    required this.academicYearId,
    required this.currency,
    required this.amountInCents,
    required this.status,
    this.revisionId,
    this.createdAt,
  });

  static RefundDueDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final studentId = raw.text('studentId');
    final currency = raw.text('currency');
    final status = raw.text('status');
    final cents = raw['amountInCents'];
    if (id == null ||
        studentId == null ||
        currency == null ||
        status == null ||
        cents is! num) {
      return null;
    }
    return RefundDueDto(
      id: id,
      studentId: studentId,
      academicYearId: raw.text('academicYearId'),
      currency: currency,
      amountInCents: cents.toInt(),
      status: status,
      revisionId: raw.text('revisionId'),
      createdAt: raw.instant('createdAt'),
    );
  }
}

/// Page du flux `finance.refund-dues`.
class RefundDuePageDto extends ParsedKeysetPage<RefundDueDto> {
  RefundDuePageDto._(ParsedKeysetPage<RefundDueDto> parsed)
    : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory RefundDuePageDto.fromJson(Map<String, dynamic> json) =>
      RefundDuePageDto._(
        ParsedKeysetPage.fromJson(json, RefundDueDto.tryParse),
      );
}
