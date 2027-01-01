import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';

/// Ce qui vient de réussir : l'écran le confirme, puis le range.
enum ShopSaleDone { delivered, cancelled }

class ShopSaleState extends Equatable {
  final ShopSaleSheet? sheet;

  /// La fiche n'a pas pu se lire.
  final Failure? failure;

  /// La ligne en cours de remise.
  final String? delivering;
  final bool cancelling;
  final ShopSaleDone? done;

  /// L'article remis, pour la confirmation.
  final String? deliveredLabel;

  /// Un geste refusé : la fiche reste, avec la raison.
  final Failure? gestureFailure;

  /// La remise n'a rien trouvé à écrire : l'appareil n'a pas cette vente.
  final bool absent;

  /// Un geste a abouti : la liste derrière est à relire.
  final bool touched;

  const ShopSaleState({
    this.sheet,
    this.failure,
    this.delivering,
    this.cancelling = false,
    this.done,
    this.deliveredLabel,
    this.gestureFailure,
    this.absent = false,
    this.touched = false,
  });

  bool get busy => delivering != null || cancelling || done != null;

  @override
  List<Object?> get props => [
    sheet,
    failure,
    delivering,
    cancelling,
    done,
    deliveredLabel,
    gestureFailure,
    absent,
    touched,
  ];
}

/// La fiche d'une vente : la lire, remettre une ligne (en file), l'annuler
/// (en ligne seulement).
class ShopSaleCubit extends Cubit<ShopSaleState> {
  final ShopDashboardRepository _repository;
  final DeliverSaleItemsUseCase _deliver;
  final String saleId;
  final String? authorName;

  ShopSaleCubit({
    required ShopDashboardRepository repository,
    required DeliverSaleItemsUseCase deliver,
    required this.saleId,
    this.authorName,
  }) : _repository = repository,
       _deliver = deliver,
       super(const ShopSaleState());

  Future<void> load() async {
    emit(ShopSaleState(sheet: state.sheet, touched: state.touched));
    final result = await _repository.sale(saleId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ShopSaleState(
          sheet: state.sheet,
          failure: failure,
          touched: state.touched,
        ),
        (sheet) => ShopSaleState(sheet: sheet, touched: state.touched),
      ),
    );
  }

  Future<void> deliver(ShopSheetLine line) async {
    final sheet = state.sheet;
    if (sheet == null || state.busy) return;
    emit(
      ShopSaleState(sheet: sheet, delivering: line.id, touched: state.touched),
    );
    final result = await _deliver(
      saleId: saleId,
      quantities: {line.id: line.deliverableQuantity},
      authorName: authorName,
      served: !sheet.fromDevice,
    );
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(
        ShopSaleState(
          sheet: sheet,
          gestureFailure: failure,
          touched: state.touched,
        ),
      ),
      (written) async {
        if ((written[line.id] ?? 0) == 0) {
          emit(
            ShopSaleState(sheet: sheet, absent: true, touched: state.touched),
          );
          return;
        }
        // La relecture superpose la remise encore en file.
        final read = await _repository.sale(saleId);
        if (isClosed) return;
        emit(
          ShopSaleState(
            sheet: read.fold((_) => sheet, (value) => value),
            done: ShopSaleDone.delivered,
            deliveredLabel: line.label,
            touched: true,
          ),
        );
      },
    );
  }

  Future<void> cancel(SaleCancelReason reason, String note) async {
    final sheet = state.sheet;
    if (sheet == null || state.busy) return;
    emit(ShopSaleState(sheet: sheet, cancelling: true, touched: state.touched));
    final text = note.trim();
    final result = await _repository.cancel(
      saleId,
      reason,
      text.isEmpty ? null : text,
    );
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ShopSaleState(
          sheet: sheet,
          gestureFailure: failure,
          touched: state.touched,
        ),
        (cancellation) => ShopSaleState(
          sheet: sheet.copyWith(cancellation: cancellation, cancellable: false),
          done: ShopSaleDone.cancelled,
          touched: true,
        ),
      ),
    );
  }

  /// La confirmation a fini de se montrer.
  void closeDone() =>
      emit(ShopSaleState(sheet: state.sheet, touched: state.touched));
}
