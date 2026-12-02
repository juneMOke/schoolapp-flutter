import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_insight_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Encarts ajoutés par la refonte Inscriptions v1 (R30) : dossiers à
/// compléter, élèves avec arriérés. Chacun mène à la liste déjà filtrée ; un
/// encart à 0 n'apparaît pas.
abstract final class EnrollmentInsightsV1Cards {
  static List<Widget> incomplete(
    AppLocalizations l10n,
    EnrollmentAlerts? alerts, {
    VoidCallback? onOpen,
  }) {
    final count = alerts?.incompleteDossiers ?? 0;
    if (count <= 0) return const [];
    return [
      EnrollmentInsightCard(
        icon: Icons.error_outline,
        accent: AppColors.warningInk,
        accentSoft: AppColors.feeStatusPartialSoft,
        title: l10n.tdbIncompleteTitle,
        body: l10n.tdbIncompleteBody(count),
        action: _action(l10n.tdbIncompleteAction, onOpen),
      ),
    ];
  }

  static List<Widget> arrears(
    AppLocalizations l10n,
    EnrollmentAlerts? alerts, {
    String? previousYearName,
    VoidCallback? onOpen,
  }) {
    final arrears = alerts?.withArrears;
    if (arrears == null || arrears.count <= 0) return const [];
    // Un montant par devise, jamais additionnés.
    final amount = [
      for (final m in arrears.totals.entries)
        if (m.amountInCents > 0) MoneyFormat.format(m),
    ].join(' + ');
    return [
      EnrollmentInsightCard(
        icon: Icons.warning_amber_rounded,
        accent: AppColors.error,
        accentSoft: AppColors.feeStatusDueSoft,
        title: l10n.tdbArrearsTitle,
        body: l10n.tdbArrearsBody(
          arrears.count,
          previousYearName ?? '',
          amount,
        ),
        action: _action(l10n.tdbArrearsAction, onOpen),
      ),
    ];
  }

  static Widget? _action(String label, VoidCallback? onOpen) => onOpen == null
      ? null
      : EteeloButton.ghost(
          label: label,
          icon: Icons.arrow_forward_rounded,
          onPressed: onOpen,
          fullWidth: false,
        );
}
