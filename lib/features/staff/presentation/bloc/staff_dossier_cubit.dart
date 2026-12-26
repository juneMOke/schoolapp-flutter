import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_document_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';

/// Les pièces du dossier d'un agent : les relire, en verser, en ouvrir.
class StaffDossierCubit extends Cubit<StaffDossierState> {
  final LoadStaffDossierUseCase _load;
  final AddStaffDocumentUseCase _add;
  final OpenStaffDocumentUseCase _open;
  final RetryStaffDocumentUseCase _retry;
  void Function()? _unwatch;

  /// L'agent dont on lit le dossier, et celui à qui les pièces prises pendant
  /// sa création reviennent — connu une fois sa fiche écrite.
  String? _shown;
  String? _owner;
  bool _releasing = false;

  /// [source] prévient que le fichier a changé (un envoi terminé, une
  /// descente) : le dossier affiché se relit, les pièces en attente restent.
  StaffDossierCubit({
    required LoadStaffDossierUseCase load,
    required AddStaffDocumentUseCase add,
    required OpenStaffDocumentUseCase open,
    required RetryStaffDocumentUseCase retry,
    required StaffSnapshotSource source,
  }) : _load = load,
       _add = add,
       _open = open,
       _retry = retry,
       super(const StaffDossierState()) {
    _unwatch = source.watch(() {
      final shown = _shown;
      if (shown != null) unawaited(this.load(shown));
    });
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }

  /// Relit le dossier. Une lecture ratée le laisse tel quel — rien n'est
  /// perdu, il se relira au prochain geste — mais met fin au chargement.
  Future<void> load(String staffMemberId) async {
    _shown = staffMemberId;
    final result = await _load(staffMemberId);
    if (isClosed || _shown != staffMemberId) return;
    result.fold(
      (_) => emit(state.copyWith(loaded: true)),
      (dossier) => emit(state.copyWith(dossier: dossier, loaded: true)),
    );
  }

  /// Verse [document] sous [rawCode] ; rend `true` s'il est écrit.
  Future<bool> add(
    String staffMemberId,
    String rawCode,
    CapturedDocument document,
  ) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true));
    final result = await _add(staffMemberId, rawCode, document);
    if (isClosed) return false;
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          busy: false,
          outcome: StaffDocumentOutcome.saveFailed,
          outcomeCode: rawCode,
          failure: failure,
        ),
      );
      return false;
    }
    await load(staffMemberId);
    if (isClosed) return false;
    emit(
      state.copyWith(
        busy: false,
        outcome: StaffDocumentOutcome.saved,
        outcomeCode: rawCode,
        // Reprise au lieu d'être réessayée : l'ancienne n'attend plus.
        held: {...state.held}..remove(rawCode),
        unfiled: {...state.unfiled}..remove(rawCode),
      ),
    );
    return true;
  }

  /// Création : la fiche n'existe pas encore, la pièce attend en mémoire. Si
  /// elle vient d'être écrite (la photo a duré), la pièce est versée.
  Future<void> hold(String rawCode, CapturedDocument document) async {
    final owner = _owner;
    if (owner != null && !_releasing) {
      await add(owner, rawCode, document);
      return;
    }
    emit(
      state.copyWith(
        held: {...state.held, rawCode: document},
        outcome: StaffDocumentOutcome.saved,
        outcomeCode: rawCode,
      ),
    );
  }

  /// La création change d'agent : ses pièces ne sont pas les siennes.
  void dropHeld() {
    if (state.held.isEmpty) return;
    emit(state.copyWith(held: const {}, unfiled: const {}));
  }

  /// La fiche vient d'être écrite : les pièces retenues sont versées, une à
  /// une, y compris celle prise pendant ce temps. Celle qui échoue est gardée
  /// ([StaffDossierState.unfiled]), à réessayer.
  Future<void> releaseHeld(String staffMemberId) async {
    _owner = staffMemberId;
    _releasing = true;
    final tried = <String, CapturedDocument>{};
    final left = {...state.held};
    try {
      while (true) {
        if (!isClosed) left.addAll(state.held);
        final next = left.entries
            .where((entry) => tried[entry.key] != entry.value)
            .firstOrNull;
        if (next == null) break;
        tried[next.key] = next.value;
        final filed = await _releaseOne(staffMemberId, next.key, next.value);
        if (filed) left.remove(next.key);
      }
    } finally {
      _releasing = false;
    }
    if (!isClosed) await load(staffMemberId);
  }

  /// « Réessayer » une pièce que la fiche n'a pas pu recevoir.
  Future<void> retryHeld(String rawCode) async {
    final owner = _owner;
    final document = state.held[rawCode];
    if (owner == null || document == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final filed = await _releaseOne(owner, rawCode, document);
    if (isClosed) return;
    if (filed) await load(owner);
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: false,
        outcome: filed
            ? StaffDocumentOutcome.saved
            : StaffDocumentOutcome.saveFailed,
        outcomeCode: rawCode,
      ),
    );
  }

  Future<bool> _releaseOne(
    String owner,
    String rawCode,
    CapturedDocument document,
  ) async {
    final result = await _add(owner, rawCode, document);
    final filed = result.isRight();
    if (isClosed) return filed;
    emit(
      state.copyWith(
        held: filed ? ({...state.held}..remove(rawCode)) : state.held,
        unfiled: filed
            ? ({...state.unfiled}..remove(rawCode))
            : {...state.unfiled, rawCode},
      ),
    );
    return filed;
  }

  /// « Réessayer » une pièce refusée.
  Future<void> retry(StaffDocument document) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await _retry(document.id);
    if (isClosed) return;
    await load(document.staffMemberId);
    if (isClosed) return;
    final failure = result.fold((f) => f, (_) => null);
    emit(
      state.copyWith(
        busy: false,
        outcome: failure == null
            ? StaffDocumentOutcome.retried
            : StaffDocumentOutcome.saveFailed,
        outcomeCode: document.rawCode,
        failure: failure,
      ),
    );
  }

  /// Les octets de [document], ou `null` — l'échec s'annonce par l'état.
  Future<StaffDocumentContent?> open(StaffDocument document) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    final result = await _open(document);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            busy: false,
            outcome: StaffDocumentOutcome.openFailed,
            failure: failure,
          ),
        );
        return null;
      },
      (content) {
        emit(state.copyWith(busy: false));
        return content;
      },
    );
  }
}
