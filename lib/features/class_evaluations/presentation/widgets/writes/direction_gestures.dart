import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/writes/direction_evaluation_popin.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/writes/direction_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la direction peut écrire ici : en ligne, et avec le droit.
class DirectionGestures {
  final ClassEvaluationsCubit cubit;

  const DirectionGestures(this.cubit);

  /// Nul : l'écran reste en lecture.
  static DirectionGestures? of(
    BuildContext context,
    ClassEvaluationsCubit cubit, {
    required bool online,
  }) =>
      online && PermissionGate.allowsAccess(context, kEvaluationDirectionAccess)
      ? DirectionGestures(cubit)
      : null;

  Future<void> create(BuildContext context, String courseId) =>
      _open(context, courseId, (preparation) {
        return EvaluationPlan(
          course: preparation.courses.first,
          all: preparation.courses.skip(1),
          today: preparation.today,
          newId: cubit.newId,
          byDirection: true,
        );
      });

  Future<void> edit(BuildContext context, EvaluationSheet sheet) =>
      _open(context, sheet.courseId, (preparation) {
        final line = sheet.line;
        return EvaluationPlan.from(
          course: preparation.courses.first,
          today: preparation.today,
          newId: cubit.newId,
          byDirection: true,
          eval: TrackedEvaluation(
            id: line.id,
            coursId: sheet.courseId,
            type: line.type,
            titre: line.title,
            date: DateTime.utc(line.date.year, line.date.month, line.date.day),
            maxPoints: line.maxPoints ?? 0,
            poids: line.weight,
            sousPeriodeId: sheet.periodId,
            periodeScolaireId: sheet.semesterId,
            chapitreIds: sheet.chapterIds,
            dureeMinutes: sheet.minutes,
            brouillon: line.draft,
          ),
          sujet: EvaluationSujet(
            cadre: EvaluationCadre(
              dureeMinutes: sheet.minutes,
              programme: sheet.programme,
              consignes: sheet.instructions,
              remise: sheet.delivery,
            ),
            questions: sheet.questions,
          ),
        );
      }, sheet: sheet);

  Future<void> _open(
    BuildContext context,
    String courseId,
    EvaluationPlan Function(EvaluationPreparation preparation) plan, {
    EvaluationSheet? sheet,
  }) async {
    final answer = await cubit.prepare(courseId);
    if (!context.mounted) return;
    answer.fold((failure) {
      final l10n = AppLocalizations.of(context)!;
      AppSnackBar.showError(
        context,
        DirectionRefusal.isSure(failure)
            ? DirectionLabels.failure(l10n, failure)
            : l10n.crsDirNotReady,
      );
      // Le bouton n'attend que la préparation, pas la fenêtre.
    }, (ready) => unawaited(_show(context, ready, plan(ready), sheet)));
  }

  Future<void> _show(
    BuildContext context,
    EvaluationPreparation preparation,
    EvaluationPlan plan,
    EvaluationSheet? sheet,
  ) async {
    var unsure = false;
    var sent = const <NewEvaluation>[];
    final done = await showKubaPopin<bool>(
      context,
      DirectionEvaluationPopin(
        plan: plan,
        preparation: preparation,
        newId: cubit.newId,
        onUnsure: () => unsure = true,
        create: (evaluations) async {
          sent = evaluations;
          return _failure(await cubit.create(evaluations));
        },
        save: (change) async => _failure(await cubit.save(sheet!, change)),
      ),
    );
    if (done != true) {
      // On ne sait pas ce qui est écrit : l'écran se relit.
      if (unsure) await cubit.load();
      return;
    }
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    AppSnackBar.showSuccess(
      context,
      sheet != null ? l10n.crsEdUpdated : _createdText(l10n, preparation, sent),
    );
  }

  static String _createdText(
    AppLocalizations l10n,
    EvaluationPreparation preparation,
    List<NewEvaluation> sent,
  ) {
    final names = DirectionLabels.classes(l10n, [
      for (final e in sent)
        for (final c in preparation.courses)
          if (c.coursId == e.courseId) ClassroomIdentity.inText(c.className),
    ]);
    return sent.first.request.brouillon
        ? l10n.crsNwDrafted(sent.length, names)
        : l10n.crsNwAnnounced(sent.length, names);
  }

  Future<void> announce(BuildContext context, EvaluationSheet sheet) async {
    final l10n = AppLocalizations.of(context)!;
    final announced = sheet.line.draft;
    if (announced && sheet.questions.isEmpty) {
      AppSnackBar.showError(context, l10n.crsDirNeedsSubject);
      return;
    }
    final failure = _failure(await cubit.announce(sheet, announced: announced));
    if (!context.mounted) return;
    failure == null
        ? AppSnackBar.showSuccess(
            context,
            announced ? l10n.crsEdAnnounced : l10n.crsDirBackToDraftDone,
          )
        : AppSnackBar.showError(
            context,
            DirectionLabels.failure(l10n, failure),
          );
  }

  static Failure? _failure<T>(Either<Failure, T> result) =>
      result.fold((failure) => failure, (_) => null);
}

/// Un geste en ligne : occupé tant que le serveur n'a pas répondu.
class DirectionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final KubaButtonTone tone;
  final Future<void> Function(BuildContext context) onPressed;

  const DirectionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = KubaButtonTone.primary,
  });

  @override
  State<DirectionButton> createState() => _DirectionButtonState();
}

class _DirectionButtonState extends State<DirectionButton> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    await widget.onPressed(context);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => SessionWriteGate(
    child: KubaButton(
      label: widget.label,
      icon: widget.icon,
      tone: widget.tone,
      busy: _busy,
      onPressed: () => unawaited(_run()),
    ),
  );
}
