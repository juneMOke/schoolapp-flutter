import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_time_format.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/conflict_messages.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_drop.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/teacher_short_name.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/publish_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/slot_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes du brouillon vus de l'écran : toucher un créneau, déposer,
/// annuler, abandonner, publier — et leur compte rendu, à l'écran et au
/// lecteur d'écran. [context] est celui de la page : il survit au passage du
/// brouillon à la version publiée.
class DraftGestures {
  final BuildContext context;
  final ClassTimetableView view;
  final ClassTimetableCubit cubit;

  const DraftGestures(this.context, {required this.view, required this.cubit});

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  Future<void> openSlot(Weekday day, TimeSlot slot) async {
    final current = view.draft
        .where((c) => c.day == day && c.slotId == slot.id && !c.isEmpty)
        .firstOrNull;
    final choice = await showKubaPopin<SlotChoice>(
      context,
      SlotPopin(
        view: view,
        day: day,
        slot: slot,
        currentCoursId: current?.coursId,
      ),
    );
    if (!context.mounted || choice == null) return;
    // Reposer le même cours n'est pas un geste — sauf sur une case refusée :
    // c'est ainsi qu'on la renvoie.
    if (choice.course != null &&
        choice.course?.coursId == current?.coursId &&
        current?.syncState != RecordSyncState.failed) {
      return;
    }
    await _save([CellChange(day, slot, choice.course)]);
  }

  /// Un dépôt : refusé avant tout enregistrement s'il crée un conflit.
  Future<void> apply(DraftDropOutcome outcome) async {
    switch (outcome) {
      case DropIgnored():
        return;
      case DropRefused(:final course, :final booking):
        final reason = _l10n.agdTtBusyInAt(
          _l10n.teacherBusy(
            teacherShortName(course.teacherLabel ?? ''),
            booking,
          ),
        );
        AppSnackBar.showError(context, reason);
        _say(reason);
      case DropAccepted(:final changes):
        await _save(changes);
    }
  }

  /// Enregistrer ; un échec défait le geste à l'écran (la vue est relue) et
  /// propose de le rejouer, sur cette classe seulement.
  Future<void> _save(List<CellChange> changes) async {
    // « Réessayer » reste à l'écran quand on change de classe.
    final here = cubit.state.classroomId == view.classroom.classroomId;
    final result = here
        ? await cubit.setCells(changes)
        : const Left<Failure, Unit>(StorageFailure());
    if (!context.mounted) return;
    result.fold((f) {
      final refused = f is TimetableRefusalFailure;
      AppSnackBar.showError(
        context,
        refused
            ? _l10n.classTimetableRefusal(f.code)
            : _l10n.classTimetableSaveFailed,
        onRetry: refused || !here ? null : () => unawaited(_save(changes)),
        retryLabel: _l10n.scheduleErrorRetry,
      );
    }, (_) => _say(_told(changes)));
  }

  String _told(List<CellChange> changes) {
    final placed = [
      for (final c in changes)
        if (c.course != null) c,
    ];
    if (placed.length > 1) return _l10n.agdTtSaySwapped;
    final change = placed.firstOrNull ?? changes.first;
    final slot =
        '${ScheduleWeekdayLabels.long(_l10n, change.day)} '
        '${ScheduleTimeFormat.hourMinute(change.slot.startTime)}';
    return change.course == null
        ? _l10n.agdTtSayFreed(slot)
        : _l10n.agdTtSayPlaced(change.course!.branchLabel, slot);
  }

  void _say(String message) => SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );

  /// « Annuler » : défaire le dernier geste.
  Future<void> undo() async {
    final result = await cubit.undo();
    if (!context.mounted) return;
    _report(result, info: _l10n.agdTtUndone);
  }

  Future<void> abandon() async {
    final l10n = _l10n;
    final name = view.classroom.name;
    final confirmed = await showAppConfirmationDialog(
      context: context,
      title: l10n.classTimetableAbandonTitle,
      message: view.header?.isPublished ?? false
          ? l10n.classTimetableAbandonBody(name)
          : l10n.classTimetableAbandonBodyNew(name),
      confirmLabel: l10n.classTimetableAbandon,
      cancelLabel: l10n.classTimetableCancel,
      isDestructive: true,
    );
    if (!context.mounted || !confirmed) return;
    final result = await cubit.abandonDraft();
    _report(result, success: l10n.classTimetableSnackAbandoned);
  }

  /// Publier ; `true` si c'est fait. La confirmation se lit dans la popin.
  Future<bool> publish({required bool online}) async {
    final result = await showKubaPopin<Either<Failure, Unit>>(
      context,
      // La vue vivante : la fin d'un envoi libère « Publier » sous les yeux.
      BlocBuilder<ClassTimetableCubit, ClassTimetableState>(
        bloc: cubit,
        buildWhen: (a, b) => a.view != b.view,
        builder: (context, state) => PublishPopin(
          view: switch (state.view) {
            final live?
                when live.classroom.classroomId == view.classroom.classroomId =>
              live,
            _ => view,
          },
          online: online,
          publish: cubit.publish,
        ),
      ),
    );
    if (result == null) return false;
    _report(result);
    return result.isRight();
  }

  void _report(Either<Failure, Unit> result, {String? success, String? info}) {
    if (!context.mounted) return;
    result.fold(
      (f) => AppSnackBar.showError(
        context,
        f is TimetableRefusalFailure
            ? _l10n.classTimetableRefusal(f.code)
            : _l10n.classTimetableSaveFailed,
      ),
      (_) {
        if (success != null) AppSnackBar.showSuccess(context, success);
        if (info != null) AppSnackBar.showInfo(context, info);
      },
    );
  }
}
