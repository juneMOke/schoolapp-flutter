import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';

/// Le serveur refuse l'annulation, et dit pourquoi.
class SaleCancelFailure extends Failure {
  final SaleCancelRefusal refusal;

  SaleCancelFailure(this.refusal) : super(refusal.wire);

  @override
  List<Object?> get props => [refusal];
}
