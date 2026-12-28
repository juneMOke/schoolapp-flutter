import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Le serveur des brouillons, réduit à ce que le contrat dit : un seul brouillon
/// ouvert par classe, un id inconnu rejoint le brouillon ouvert (alias, A9), un
/// brouillon clos refuse les gestes, un geste rejoué est reconnu.
class DraftServer implements HttpClientAdapter {
  String? open;

  /// Chaque brouillon connu : `OPEN`, `ABANDONED`, ou l'id dont il est l'alias.
  final drafts = <String, String>{};
  final cells = <String, String?>{};

  /// Les clés reçues, lot par lot.
  final batches = <List<String>>[];

  /// Une fois : le lot est appliqué, sa réponse se perd.
  bool loseResponse = false;

  /// Une fois : ce qui se passe sur la tablette pendant l'envoi.
  Future<void> Function()? meanwhile;

  String _canonical(String id) =>
      const {'OPEN', 'ABANDONED'}.contains(drafts[id]) ? id : drafts[id]!;

  bool _isOpen(String id) =>
      drafts.containsKey(id) && drafts[_canonical(id)] == 'OPEN';

  void openElsewhere(String id) {
    drafts[id] = 'OPEN';
    open = id;
  }

  Map<String, dynamic> _apply(Map<String, dynamic> g) {
    final draft = g['draftId'] as String;
    String? reason;
    switch (g['kind']) {
      case 'START':
        if (drafts.containsKey(draft)) {
          if (!_isOpen(draft)) reason = 'TIMETABLE_DRAFT_ENDED';
        } else if (open case final other?) {
          drafts[draft] = other;
        } else {
          openElsewhere(draft);
        }
      case 'ABANDON':
        if (!drafts.containsKey(draft)) {
          reason = 'TIMETABLE_DRAFT_UNKNOWN';
        } else if (_isOpen(draft)) {
          drafts[_canonical(draft)] = 'ABANDONED';
          open = null;
        }
      case 'CELL':
        if (_isOpen(draft)) {
          cells['${_canonical(draft)}:${g['day']}'] = g['coursId'] as String?;
        } else {
          reason = 'TIMETABLE_DRAFT_ENDED';
        }
    }
    return {
      'key': _key(g),
      'outcome': reason == null ? 'APPLIED' : 'REJECTED',
      'reason': ?reason,
      'timetable': {'draftId': open, 'revision': batches.length},
    };
  }

  static String _key(Map<String, dynamic> g) => g['kind'] == 'CELL'
      ? 'CELL:${g['draftId']}:${g['day']}:${g['slotId']}'
      : '${g['kind']}:${g['draftId']}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    final gestures = ((options.data as Map)['gestures'] as List)
        .cast<Map<String, dynamic>>();
    batches.add([for (final g in gestures) _key(g)]);
    final results = [for (final g in gestures) _apply(g)];
    final during = meanwhile;
    meanwhile = null;
    await during?.call();
    if (loseResponse) {
      loseResponse = false;
      throw DioException.connectionTimeout(
        timeout: Duration.zero,
        requestOptions: options,
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'results': results}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
