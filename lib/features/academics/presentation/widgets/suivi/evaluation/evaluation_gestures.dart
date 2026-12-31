import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_edit_popin.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/give_to_class_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes sur l'évaluation ouverte. Chacun s'écrit sur la tablette, puis
/// l'écran se relit.
class EvaluationGestures {
  final CourseEvaluation item;
  final DateTime today;
  final List<CourseTracking> all;
  final EvaluationTools tools;

  const EvaluationGestures({
    required this.item,
    required this.today,
    required this.all,
    required this.tools,
  });

  /// Les classes à qui donner le même sujet.
  List<CourseTracking> get targets =>
      all.where(item.course.isParallelTo).toList();

  Future<void> edit(BuildContext context, EvaluationSujet sujet) async {
    final cubit = context.read<EvaluationsCubit>();
    final saved = await showKubaPopin<bool>(
      context,
      EvaluationEditPopin(
        item: item,
        sujet: sujet,
        today: today,
        update: tools.update,
        days: (c) => tools.days(c, today),
        newId: tools.newId,
      ),
    );
    if (saved != true) return;
    await cubit.refresh();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    AppSnackBar.showSuccess(
      context,
      item.eval.isDraft ? l10n.crsEdUpdated : l10n.crsEdUpdatedSeen,
    );
  }

  Future<void> give(BuildContext context, EvaluationSujet sujet) async {
    final cubit = context.read<EvaluationsCubit>();
    final given = await showKubaPopin<GivenEvaluation>(
      context,
      GiveToClassPopin(
        item: item,
        targets: targets,
        sujet: sujet,
        today: today,
        create: tools.create,
        days: (c) => tools.days(c, today),
        newId: tools.newId,
      ),
    );
    if (given == null) return;
    await cubit.refresh();
    if (!context.mounted) return;
    AppSnackBar.showSuccess(
      context,
      AppLocalizations.of(
        context,
      )!.crsEdGiven(ClassroomIdentity.fromName(given.course.className).tag),
    );
  }

  Future<void> announce(BuildContext context) async {
    final cubit = context.read<EvaluationsCubit>();
    final failure = await tools.update.announce(item.eval.id);
    if (failure == null) await cubit.refresh();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    failure == null
        ? AppSnackBar.showSuccess(context, l10n.crsEdAnnounced)
        : AppSnackBar.showError(context, l10n.crsEdGestureError);
  }

  Future<void> dismiss(BuildContext context, EvaluationGesture gesture) async {
    final cubit = context.read<EvaluationsCubit>();
    await tools.update.dismissRefusal(item.eval.id, gesture);
    await cubit.refresh();
  }
}
