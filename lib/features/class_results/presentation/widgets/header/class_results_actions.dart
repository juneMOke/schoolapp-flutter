import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_documents.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Imprimer » et « Excel » : le classement de la sélection (C22, I4),
/// composé par le serveur. Rien à imprimer sans élève classé.
class ClassResultsActions extends StatelessWidget {
  final ClassResults results;

  const ClassResultsActions({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = results.entete;
    final enabled = !header.vide && header.elevesClasses > 0;
    void open(CashReportFormat format) => unawaited(
      openClassRanking(
        context,
        classroomId: header.classroomId,
        cibleKey: header.cibleKey,
        title: l10n.rclRankingDocTitle(header.classe, header.cibleLibelle),
        format: format,
      ),
    );
    final style = OutlinedButton.styleFrom(
      foregroundColor: AppColors.bleuProfond,
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      side: const BorderSide(color: AppColors.rtbOutlineButton),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.action,
    );
    return Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingS,
      children: [
        OutlinedButton.icon(
          onPressed: enabled ? () => open(CashReportFormat.pdf) : null,
          icon: const Icon(Icons.print_outlined),
          label: Text(l10n.rclPrintRanking),
          style: style,
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => open(CashReportFormat.xlsx) : null,
          icon: const Icon(Icons.download_outlined),
          label: Text(l10n.rclExportExcel),
          style: style,
        ),
      ],
    );
  }
}
