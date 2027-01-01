import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_form_popin.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_popin.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les fenêtres d'un chapitre, et ce que l'écran fait de leur réponse.
abstract final class ProgrammeDialogs {
  static Future<void> chapter(
    BuildContext context,
    SchoolProgrammesCubit cubit,
    ProgrammeDetail programme,
    ProgrammeChapter chapter, {
    required bool online,
  }) async {
    final gestures = ChapterGestures(cubit);
    final result = await showKubaPopin<GestureResult>(
      context,
      ChapterPopin(
        programme: programme,
        index: programme.chapters.indexOf(chapter),
        onEdit: online
            ? (c) => unawaited(form(context, cubit, programme, chapter: c))
            : null,
        adopt: online ? (c) => gestures.adopt(programme, c.id) : null,
      ),
    );
    if (context.mounted) finish(context, cubit, programme, result);
  }

  static Future<void> form(
    BuildContext context,
    SchoolProgrammesCubit cubit,
    ProgrammeDetail programme, {
    ProgrammeChapter? chapter,
  }) async {
    if (!context.mounted) return;
    final result = await showKubaPopin<GestureResult>(
      context,
      ChapterFormPopin(
        programme: programme,
        chapter: chapter,
        today: cubit.today,
        gestures: ChapterGestures(cubit),
      ),
    );
    if (context.mounted) finish(context, cubit, programme, result);
  }

  static void finish(
    BuildContext context,
    SchoolProgrammesCubit cubit,
    ProgrammeDetail before,
    GestureResult? result,
  ) {
    switch (result) {
      case GestureDone(:final programme):
        cubit.apply(
          programme,
          touched: {
            for (final c in programme.chapters)
              if (before.chapter(c.id) != c) c.id,
          },
        );
      case GestureOutdated():
        outdated(context, cubit);
      case GestureFailed() || null:
        break;
    }
  }

  static void outdated(BuildContext context, SchoolProgrammesCubit cubit) {
    AppSnackBar.showWarning(
      context,
      AppLocalizations.of(context)!.opgErrOutdated,
    );
    unawaited(cubit.reload());
  }
}
