import 'dart:async';

import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_creation_draft_use_cases.dart';

/// Garde la création en cours sur la tablette : écrite un instant après la
/// dernière frappe, effacée à l'enregistrement ou à l'abandon.
///
/// Les écritures se suivent une à une : un enregistrement encore en vol ne
/// doit pas ressusciter un brouillon effacé juste après lui.
class StaffCreationDraftKeeper {
  final LoadStaffCreationDraftUseCase _load;
  final SaveStaffCreationDraftUseCase _save;
  final ClearStaffCreationDraftUseCase _clear;

  StaffCreationDraftKeeper({
    required LoadStaffCreationDraftUseCase load,
    required SaveStaffCreationDraftUseCase save,
    required ClearStaffCreationDraftUseCase clear,
  }) : _load = load,
       _save = save,
       _clear = clear;

  Timer? _timer;
  StaffCreationDraft? _pending;
  Future<void> _queue = Future.value();

  /// Le brouillon gardé, ou `null` — un brouillon illisible n'empêche jamais
  /// d'ouvrir une fiche neuve.
  Future<StaffCreationDraft?> load() async =>
      (await _load()).fold((_) => null, (draft) => draft);

  void schedule(StaffCreationDraft draft) {
    _pending = draft;
    _timer?.cancel();
    _timer = Timer(AppMotion.draftAutosaveDebounce, () => unawaited(flush()));
  }

  /// Écrit tout de suite ce qui attendait.
  Future<void> flush() {
    _timer?.cancel();
    final draft = _pending;
    _pending = null;
    return draft == null ? _queue : _enqueue(() => _save(draft));
  }

  Future<void> clear() {
    _timer?.cancel();
    _pending = null;
    return _enqueue(_clear.call);
  }

  Future<void> _enqueue(Future<Object?> Function() write) =>
      _queue = _queue.then((_) async {
        try {
          await write();
        } catch (_) {
          // Un brouillon perdu ne doit jamais gêner la saisie elle-même.
        }
      });
}
