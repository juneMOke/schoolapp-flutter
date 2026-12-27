import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_format_buttons.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_row.dart';

/// Un rapport sur téléphone : son titre et sa référence, ses trois boutons à
/// droite, son statut dessous, que le liseré répète.
class ReportCard extends StatelessWidget {
  final CashReport report;
  final VoidCallback? onOpen;

  const ReportCard({super.key, required this.report, required this.onOpen});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceRaised,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brMd,
      side: BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      onTap: onOpen,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: ReportColumns.accentOf(report),
              width: AppDimensions.finDashTileAccent,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report.title, style: AppTypography.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(report.id, style: AppTextStyles.codeMuted),
                      ],
                    ),
                  ),
                  ReportFormatButtons(
                    reportId: report.id,
                    title: report.title,
                    eye: true,
                    enabled: onOpen != null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ReportStatusCell(report: report),
            ],
          ),
        ),
      ),
    ),
  );
}
