import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';

/// Compose l'historique du dossier (R14, contrat §2.7) à partir des lignes
/// locales, du plus récent au plus ancien. Pur : aucune lecture.
abstract final class DossierHistoryBuilder {
  static List<DossierHistoryEntry> build({
    required Map<String, Object?> enrollment,
    required List<DossierEventRow> events,
    required List<Map<String, Object?>> suspensions,
    required Map<String, Object?>? photo,
    required List<Map<String, Object?>> documents,
    required List<Map<String, Object?>> feePayments,
    required List<String> pendingSections,
    required bool pending,
  }) {
    final entries = <DossierHistoryEntry>[
      ?_confirmed(enrollment),
      for (final e in events) ?_event(e),
      for (final s in suspensions) ..._suspension(s),
      ?_photo(photo),
      for (final d in documents) ?_document(d),
      for (final p in feePayments) ?_fee(p),
      if (pending && pendingSections.isNotEmpty)
        DossierHistoryEntry(
          kind: DossierHistoryKind.edited,
          // L'instant de l'enregistrement ; `updated_at`, qu'un refus
          // déplace, seulement en repli (ligne d'avant la colonne).
          at:
              _epoch(enrollment['dossier_saved_at']) ??
              _epoch(enrollment['updated_at']) ??
              DateTime.now(),
          sections: sectionsOf(pendingSections),
          pending: true,
          mine: true,
        ),
    ];
    // Plus récent d'abord ; à égalité, l'ordre de composition (stable).
    final indexed = entries.indexed.toList()
      ..sort((a, b) {
        final byDate = b.$2.at.compareTo(a.$2.at);
        return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
      });
    return [for (final (_, e) in indexed) e];
  }

  /// Les sections dans l'ordre du contrat (§2.3), codes inconnus écartés.
  static List<DossierSection> sectionsOf(Iterable<String> wires) {
    final known = {for (final w in wires) ?DossierSection.fromWire(w)};
    return [
      for (final s in DossierSection.values)
        if (known.contains(s)) s,
    ];
  }

  static DossierAuthor? author(Object? id, Object? name) =>
      id == null && name == null
      ? null
      : DossierAuthor(id: id as String?, name: name as String?);

  /// « Inscription confirmée » : `recordedAt`, sinon la date d'inscription
  /// sans heure (jamais `createdAt`, contrat §2.1).
  static DossierHistoryEntry? _confirmed(Map<String, Object?> e) {
    final recorded = _instant(e['recorded_at']);
    final day = DateTime.tryParse(e['enrollment_date'] as String? ?? '');
    if (recorded == null && day == null) return null;
    return DossierHistoryEntry(
      kind: DossierHistoryKind.confirmed,
      at: recorded ?? day!,
      dateOnly: recorded == null,
      author: author(e['confirmed_by_id'], e['confirmed_by_name']),
    );
  }

  static DossierHistoryEntry? _event(DossierEventRow e) {
    final at = _instant(e.occurredAt);
    if (at == null) return null;
    final by = author(e.authorId, e.authorName);
    return switch (e.kind) {
      'CONFIRMED' when e.missing.isNotEmpty => DossierHistoryEntry(
        kind: DossierHistoryKind.recordedIncomplete,
        at: at,
        author: by,
        missing: [for (final m in e.missing) ?DossierGap.fromWire(m)],
      ),
      'EDITED' => DossierHistoryEntry(
        kind: DossierHistoryKind.edited,
        at: at,
        author: by,
        sections: sectionsOf(e.sections),
      ),
      'CLASS_CHANGED' => DossierHistoryEntry(
        kind: DossierHistoryKind.classChanged,
        at: at,
        author: by,
      ),
      // Un CONFIRMED complet double « Inscription confirmée » ; un type
      // inconnu (serveur plus récent) se tait.
      _ => null,
    };
  }

  static List<DossierHistoryEntry> _suspension(Map<String, Object?> s) {
    final since = _instant(s['suspended_at']);
    final until = _instant(s['reactivated_at']);
    final pending = s['sync_status'] != 'SYNCED';
    return [
      if (since != null)
        DossierHistoryEntry(
          kind: DossierHistoryKind.deactivated,
          at: since,
          author: author(
            s['suspended_by_user_id'],
            s['suspended_by_user_name'],
          ),
          reason: s['reason'] as String?,
          pending: pending && s['pending_op'] == 'SUSPEND',
        ),
      if (until != null)
        DossierHistoryEntry(
          kind: DossierHistoryKind.reactivated,
          at: until,
          author: author(
            s['reactivated_by_user_id'],
            s['reactivated_by_user_name'],
          ),
          pending: pending && s['pending_op'] == 'REACTIVATE',
        ),
    ];
  }

  /// La photo en cours seulement (une ligne par élève, contrat §2.6).
  static DossierHistoryEntry? _photo(Map<String, Object?>? p) {
    if (p == null) return null;
    final op = p['pending_op'];
    if (op == 'DELETE') return null;
    if (op == 'PUT' && p['pending_sha256'] != null) {
      final at = _instant(p['pending_at']);
      return at == null
          ? null
          : DossierHistoryEntry(
              kind: DossierHistoryKind.photoAdded,
              at: at,
              pending: true,
            );
    }
    final at = _instant(p['taken_at']);
    if (p['sha256'] == null || at == null) return null;
    return DossierHistoryEntry(
      kind: DossierHistoryKind.photoAdded,
      at: at,
      author: author(p['updated_by_id'], p['updated_by_name']),
    );
  }

  static DossierHistoryEntry? _document(Map<String, Object?> d) {
    final at = _instant(d['captured_at']);
    if (at == null) return null;
    return DossierHistoryEntry(
      kind: DossierHistoryKind.documentAdded,
      at: at,
      author: author(d['created_by_id'], d['created_by_name']),
      documentKind: StudentDocumentKind.fromWire(d['kind'] as String?),
      pending: d['sync_status'] != 'SYNCED',
    );
  }

  static DossierHistoryEntry? _fee(Map<String, Object?> p) {
    final at = _instant(p['paid_at']);
    final amount = (p['amount'] as num?)?.toInt() ?? 0;
    if (at == null || amount <= 0) return null;
    return DossierHistoryEntry(
      kind: DossierHistoryKind.feeReceived,
      at: at,
      // Le jour seul (img11) : l'heure d'un versement n'aide pas ici.
      dateOnly: true,
      author: author(p['author_id'], p['author_name']),
      amountCents: amount,
      currency: (p['currency'] as String?)?.trim().toUpperCase(),
      pending: p['sync_status'] != 'SYNCED',
    );
  }

  static DateTime? _instant(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toUtc() : null;

  static DateTime? _epoch(Object? raw) => raw is int && raw > 0
      ? DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true)
      : null;
}
