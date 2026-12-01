import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/index.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/school_time_label.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_detail_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/till_fee_code_palette.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom à l'ordre de l'app — NOM POST-NOM PRÉNOM (TRANS-02) — tiré des
/// composants ; le libellé composé du serveur en repli.
String feesStudentName(FeesPayment payment, AppLocalizations l10n) {
  final composed = PersonNameFormat.full(
    lastName: payment.lastName,
    surname: payment.surname,
    firstName: payment.firstName,
  );
  if (composed.trim().isNotEmpty) return composed;
  return payment.studentName ?? l10n.feesPaymentNoStudent;
}

/// La fiche de facturation de l'élève, sur l'année courante ; `null` quand la
/// ligne ne porte pas de quoi l'ouvrir.
FacturationDetailIntent? feesRecordIntent(
  FeesPayment payment,
  String? academicYearId,
) {
  final year = academicYearId?.trim() ?? '';
  final student = payment.studentId?.trim() ?? '';
  final first = payment.firstName?.trim() ?? '';
  final last = payment.lastName?.trim() ?? '';
  if (year.isEmpty || student.isEmpty || first.isEmpty || last.isEmpty) {
    return null;
  }
  return FacturationDetailIntent(
    studentId: student,
    academicYearId: year,
    firstName: first,
    lastName: last,
    surname: payment.surname?.trim() ?? '',
    levelName: '',
    levelGroupName: '',
  );
}

DataTableRowSpec feesPaymentRow(
  FeesPayment payment,
  AppLocalizations l10n, {
  required DateTime now,
  required bool canOpen,
  required VoidCallback onOpen,
}) {
  final name = feesStudentName(payment, l10n);
  final context = [
    payment.classroom ?? l10n.feesPaymentNoClassroom,
    if (payment.collectedBy != null)
      l10n.feesPaymentCollectedBy(payment.collectedBy!),
  ].join(' · ');

  return DataTableRowSpec(
    id: '${payment.paymentId}#${payment.tenderId}',
    displayName: name,
    trailing: DataTableTrailingSpec(
      type: DataTableTrailingType.eye,
      tooltip: l10n.feesPaymentOpenRecord,
      enabled: canOpen,
      onTap: canOpen ? onOpen : null,
    ),
    cells: [
      DataTableCellSpec(
        text: SchoolTimeLabel.compact(payment.paidAt, now),
        variant: DataTableCellTextVariant.mono,
      ),
      DataTableCellSpec(
        text: payment.receiptNumber ?? l10n.feesPaymentNoNumber,
        variant: DataTableCellTextVariant.mono,
      ),
      DataTableCellSpec(
        text: name,
        variant: DataTableCellTextVariant.strong,
        secondaryText: context,
      ),
      DataTableCellSpec(
        text: payment.feeCodes.map((f) => _pillText(f, l10n)).join(' · '),
        child: FeesSettledPills(feeCodes: payment.feeCodes),
      ),
      DataTableCellSpec(
        text: FeesLabels.money(payment.amount, payment.currency),
        variant: DataTableCellTextVariant.strong,
        textAlign: TextAlign.end,
      ),
    ],
  );
}

String _pillText(FeesPaymentFeeCode fee, AppLocalizations l10n) {
  final label = fee.label ?? l10n.feesUnallocated;
  return switch (fee.statusAfter) {
    FeesFeeCodeStatus.paid => l10n.feesPillPaid(label),
    FeesFeeCodeStatus.partial => l10n.feesPillPartial(label),
    null => label,
  };
}

/// « Scolarité · acompte », « Fournitures · soldé » : une pastille par
/// rubrique réglée. Le statut est **reconstitué** à la lecture (l'attendu
/// d'aujourd'hui), l'info-bulle le dit.
class FeesSettledPills extends StatelessWidget {
  final List<FeesPaymentFeeCode> feeCodes;

  const FeesSettledPills({super.key, required this.feeCodes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: l10n.feesPillReconstructedHint,
      // Une pastille par ligne, comme la maquette : une colonne garde sa
      // largeur naturelle, là où un `Wrap` sous le `FittedBox` de la cellule
      // s'étirerait sur une seule ligne puis serait réduit illisiblement.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.spacingXS,
        children: [
          for (final fee in feeCodes)
            _Pill(
              text: _pillText(fee, l10n),
              dot: fee.code == null
                  ? AppColors.textMutedAa
                  : tillFeeCodeAccent(fee.code!),
              paid: fee.statusAfter == FeesFeeCodeStatus.paid,
              partial: fee.statusAfter == FeesFeeCodeStatus.partial,
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color dot;
  final bool paid;
  final bool partial;

  const _Pill({
    required this.text,
    required this.dot,
    required this.paid,
    required this.partial,
  });

  @override
  Widget build(BuildContext context) {
    final surface = paid
        ? AppColors.financeDetailSuccessSoft
        : partial
        ? AppColors.financeDetailWarningSoft
        : AppColors.surfaceAlt;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.feesStatusPillVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppDimensions.feesStatusPillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimensions.feesStatusPillDot,
            height: AppDimensions.feesStatusPillDot,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppDimensions.spacingXS),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
