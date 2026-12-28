import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';

/// Les gestes partent en fond : à la fin d'un envoi, la classe montrée est
/// relue — « Publier » se libère, et un refus se voit sans attendre le geste
/// suivant.
mixin FlushFollower on Cubit<ClassTimetableState> {
  void Function()? _unfollow;
  bool _missed = false;

  Future<void> reloadView();

  /// Relire les classes et leur point d'état, puis la classe montrée.
  Future<void> refresh();

  void followFlushes(SyncEngine? engine) =>
      _unfollow = engine?.addFlushCompleteListener(_onFlushed);

  void _onFlushed() {
    if (isClosed) return;
    // Un geste en cours lit peut-être déjà l'ancien état : on relit après lui.
    if (state.busy) {
      _missed = true;
      return;
    }
    if (state.selected == null) return;
    // Rien n'attendait : l'envoi concernait autre chose.
    if (state.view case final view? when !view.hasPending) return;
    unawaited(refresh());
  }

  /// Fin d'un geste.
  void settle({int? undoDepth}) {
    if (isClosed) return;
    emit(state.copyWith(busy: false, undoDepth: undoDepth));
    if (!_missed) return;
    _missed = false;
    unawaited(refresh());
  }

  @override
  Future<void> close() {
    _unfollow?.call();
    return super.close();
  }
}
