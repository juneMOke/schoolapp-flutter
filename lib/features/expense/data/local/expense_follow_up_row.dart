import 'dart:convert';

import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';

/// Les colonnes que la v2 ajoute à une ligne de `expenses` (v211, contrat
/// `DEPENSES_V2_CONTRAT_BACK` §2.2) — toutes attribuées par le serveur, sauf
/// [submittedAt] que le poste pose d'avance au dépôt et au retour en attente.
class ExpenseFollowUpRow {
  /// ISO-8601 UTC : le dépôt, puis le dernier retour en attente.
  final String? submittedAt;

  /// `BS-2026-0287` ; `null` tant que le serveur n'a pas accusé la création.
  final String? slipNumber;
  final String? insufficientFundsReason;
  final bool selfApproved;

  /// Les fiches des pièces jointes, en JSON (liste).
  final String? attachments;

  const ExpenseFollowUpRow({
    this.submittedAt,
    this.slipNumber,
    this.insufficientFundsReason,
    this.selfApproved = false,
    this.attachments,
  });

  static const ExpenseFollowUpRow none = ExpenseFollowUpRow();

  factory ExpenseFollowUpRow.fromMap(Map<String, Object?> map) =>
      ExpenseFollowUpRow(
        submittedAt: map['submitted_at'] as String?,
        slipNumber: map['disbursement_slip_number'] as String?,
        insufficientFundsReason: map['insufficient_funds_reason'] as String?,
        selfApproved: ((map['self_approved'] as num?)?.toInt() ?? 0) != 0,
        attachments: map['attachments'] as String?,
      );

  /// Lecture du delta : ne lève jamais, une forme inattendue se lit absente.
  factory ExpenseFollowUpRow.fromWire(Map<Object?, Object?> raw) {
    String? text(String key) {
      final value = raw[key];
      if (value is! String) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final attachments = raw['attachments'];
    return ExpenseFollowUpRow(
      submittedAt: DateTime.tryParse(
        text('submittedAt') ?? '',
      )?.toUtc().toIso8601String(),
      slipNumber: text('disbursementSlipNumber'),
      insufficientFundsReason: text('insufficientFundsReason'),
      selfApproved: raw['selfApproved'] == true,
      attachments: attachments is List ? jsonEncode(attachments) : null,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'submitted_at': submittedAt,
    'disbursement_slip_number': slipNumber,
    'insufficient_funds_reason': insufficientFundsReason,
    'self_approved': selfApproved ? 1 : 0,
    'attachments': attachments,
  };

  /// Ce qu'un delta réécrit. Un serveur d'avant la v2 ne porte ni le dépôt,
  /// ni le numéro de bon, ni les pièces : leur absence n'efface rien.
  Map<String, Object?> toServerMap() => <String, Object?>{
    'submitted_at': ?submittedAt,
    'disbursement_slip_number': ?slipNumber,
    'insufficient_funds_reason': insufficientFundsReason,
    'self_approved': selfApproved ? 1 : 0,
    'attachments': ?attachments,
  };

  DateTime? get submittedInstant => _instant(submittedAt);

  /// Les fiches lisibles ; une fiche sans identifiant, sans nature connue ou
  /// sans type est écartée.
  List<ExpenseAttachment> get attachmentList {
    final source = attachments;
    if (source == null) return const [];
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      return const [];
    }
    if (decoded is! List) return const [];
    return [for (final item in decoded) ?_attachment(item)];
  }

  static ExpenseAttachment? _attachment(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final kind = ExpenseAttachmentKind.fromWire(raw['kind']);
    final type = raw['contentType'];
    if (id is! String || id.isEmpty || kind == null || type is! String) {
      return null;
    }
    final size = raw['sizeBytes'];
    final uploadedAt = raw['uploadedAt'];
    return ExpenseAttachment(
      id: id,
      kind: kind,
      contentType: type,
      sizeBytes: size is num ? size.toInt() : null,
      uploadedAt: uploadedAt is String ? _instant(uploadedAt) : null,
    );
  }

  static DateTime? _instant(String? raw) =>
      raw == null ? null : DateTime.tryParse(raw)?.toUtc();
}
