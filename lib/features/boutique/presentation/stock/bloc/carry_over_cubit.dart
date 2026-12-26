import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';

class CarryOverState extends Equatable {
  /// L'année d'avant ; `null` : rien à reprendre, le bouton n'existe pas.
  final AcademicYear? previous;
  final bool busy;
  final Failure? failure;

  const CarryOverState({this.previous, this.busy = false, this.failure});

  @override
  List<Object?> get props => [previous, busy, failure];
}

/// La reprise du catalogue de l'année passée, proposée dans un catalogue vide.
class CarryOverCubit extends Cubit<CarryOverState> {
  final BoutiqueStockPageRepository _repository;
  final AcademicYearContextRepository _years;

  CarryOverCubit(this._repository, this._years) : super(const CarryOverState());

  Future<void> load() async {
    final result = await _years.loadPreviousContext();
    if (isClosed) return;
    result.fold(
      (_) {},
      (year) => emit(CarryOverState(previous: year?.academicYear)),
    );
  }

  Future<CatalogCarryOver?> run(String toAcademicYearId) async {
    final previous = state.previous;
    if (previous == null || state.busy) return null;
    emit(CarryOverState(previous: previous, busy: true));
    final Either<Failure, CatalogCarryOver> result = await _repository
        .carryOver(
          fromAcademicYearId: previous.id,
          toAcademicYearId: toAcademicYearId,
        );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(CarryOverState(previous: previous, failure: failure));
        return null;
      },
      (done) {
        emit(CarryOverState(previous: previous));
        return done;
      },
    );
  }
}
