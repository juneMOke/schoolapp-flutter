import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';

/// Ce qui s'écrit d'une séance, d'un bloc.
typedef JournalSeanceInput = ({
  JournalFields fields,
  String? chapitreId,
  JournalLesson? lesson,
});

/// La saisie d'une séance, enregistrée au fil de l'eau : chaque pause d'écriture
/// part, et rien ne reste en attente à la fermeture ([flush]).
///
/// Une séance jamais écrite et restée vide ne crée rien.
class JournalSeanceDraft extends ChangeNotifier {
  final Future<bool> Function(JournalSeanceInput input) _save;

  JournalFields _fields;
  String? _chapitreId;
  JournalLesson? _lesson;

  /// Ce que la tablette a déjà, ou s'apprête à avoir.
  JournalSeanceInput _sent;
  Timer? _timer;
  int _writes = 0;

  JournalSeanceDraft({
    required Future<bool> Function(JournalSeanceInput input) save,
    JournalFields fields = JournalFields.empty,
    String? chapitreId,
    JournalLesson? lesson,
  }) : _save = save,
       _fields = fields,
       _chapitreId = chapitreId,
       _lesson = lesson,
       _sent = (fields: fields, chapitreId: chapitreId, lesson: lesson);

  JournalFields get fields => _fields;
  String? get chapitreId => _chapitreId;
  JournalLesson? get lesson => _lesson;

  JournalSeanceInput get _input =>
      (fields: _fields, chapitreId: _chapitreId, lesson: _lesson);

  bool get isDirty => _sent != _input;

  /// Rien à écrire, rien en route : une version venue d'ailleurs peut
  /// remplacer celle-ci.
  bool get isSettled => !isDirty && _writes == 0;

  /// Changer de chapitre oublie la leçon, sauf à en donner une.
  void update({
    JournalFields? fields,
    String? Function()? chapitreId,
    JournalLesson? Function()? lesson,
  }) {
    _fields = fields ?? _fields;
    if (chapitreId != null) {
      _chapitreId = chapitreId();
      _lesson = null;
    }
    if (lesson != null) _lesson = lesson();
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
    final sending = _input;
    _sent = sending;
    _writes++;
    final saved = await _save(sending);
    _writes--;
    if (!saved && _sent == sending) _sent = before;
  }

  @override
  void dispose() {
    unawaited(flush());
    super.dispose();
  }
}
