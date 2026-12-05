import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_detail_intent.dart';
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

String _pillText(FeesPaymentFeeCode fee, AppLocalizations l10n) {
  final label = fee.label ?? l10n.feesUnallocated;
  return switch (fee.statusAfter) {
    FeesFeeCodeStatus.paid => l10n.feesPillPaid(label),
    FeesFeeCodeStatus.partial => l10n.feesPillPartial(label),
    null => label,
  };
}

/// « Scolarité · acompte », « Fournitures · soldé » : une pastille par
/// rubrique réglée, au dessin des listes nominatives ([EteeloTonePill]). Le
/// statut est **reconstitué** à la lecture (l'attendu d'aujourd'hui),
/// l'info-bulle le dit.
class FeesSettledPills extends StatelessWidget {
  final List<FeesPaymentFeeCode> feeCodes;

  const FeesSettledPills({super.key, required this.feeCodes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: l10n.feesPillReconstructedHint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.spacingXS,
        children: [for (final fee in feeCodes) _pill(fee, l10n)],
      ),
    );
  }

  static Widget _pill(FeesPaymentFeeCode fee, AppLocalizations l10n) {
    final text = _pillText(fee, l10n);
    return switch (fee.statusAfter) {
      FeesFeeCodeStatus.paid => EteeloTonePill(
        icon: Icons.check_rounded,
        label: text,
        ink: AppColors.success,
        soft: AppColors.financeDetailSuccessSoft,
        maxLines: 2,
      ),
      FeesFeeCodeStatus.partial => EteeloTonePill(
        icon: Icons.timelapse_rounded,
        label: text,
        ink: AppColors.warningInk,
        soft: AppColors.feeStatusPartialSoft,
        maxLines: 2,
      ),
      null => EteeloTonePill(
        icon: Icons.receipt_outlined,
        label: text,
        ink: AppColors.textSecondary,
        soft: AppColors.surfaceAlt,
        maxLines: 2,
      ),
    };
  }
}
