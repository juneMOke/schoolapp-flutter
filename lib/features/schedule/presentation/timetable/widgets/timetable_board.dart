import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/copy_action.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_conflicts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/open_programme.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/print_action.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/published_announcement.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_timetable_consultation.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/draft_gestures.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/ended_gestures_notice.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/hero/class_timetable_hero.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/hero/class_timetable_hero_tiles.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_picker_card.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/published_notice.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/class_timetable_empty_states.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/timetable_skeleton.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_draft_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'écran d'une école qui a des classes : le bandeau, le choix de la classe,
/// les avis, puis la version publiée, le brouillon (sous `schedule.write`) ou
/// l'état vide qui convient.
class TimetableBoard extends StatefulWidget {
  final ClassTimetableState state;
  final ClassTimetableCubit cubit;
  final bool online;
  final DateTime Function() clock;

  const TimetableBoard({
    super.key,
    required this.state,
    required this.cubit,
    required this.online,
    this.clock = DateTime.now,
  });

  @override
  State<TimetableBoard> createState() => _TimetableBoardState();
}

class _TimetableBoardState extends State<TimetableBoard> {
  /// La classe qu'on vient de publier : le communiqué lui est proposé.
  String? _published;

  /// La ligne « maintenant » et « en cours » suivent l'heure, la semaine et la
  /// reprise suivent le jour, sans qu'on touche à l'écran.
  late final Timer _minute;

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
      unawaited(widget.cubit.followDay());
    });
  }

  @override
  void dispose() {
    _minute.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final result = await widget.cubit.startDraft();
    if (!mounted) return;
    result.fold(
      (_) => AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.classTimetableSaveFailed,
      ),
      (_) => setState(() => _published = null),
    );
  }

  Future<void> _publish(DraftGestures gestures) async {
    final done = await gestures.publish(online: widget.online);
    if (!mounted || !done) return;
    setState(() => _published = gestures.view.classroom.classroomId);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = widget.cubit;
    final view = state.view;
    final canWrite = PermissionGate.allows(context, const [Perm.scheduleWrite]);
    final draft = canWrite && (view?.hasDraft ?? false);
    final wallClock = SchoolTime.wallClock(widget.clock());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ClassTimetableHero(
          classroom: state.selected,
          view: view,
          draft: draft,
          clock: widget.clock,
          conflicts: view == null || !view.othersKnown
              ? null
              : (draft
                        ? DraftConflicts.of(view)
                        : DraftConflicts.published(view))
                    .length,
          today: draft || view == null
              ? null
              : TodayFacts(
                  wallClock: wallClock,
                  now: TimetableMarks.now(view, state.currentWeek, wallClock),
                  nextLessonDay: state.nextLessonDay,
                ),
        ),
        ClassPickerCard(
          options: state.options,
          cycles: state.cycles,
          selectedId: state.classroomId,
          canWrite: canWrite,
          onSelected: (id) => unawaited(cubit.selectClass(id)),
        ),
        if (state.classroomId != null)
          if (view == null)
            const TimetableSkeleton()
          else
            ..._class(view, canWrite: canWrite, draft: draft),
      ],
    );
  }

  List<Widget> _class(
    ClassTimetableView view, {
    required bool canWrite,
    required bool draft,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final cubit = widget.cubit;
    final online = widget.online;
    final empty = view.published.every((c) => c.isEmpty);
    // Sans créneau ou sans cours, il n'y a rien à poser.
    final build =
        canWrite && view.slots.isNotEmpty && view.programme.isNotEmpty;
    // Un travail en cours ne retire pas les boutons : la barre sauterait. Le
    // geste attend, sans effet.
    VoidCallback idle(Future<void> Function() gesture) => () {
      if (!cubit.state.busy) unawaited(gesture());
    };
    final start = build ? idle(_start) : null;
    final copy = build && view.othersKnown
        ? idle(() => copyTimetable(context, cubit))
        : null;
    final notice = online
        ? null
        : draft
        ? l10n.classTimetableOfflineDraft
        : start != null
        ? l10n.agdTtOfflineEdit
        : l10n.agdTtOffline;
    Widget tinted(String message, IconData icon) => EtRiseIn(
      child: EteeloNotice.tinted(
        message: message,
        icon: icon,
        ink: AppColors.timetableHintInk,
        background: AppColors.timetableHintSurface,
        border: AppColors.timetableHintBorder,
      ),
    );
    // M2, M3 : une autre classe, « Modifier » ou une publication font entrer
    // la suite en fondu, sans déplacer la barre collée.
    Widget entering(Object part, Widget child) => EtRiseIn(
      key: ValueKey((view.classroom.classroomId, part)),
      duration: AppMotion.layout,
      offset: Offset.zero,
      child: child,
    );
    return [
      if (_published == view.classroom.classroomId && !draft)
        EtRiseIn(
          child: PublishedNotice(
            name: view.classroom.name,
            onWrite:
                PermissionGate.allowsAccess(context, kAnnouncementSendAccess)
                ? () => announceTimetable(context, view.classroom)
                : null,
            onDismiss: () => setState(() => _published = null),
          ),
        ),
      if (canWrite && view.ended.isNotEmpty)
        EndedGesturesNotice(count: view.ended.length, cubit: cubit),
      if (notice != null) tinted(notice, Icons.cloud_off_outlined),
      if (draft && !view.othersKnown)
        tinted(l10n.classTimetablePartial, Icons.info_outline_rounded),
      if (view.slots.isEmpty && empty)
        entering('slots', NoSlotState(name: view.classroom.name))
      else if (view.programme.isEmpty && empty && !draft)
        entering(
          'programme',
          NoProgrammeState(
            name: view.classroom.name,
            onOpenProgramme: programmeOpener(context),
          ),
        )
      else if (draft)
        entering(
          'draft',
          TimetableDraftSection(
            view: view,
            gestures: _gestures(view),
            online: online,
            busy: state.busy,
            canUndo: state.undoDepth > 0,
            onCopy: copy,
            onPublish: () => unawaited(_publish(_gestures(view))),
          ),
        )
      else if (empty)
        entering(
          'none',
          NoTimetableState(view: view, onCreate: start, onCopy: copy),
        )
      else
        entering(
          'published',
          ClassTimetableConsultation(
            state: state,
            cubit: cubit,
            view: view,
            online: online,
            clock: widget.clock,
            onEdit: start,
            onCopy: copy,
            onPrint:
                online && !state.busy && (view.header?.isPublished ?? false)
                ? () => unawaited(printTimetable(context, cubit))
                : null,
          ),
        ),
    ];
  }

  DraftGestures _gestures(ClassTimetableView view) =>
      DraftGestures(context, view: view, cubit: widget.cubit);
}
