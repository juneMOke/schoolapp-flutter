import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_wizard.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/writes/direction_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Crée ou modifie une évaluation avec l'assistant de l'enseignant, en ligne.
/// Se ferme sur `true` une fois écrite.
class DirectionEvaluationPopin extends StatefulWidget {
  /// Le plan appartient à la fenêtre : elle le libère.
  final EvaluationPlan plan;
  final EvaluationPreparation preparation;
  final Future<Failure?> Function(List<NewEvaluation> evaluations) create;
  final Future<Failure?> Function(EvaluationChange change) save;
  final String Function() newId;

  /// Un envoi est resté sans réponse : l'écran se relira à la fermeture.
  final VoidCallback onUnsure;

  const DirectionEvaluationPopin({
    super.key,
    required this.plan,
    required this.preparation,
    required this.create,
    required this.save,
    required this.newId,
    required this.onUnsure,
  });

  @override
  State<DirectionEvaluationPopin> createState() =>
      _DirectionEvaluationPopinState();
}

class _DirectionEvaluationPopinState extends State<DirectionEvaluationPopin> {
  /// Une évaluation garde son id d'un essai à l'autre : une réponse perdue ne
  /// la crée pas deux fois.
  final Map<String, String> _ids = {};

  /// L'envoi sans réponse, à renvoyer tel quel : le serveur a peut-être déjà
  /// tout écrit, et un contenu différent serait alors ignoré.
  List<NewEvaluation>? _unsure;
  bool _busy = false;

  EvaluationPlan get _plan => widget.plan;

  @override
  void dispose() {
    _plan.dispose();
    super.dispose();
  }

  List<NewEvaluation> _evaluations(AppLocalizations l10n, bool draft) {
    final questions = _plan.sujet.questionValues;
    String? source;
    return [
      for (final (index, item) in _plan.plan(l10n, draft: draft).indexed)
        () {
          final id = _ids.putIfAbsent(item.coursId, widget.newId);
          final evaluation = (
            id: id,
            courseId: item.coursId,
            request: item.request(source),
            // Une copie par classe : modifier l'une ne touche pas l'autre.
            questions: index == 0
                ? questions
                : [for (final q in questions) q.copyWith(id: widget.newId())],
          );
          source ??= id;
          return evaluation;
        }(),
    ];
  }

  Future<void> _create({required bool draft}) async {
    final l10n = AppLocalizations.of(context)!;
    if (!draft && _plan.sujet.questionValues.isEmpty) {
      AppSnackBar.showError(context, l10n.crsDirNeedsSubject);
      return;
    }
    await _send(_evaluations(l10n, draft));
  }

  Future<void> _send(List<NewEvaluation> evaluations) =>
      _run(() => widget.create(evaluations), (failure) {
        if (DirectionRefusal.isSure(failure)) {
          // Rien n'est écrit : on corrige, puis on renvoie.
          _unsure = null;
          return;
        }
        _unsure = evaluations;
        widget.onUnsure();
      });

  Future<void> _save() {
    final l10n = AppLocalizations.of(context)!;
    return _run(
      () => widget.save((
        fiche: _plan.ficheOf(l10n),
        cadre: _plan.cadre,
        maxPoints: _plan.maxPoints,
        questions: _plan.sujet.questionValues,
      )),
      (failure) {
        if (!DirectionRefusal.isSure(failure)) widget.onUnsure();
      },
    );
  }

  Future<void> _run(
    Future<Failure?> Function() write,
    void Function(Failure failure) onFailure,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    final failure = await write();
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      onFailure(failure);
    });
    AppSnackBar.showError(
      context,
      DirectionLabels.failure(
        AppLocalizations.of(context)!,
        failure,
        courses: _plan.chosen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unsure = _unsure;
    return EvaluationWizard(
      plan: _plan,
      title: _plan.isEditing ? l10n.crsEdEditTitle : l10n.crsEvNew,
      days: (course) async =>
          widget.preparation.days[course.coursId] ?? const [],
      busy: _busy,
      frozen: unsure != null,
      actions: [
        if (unsure != null)
          _button(l10n.crsDirRetry, Icons.refresh_rounded, () => _send(unsure))
        else if (_plan.isEditing)
          _button(l10n.crsEdSave, Icons.check_rounded, _save)
        else ...[
          KubaButton(
            label: l10n.crsNwKeepDraft,
            tone: KubaButtonTone.outline,
            onPressed: _busy ? null : () => unawaited(_create(draft: true)),
          ),
          _button(
            l10n.crsNwAnnounce,
            Icons.campaign_outlined,
            () => _create(draft: false),
          ),
        ],
      ],
    );
  }

  Widget _button(
    String label,
    IconData icon,
    Future<void> Function() onPressed,
  ) => KubaButton(
    label: label,
    icon: icon,
    busy: _busy,
    onPressed: () => unawaited(onPressed()),
  );
}
