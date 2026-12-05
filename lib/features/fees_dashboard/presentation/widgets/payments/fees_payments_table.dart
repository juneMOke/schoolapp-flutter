import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time_label.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payment_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau des paiements, au modèle de la liste nominative des
/// inscriptions : en-tête terre cuite (la réponse de la machine), zébrure,
/// l'élève en première colonne — avatar, nom, classe et caissier — figée au
/// défilement de côté. Sous [AppBreakpoints.dataTableCardsMax], une carte par
/// ligne, l'élève en titre.
class FeesPaymentsTable extends StatelessWidget {
  final List<FeesPayment> payments;
  final DateTime now;

  /// Ouvre la fiche de facturation ; `null` pour une ligne qui ne s'ouvre pas.
  final VoidCallback? Function(FeesPayment payment) onOpen;

  const FeesPaymentsTable({
    super.key,
    required this.payments,
    required this.now,
    required this.onOpen,
  });

  static const List<double?> _widths = [
    null,
    AppDimensions.feesColDate,
    AppDimensions.feesColReceipt,
    AppDimensions.feesColSettled,
    AppDimensions.feesColAmount,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloColumnTable(
      tone: ListingTones.table,
      cardsBelow: AppBreakpoints.dataTableCardsMax,
      minWidth: AppDimensions.feesTableMinWidth,
      frozenFirstColumn: true,
      widths: _widths,
      endAligned: const {4},
      headers: [
        l10n.feesColumnStudent,
        l10n.feesColumnDate,
        l10n.feesColumnReceipt,
        l10n.feesColumnSettled,
        l10n.feesColumnAmount,
      ],
      rowCount: payments.length,
      row: (context, index) => _row(context, payments[index]),
    );
  }

  EteeloColumnTableRow _row(BuildContext context, FeesPayment payment) {
    final l10n = AppLocalizations.of(context)!;
    final meta = AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa);
    final mono = AppTypography.bodySmall.copyWith(
      color: AppColors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final where = [
      payment.classroom ?? l10n.feesPaymentNoClassroom,
      if (payment.collectedBy case final cashier?)
        l10n.feesPaymentCollectedBy(cashier),
    ].join(' · ');
    return EteeloColumnTableRow(
      onTap: onOpen(payment),
      widths: _widths,
      cells: [
        Row(
          children: [
            PersonAvatar(
              firstName: payment.firstName ?? '',
              lastName: payment.lastName ?? payment.studentName ?? '',
              personId: payment.studentId ?? payment.paymentId,
              studentPhotoOf: payment.studentId,
              size: AppDimensions.enrollmentDashboardDayAvatarSize,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feesStudentName(payment, l10n),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(where, style: meta),
                ],
              ),
            ),
          ],
        ),
        Text(SchoolTimeLabel.compact(payment.paidAt, now), style: mono),
        Text(
          payment.receiptNumber ?? l10n.feesPaymentNoNumber,
          style: payment.receiptNumber == null ? meta : mono,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FeesSettledPills(feeCodes: payment.feeCodes),
        ),
        Text(
          FeesLabels.money(payment.amount, payment.currency),
          textAlign: TextAlign.end,
          style: mono.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
