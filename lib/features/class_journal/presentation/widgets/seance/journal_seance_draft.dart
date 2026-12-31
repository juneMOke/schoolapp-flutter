import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';

/// La saisie d'une séance, enregistrée au fil de l'eau : chaque pause d'écriture
/// part, et rien ne reste en attente à la fermeture ([flush]).
///
/// Une séance jamais écrite et restée vide ne crée rien.
class JournalSeanceDraft extends ChangeNotifier {
  final Future<bool> Function(JournalFields fields, String? chapitreId) _save;

  JournalFields _fields;
  String? _chapitreId;

  /// Ce que la tablette a déjà, ou s'apprête à avoir.
  (JournalFields, String?) _sent;
  Timer? _timer;
  int _writes = 0;

  JournalSeanceDraft({
    required Future<bool> Function(JournalFields fields, String? chapitreId)
    save,
    JournalFields fields = JournalFields.empty,
    String? chapitreId,
  }) : _save = save,
       _fields = fields,
       _chapitreId = chapitreId,
       _sent = (fields, chapitreId);

  JournalFields get fields => _fields;
  String? get chapitreId => _chapitreId;

  bool get isDirty => _sent != (_fields, _chapitreId);

  /// Rien à écrire, rien en route : une version venue d'ailleurs peut
  /// remplacer celle-ci.
  bool get isSettled => !isDirty && _writes == 0;

  void update({JournalFields? fields, String? Function()? chapitreId}) {
    _fields = fields ?? _fields;
    if (chapitreId != null) _chapitreId = chapitreId();
    _timer?.cancel();
    if (isDirty) {
      _timer = Timer(AppMotion.autosaveDebounce, () => unawaited(flush()));
    }
    notifyListeners();
  }

  /// Écrit tout de suite ce qui attend. Un échec reste à écrire.
  Future<void> flush() async {
    _timer?.cancel();
    if (!isDirty) return;
    final before = _sent;
    final sending = (_fields, _chapitreId);
    _sent = sending;
    _writes++;
    final saved = await _save(sending.$1, sending.$2);
    _writes--;
    if (!saved && _sent == sending) _sent = before;
  }

  @override
  void dispose() {
    unawaited(flush());
    super.dispose();
  }
}
