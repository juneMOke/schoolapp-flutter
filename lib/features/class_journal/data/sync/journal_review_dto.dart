import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// Une ligne du flux `academics.journal-suivi`.
class JournalReviewDto {
  final String id;

  /// Les colonnes de `journal_suivi` que le serveur fixe.
  final Map<String, Object?> columns;

  const JournalReviewDto({required this.id, required this.columns});

  static JournalReviewDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final type = raw.text('type');
    final day = raw.day('jour');
    final at = raw.instant('faitLe');
    if (id == null || type == null || day == null || at == null) return null;
    return JournalReviewDto(
      id: id,
      columns: {
        'type': type,
        'jour': day,
        'semaine': raw.day('semaine'),
        'cours_id': raw.text('coursId'),
        'time_slot_id': raw.text('timeSlotId'),
        'parent_id': raw.text('parentId'),
        'texte': raw.text('texte'),
        'seances_json': switch (raw['seances']) {
          final List<Object?> sessions => jsonEncode(sessions),
          _ => null,
        },
        'actif': (raw.flag('actif') ?? true) ? 1 : 0,
        'auteur': raw.text('auteur'),
        'fait_le': at,
        'lu_le': raw.instant('luLe'),
        'server_updated_at': raw.instant('serverUpdatedAt'),
      },
    );
  }
}

class JournalReviewPageDto extends ParsedKeysetPage<JournalReviewDto> {
  const JournalReviewPageDto({required super.items, required super.page});

  factory JournalReviewPageDto.fromJson(Map<String, dynamic> json) {
    final parsed = ParsedKeysetPage.fromJson(json, JournalReviewDto.tryParse);
    return JournalReviewPageDto(items: parsed.items, page: parsed.page);
  }
}
