import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';

/// Ce que la fenêtre fait : créer, modifier un frais d'une classe, ou
/// ajouter un frais existant à une classe qui ne l'a pas (case vide).
enum FeeEditorMode { create, edit, addToLevel }

/// « {classe} seulement » ou « Toutes les classes du {cycle} » (R5).
enum FeeEditScope { levelOnly, wholeCycle }

enum FeeEditorStatus { editing, saving, deleting, saved, deleted, failed }

/// Une ligne d'échéance de la fenêtre : un identifiant stable (le champ garde
/// son contrôleur quand une ligne au-dessus disparaît) et sa saisie.
class EditorRow extends Equatable {
  final int uid;
  final DraftInstallment value;

  const EditorRow(this.uid, this.value);

  @override
  List<Object?> get props => [uid, value];
}

class FeeEditorState extends Equatable {
  final FeeEditorMode mode;
  final String name;
  final String? feeCode;
  final String currency;
  final int? totalCents;
  final List<EditorRow> rows;

  /// Change quand la fenêtre réécrit elle-même des montants (répartition) :
  /// les champs reprennent alors la valeur du formulaire.
  final int amountsRevision;

  /// Niveaux choisis (création) ; un seul en modification / ajout.
  final Set<String> levelIds;

  /// Le cycle affiché par le choix des classes (création).
  final String? pickerCycleId;
  final FeeEditScope scope;

  final FeeDraftProblem? problem;

  /// Rejoue le tremblement du bandeau d'erreur à chaque essai (M5).
  final int attempt;
  final FeeEditorStatus status;
  final Failure? failure;
  final bool confirmingDelete;
  final FeeWriteOutcome? outcome;

  const FeeEditorState({
    required this.mode,
    this.name = '',
    this.feeCode,
    required this.currency,
    this.totalCents,
    this.rows = const [],
    this.amountsRevision = 0,
    this.levelIds = const {},
    this.pickerCycleId,
    this.scope = FeeEditScope.levelOnly,
    this.problem,
    this.attempt = 0,
    this.status = FeeEditorStatus.editing,
    this.failure,
    this.confirmingDelete = false,
    this.outcome,
  });

  List<DraftInstallment> get installments => [for (final r in rows) r.value];

  bool get busy =>
      status == FeeEditorStatus.saving || status == FeeEditorStatus.deleting;

  /// Quelque chose a été saisi depuis [opened].
  bool editedSince(FeeEditorState opened) =>
      name != opened.name ||
      feeCode != opened.feeCode ||
      currency != opened.currency ||
      (totalCents ?? 0) != (opened.totalCents ?? 0) ||
      scope != opened.scope ||
      !setEquals(levelIds, opened.levelIds) ||
      rows.length != opened.rows.length ||
      [
        for (final (i, r) in rows.indexed)
          r.uid != opened.rows[i].uid ||
              r.value.day != opened.rows[i].value.day ||
              (r.value.cents ?? 0) != (opened.rows[i].value.cents ?? 0),
      ].contains(true);

  InstallmentBalance get balance =>
      FeeDraftRules.balance(totalCents, installments);

  FeeEditorState copyWith({
    String? name,
    String? feeCode,
    String? currency,
    int? totalCents,
    bool clearTotal = false,
    List<EditorRow>? rows,
    int? amountsRevision,
    Set<String>? levelIds,
    String? pickerCycleId,
    FeeEditScope? scope,
    FeeDraftProblem? problem,
    bool clearProblem = false,
    int? attempt,
    FeeEditorStatus? status,
    Failure? failure,
    bool clearFailure = false,
    bool? confirmingDelete,
    FeeWriteOutcome? outcome,
  }) => FeeEditorState(
    mode: mode,
    name: name ?? this.name,
    feeCode: feeCode ?? this.feeCode,
    currency: currency ?? this.currency,
    totalCents: clearTotal ? null : (totalCents ?? this.totalCents),
    rows: rows ?? this.rows,
    amountsRevision: amountsRevision ?? this.amountsRevision,
    levelIds: levelIds ?? this.levelIds,
    pickerCycleId: pickerCycleId ?? this.pickerCycleId,
    scope: scope ?? this.scope,
    problem: clearProblem ? null : (problem ?? this.problem),
    attempt: attempt ?? this.attempt,
    status: status ?? this.status,
    failure: clearFailure ? null : (failure ?? this.failure),
    confirmingDelete: confirmingDelete ?? this.confirmingDelete,
    outcome: outcome ?? this.outcome,
  );

  @override
  List<Object?> get props => [
    mode,
    name,
    feeCode,
    currency,
    totalCents,
    rows,
    amountsRevision,
    levelIds,
    pickerCycleId,
    scope,
    problem,
    attempt,
    status,
    failure,
    confirmingDelete,
    outcome,
  ];
}
