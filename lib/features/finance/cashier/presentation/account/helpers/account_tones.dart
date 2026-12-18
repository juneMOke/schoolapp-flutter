import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Les teintes du compte de l'élève (§04 de la spec Encaissement).
abstract final class AccountTones {
  /// Bande d'un frais, dans l'ordre des frais de l'élève (maquette :
  /// inscription verte, scolarité bleue, fournitures ocre…).
  static const _fees = [
    AppColors.vertSavane,
    AppColors.bleuArdoise,
    AppColors.insOcre,
    AppColors.bleuArdoiseLight,
  ];

  static Color fee(int index) => _fees[index % _fees.length];

  /// Encre et fond pâle d'une tranche, selon son état.
  static (Color ink, Color soft) installment(InstallmentStatus state) =>
      switch (state) {
        InstallmentStatus.paid => (
          AppColors.feeStatusPaid,
          AppColors.feeStatusPaidSoft,
        ),
        InstallmentStatus.partial => (
          AppColors.feeStatusPartial,
          AppColors.feeStatusPartialSoft,
        ),
        InstallmentStatus.toSettle => (
          AppColors.error,
          AppColors.gestureDangerSoft,
        ),
        InstallmentStatus.upcoming => (
          AppColors.textSecondary,
          AppColors.surfaceAlt,
        ),
      };
}
