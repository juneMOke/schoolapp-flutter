/// Un brouillon à fermer au serveur. [unsure] : son « commencer » est parti
/// sans réponse lue ; il faut d'abord le renvoyer pour savoir ce qu'il a ouvert.
typedef DraftClosing = ({String id, bool unsure});

/// Ce que l'en-tête d'une classe doit encore dire au serveur : les brouillons à
/// fermer, dans l'ordre, puis le brouillon à commencer.
///
/// Un « commencer » abandonné après son départ n'est ni oublié (le brouillon du
/// serveur reviendrait au tirage), ni suivi d'un ABANDON à l'aveugle : s'il
/// avait rejoint le brouillon ouvert par un autre appareil (alias, A9),
/// l'abandon détruirait le travail de l'autre. Il est renvoyé — le serveur
/// reconnaît son id —, et sa réponse dit s'il faut abandonner.
class PendingDraftGesture {
  final String? start;

  /// Le « commencer » est parti au moins une fois.
  final bool sent;
  final List<DraftClosing> closings;

  const PendingDraftGesture({
    this.start,
    this.sent = false,
    this.closings = const [],
  });

  static const none = PendingDraftGesture();

  static const _start = 'START';
  static const _startSent = 'START_SENT';
  static const _abandon = 'ABANDON';

  /// Un « commencer » jamais parti qui attend d'abord des abandons.
  static const _restart = 'RESTART';

  bool get isEmpty => start == null && closings.isEmpty;

  /// Rien d'autre ne part pour la classe tant qu'on ne sait pas.
  bool get waits => closings.any((c) => c.unsure);

  /// Le brouillon que l'écran montre pour cette ligne d'en-tête : celui qu'on
  /// commence, aucun si l'on ne fait que fermer, sinon celui du serveur.
  static String? shownDraftOf(Map<String, Object?> row) =>
      switch (row['pending_gesture']) {
        null => row['draft_id'] as String?,
        _abandon => null,
        _ => row['pending_draft_id'] as String?,
      };

  /// [shownDraftOf] en SQL, sur l'en-tête d'alias `h`.
  static const shownDraftSql =
      'CASE WHEN h.pending_gesture IS NULL THEN h.draft_id '
      "WHEN h.pending_gesture = '$_abandon' THEN NULL "
      'ELSE h.pending_draft_id END';

  factory PendingDraftGesture.fromRow(Map<String, Object?>? row) {
    final gesture = row?['pending_gesture'];
    if (row == null || gesture == null) return none;
    final draft = row['pending_draft_id']! as String;
    final others = _read(row['pending_abandon_draft_id'] as String?);
    return gesture == _abandon
        ? PendingDraftGesture(closings: [..._read(draft), ...others])
        : PendingDraftGesture(
            start: draft,
            sent: gesture == _startSent,
            closings: others,
          );
  }

  Map<String, Object?> toRow() {
    final start = this.start;
    final rest = start == null ? closings.skip(1) : closings;
    return {
      'pending_gesture': isEmpty
          ? null
          : start == null
          ? _abandon
          : sent
          ? _startSent
          : closings.isEmpty
          ? _start
          : _restart,
      'pending_draft_id': isEmpty ? null : start ?? _write(closings.take(1)),
      'pending_abandon_draft_id': rest.isEmpty ? null : _write(rest),
    };
  }

  /// Commencer [draftId], une fois fermé ce qui doit l'être.
  PendingDraftGesture starting(String draftId) => PendingDraftGesture(
    start: draftId,
    closings: [
      ...closings,
      if (start case final old? when sent) (id: old, unsure: true),
    ],
  );

  /// Abandonner [draftId] : rien à dire s'il n'est jamais parti.
  PendingDraftGesture abandoning(String draftId) => start != draftId
      ? PendingDraftGesture(
          start: start,
          sent: sent,
          closings: [...closings, (id: draftId, unsure: false)],
        )
      : PendingDraftGesture(
          closings: [...closings, if (sent) (id: draftId, unsure: true)],
        );

  /// Le « commencer » part.
  PendingDraftGesture sending() =>
      PendingDraftGesture(start: start, sent: true, closings: closings);

  /// [draftId] est commencé, ou refusé.
  PendingDraftGesture started() => PendingDraftGesture(closings: closings);

  bool closes(String draftId) => closings.any((c) => c.id == draftId);

  /// [draftId] est fermé, ou n'est pas à fermer.
  PendingDraftGesture closed(String draftId) => PendingDraftGesture(
    start: start,
    sent: sent,
    closings: [
      for (final c in closings)
        if (c.id != draftId) c,
    ],
  );

  /// Le serveur a bien ouvert [draftId] : il reste à l'abandonner.
  PendingDraftGesture confirmed(String draftId) => PendingDraftGesture(
    start: start,
    sent: sent,
    closings: [
      for (final c in closings) c.id == draftId ? (id: c.id, unsure: false) : c,
    ],
  );

  static List<DraftClosing> _read(String? text) => [
    for (final token in (text ?? '').split(','))
      if (token.isNotEmpty)
        token.startsWith('?')
            ? (id: token.substring(1), unsure: true)
            : (id: token, unsure: false),
  ];

  static String _write(Iterable<DraftClosing> closings) =>
      [for (final c in closings) '${c.unsure ? '?' : ''}${c.id}'].join(',');
}
