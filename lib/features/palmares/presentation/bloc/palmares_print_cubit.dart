import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';

class PalmaresPrintState extends Equatable {
  /// Un document se prépare : un second geste est ignoré.
  final bool busy;

  /// Le titre du dernier document reçu, à ouvrir une fois (`ticket`).
  final String? title;
  final PrintableDocument? document;
  final Failure? failure;
  final int ticket;

  const PalmaresPrintState({
    this.busy = false,
    this.title,
    this.document,
    this.failure,
    this.ticket = 0,
  });

  @override
  List<Object?> get props => [busy, title, document, failure, ticket];
}

/// Les pièces sans feuille du palmarès : la grille (GN) et les meilleurs
/// élèves (PE). ⚠️ Chaque appel consomme un numéro de pièce : un geste
/// pendant qu'un document se prépare est ignoré, jamais rejoué.
class PalmaresPrintCubit extends Cubit<PalmaresPrintState> {
  PalmaresPrintCubit() : super(const PalmaresPrintState());

  Future<void> print(
    String title,
    Future<Either<Failure, PrintableDocument>> Function() load,
  ) async {
    if (state.busy) return;
    emit(PalmaresPrintState(busy: true, ticket: state.ticket));
    final result = await load();
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => PalmaresPrintState(
          title: title,
          failure: failure,
          ticket: state.ticket + 1,
        ),
        (document) => PalmaresPrintState(
          title: title,
          document: document,
          ticket: state.ticket + 1,
        ),
      ),
    );
  }
}
