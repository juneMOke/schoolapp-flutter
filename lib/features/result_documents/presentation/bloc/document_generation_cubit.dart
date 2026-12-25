import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';

enum DocumentGenerationStatus { idle, starting, running, done, failure }

class DocumentGenerationState extends Equatable {
  final DocumentGenerationStatus status;

  /// Ce que l'utilisateur a demandé ; `null` quand l'écran ne fait que suivre
  /// une génération trouvée en cours.
  final ResultDocumentChoice? choice;
  final ResultDocument? document;
  final Failure? failure;

  /// Une autre génération occupait l'école : celle-ci n'est pas partie.
  final bool blocked;

  /// Le dernier suivi n'a pas eu de réponse ; l'écran redemande.
  final bool lost;

  /// Le serveur avait déjà ce document définitif : rien n'a été refait.
  final bool already;

  const DocumentGenerationState({
    this.status = DocumentGenerationStatus.idle,
    this.choice,
    this.document,
    this.failure,
    this.blocked = false,
    this.lost = false,
    this.already = false,
  });

  bool get busy =>
      status == DocumentGenerationStatus.starting ||
      status == DocumentGenerationStatus.running;

  @override
  List<Object?> get props => [
    status,
    choice,
    document,
    failure,
    blocked,
    lost,
    already,
  ];
}

/// La génération : elle tourne sur le serveur, l'écran la lance puis la suit.
/// Le quitter n'arrête rien ; au retour, [follow] s'y rattache.
class DocumentGenerationCubit extends Cubit<DocumentGenerationState> {
  static const alreadyFinal = 'DOCUMENT_ALREADY_FINAL';

  final ResultDocumentsRepository _repository;
  final IdGenerator _ids;
  Timer? _timer;

  /// Change à chaque tâche suivie : un suivi en retard ne la remplace pas.
  int _generation = 0;

  /// La demande dont on ignore le sort (coupure pendant l'envoi) : la refaire
  /// garde son identifiant, le serveur rend alors la même tâche.
  ({String id, String year, ResultDocumentChoice choice})? _uncertain;

  DocumentGenerationCubit(this._repository, this._ids)
    : super(const DocumentGenerationState());

  Future<void> generate(
    String academicYearId,
    ResultDocumentChoice choice,
  ) async {
    if (state.busy || !choice.isComplete) return;
    _stop();
    final generation = _generation;
    final pending = _uncertain;
    final id =
        pending != null &&
            pending.year == academicYearId &&
            pending.choice == choice
        ? pending.id
        : _ids.newId();
    emit(
      DocumentGenerationState(
        status: DocumentGenerationStatus.starting,
        choice: choice,
      ),
    );
    final result = await _repository.generate(academicYearId, choice, id: id);
    if (isClosed || generation != _generation) return;
    await result.fold(
      (failure) async {
        _uncertain = failure is NetworkFailure || failure is ServerFailure
            ? (id: id, year: academicYearId, choice: choice)
            : null;
        if (failure is ResultDocumentRunningFailure &&
            failure.runningId != null) {
          return _attach(failure.runningId!, choice: choice, blocked: true);
        }
        final existing = _existingOf(failure);
        if (existing != null) {
          return _attach(existing, choice: choice, already: true);
        }
        emit(
          DocumentGenerationState(
            status: DocumentGenerationStatus.failure,
            choice: choice,
            failure: failure,
          ),
        );
      },
      (document) async {
        _uncertain = null;
        _apply(document, ++_generation, choice: choice);
      },
    );
  }

  /// Suit une génération que le serveur dit en cours. Sans effet si l'écran
  /// en lance ou en suit déjà une.
  ///
  /// Si c'est la demande dont on ignorait le sort, elle retrouve son choix.
  Future<void> follow(String id) {
    if (state.busy) return Future.value();
    final ours = _uncertain;
    return _attach(id, choice: ours?.id == id ? ours?.choice : null);
  }

  /// Des documents déjà faits : la demande dont on ignorait le sort en est.
  /// La refaire doit alors rendre un document neuf, pas celui-là.
  void settled(Iterable<String> ids) {
    if (ids.contains(_uncertain?.id)) _uncertain = null;
  }

  void dismiss() {
    if (state.busy) return;
    _stop();
    emit(const DocumentGenerationState());
  }

  static String? _existingOf(Failure failure) {
    if (failure is! ApiValidationFailure ||
        failure.detailCode != alreadyFinal) {
      return null;
    }
    final id = failure.details?['id'];
    return id is String ? id : null;
  }

  Future<void> _attach(
    String id, {
    ResultDocumentChoice? choice,
    bool blocked = false,
    bool already = false,
  }) async {
    _stop();
    final generation = _generation;
    final result = await _repository.document(id);
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) {
        // Trouvée à l'ouverture mais illisible : l'écran reste au repos.
        if (choice == null) return;
        emit(
          DocumentGenerationState(
            status: DocumentGenerationStatus.failure,
            choice: choice,
            failure: blocked
                ? const ResultDocumentRunningFailure(null)
                : failure,
          ),
        );
      },
      (document) => _apply(
        document,
        generation,
        choice: choice,
        blocked: blocked,
        already: already,
      ),
    );
  }

  void _apply(
    ResultDocument document,
    int generation, {
    ResultDocumentChoice? choice,
    bool blocked = false,
    bool already = false,
  }) {
    if (isClosed || generation != _generation) return;
    if (document.id == _uncertain?.id) _uncertain = null;
    if (document.status == ResultDocumentStatus.running) {
      emit(
        DocumentGenerationState(
          status: DocumentGenerationStatus.running,
          choice: choice,
          document: document,
          blocked: blocked,
        ),
      );
      _schedule(document, generation, AppConstants.bulletinsCloturePoll);
      return;
    }
    _timer?.cancel();
    emit(
      DocumentGenerationState(
        status: document.status == ResultDocumentStatus.done
            ? DocumentGenerationStatus.done
            : DocumentGenerationStatus.failure,
        choice: choice,
        document: document,
        blocked: blocked,
        already: already,
      ),
    );
  }

  void _schedule(ResultDocument last, int generation, Duration after) {
    _timer?.cancel();
    _timer = Timer(after, () => unawaited(_poll(last, generation, after)));
  }

  Future<void> _poll(
    ResultDocument last,
    int generation,
    Duration previous,
  ) async {
    final result = await _repository.document(last.id);
    if (isClosed || generation != _generation) return;
    final current = state;
    result.fold(
      (failure) {
        if (failure is NotFoundFailure ||
            failure is UnauthorizedFailure ||
            failure is InvalidCredentialsFailure) {
          emit(
            DocumentGenerationState(
              status: DocumentGenerationStatus.failure,
              choice: current.choice,
              failure: failure,
              blocked: current.blocked,
            ),
          );
          return;
        }
        emit(
          DocumentGenerationState(
            status: DocumentGenerationStatus.running,
            choice: current.choice,
            document: last,
            blocked: current.blocked,
            lost: true,
          ),
        );
        final next = previous * 2;
        _schedule(
          last,
          generation,
          next > AppConstants.bulletinsCloturePollMax
              ? AppConstants.bulletinsCloturePollMax
              : next,
        );
      },
      (document) => _apply(
        document,
        generation,
        choice: current.choice,
        blocked: current.blocked,
      ),
    );
  }

  void _stop() {
    _generation++;
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
