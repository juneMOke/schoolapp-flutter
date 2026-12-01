import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Une raison pour laquelle un dossier accepté par le serveur est « à
/// vérifier » (Inscriptions v1, Q2) : aujourd'hui, un numéro refusé parce
/// qu'il appartient déjà à un autre parent.
class ReviewNoteItem extends Equatable {
  final String code;
  final String? phone;
  final String? ownerName;

  /// `DUPLICATE_STUDENT` : l'élève existant que le serveur a reconnu, à
  /// rattacher (refus d'un dossier saisi hors ligne, Inscriptions v1).
  final String? studentId;
  final String? matriculationNumber;

  const ReviewNoteItem(
    this.code, {
    this.phone,
    this.ownerName,
    this.studentId,
    this.matriculationNumber,
  });

  static const phoneOwnedByOtherParent = 'PHONE_OWNED_BY_OTHER_PARENT';
  static const duplicateStudent = 'DUPLICATE_STUDENT';

  @override
  List<Object?> get props => [
    code,
    phone,
    ownerName,
    studentId,
    matriculationNumber,
  ];
}

/// La note stockée dans `enrollments.review_note` : des codes et leurs
/// arguments, jamais une phrase — l'écran la met en mots dans sa langue.
abstract final class ReviewNote {
  static String encode(List<ReviewNoteItem> items) => jsonEncode([
    for (final item in items)
      {
        'code': item.code,
        'phone': item.phone,
        'ownerName': item.ownerName,
        'studentId': ?item.studentId,
        'matriculationNumber': ?item.matriculationNumber,
      },
  ]);

  /// Illisible ou vide : aucune raison (la note ne fait jamais lever).
  static List<ReviewNoteItem> decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is Map && item['code'] is String)
            ReviewNoteItem(
              item['code'] as String,
              phone: item['phone'] as String?,
              ownerName: item['ownerName'] as String?,
              studentId: item['studentId'] as String?,
              matriculationNumber: item['matriculationNumber'] as String?,
            ),
      ];
    } on FormatException {
      return const [];
    }
  }
}
