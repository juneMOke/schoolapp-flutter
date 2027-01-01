import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/class_journal/data/local/journal_review_dao.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_change_source.dart';

/// Ce que la direction a dit du journal, lu sur la tablette ; un envoi ou une
/// descente le fait relire. Répondre et lire se gardent hors ligne.
class JournalReviewCubit extends Cubit<JournalReview> {
  final JournalReviewDao _dao;
  final CurrentUserContext _user;
  final Future<void> Function() _push;
  final int Function() _now;
  late final void Function()? _unwatch;
  int _seq = 0;

  JournalReviewCubit({
    required JournalReviewDao dao,
    required CurrentUserContext currentUser,
    required Future<void> Function() push,
    JournalChangeSource? source,
    int Function()? now,
  }) : _dao = dao,
       _user = currentUser,
       _push = push,
       _now = now ?? (() => DateTime.now().millisecondsSinceEpoch),
       super(JournalReview.empty) {
    _unwatch = source?.watch(() => unawaited(refresh()));
    unawaited(refresh());
  }

  /// Un échec de lecture garde ce qui est affiché.
  Future<void> refresh() async {
    final seq = ++_seq;
    try {
      final review = await _dao.read(_user.uid);
      if (!isClosed && seq == _seq) emit(review);
    } catch (e, s) {
      addError(e, s);
    }
  }

  Future<void> markRead(List<String> remarkIds) async {
    if (remarkIds.isEmpty) return;
    await _write(
      () => _dao.markRead(
        remarkIds,
        uid: _user.uid,
        schoolId: _user.schoolId,
        nowMs: _now(),
      ),
    );
  }

  /// Rend l'échec, ou nul une fois la réponse gardée sur l'appareil.
  Future<Failure?> reply(String remarkId, String id, String text) => _write(
    () => _dao.reply(
      remarkId,
      id: id,
      text: text,
      uid: _user.uid,
      schoolId: _user.schoolId,
      nowMs: _now(),
    ),
  );

  Future<Failure?> _write(Future<void> Function() write) async {
    try {
      await write();
    } catch (e, s) {
      addError(e, s);
      return const StorageFailure();
    }
    await refresh();
    unawaited(_push());
    return null;
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
