import 'dart:math' as math;

import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_card.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/cash_report_opener.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau des rapports (A5) : bandeau terre cuite, lignes zébrées, une
/// carte par rapport sous 760.
class ReportsTable extends StatelessWidget {
  final List<CashReport> reports;
  final DateTime today;

  /// Sans réseau, la liste se lit ; les rapports ne s'ouvrent pas.
  final bool online;

  const ReportsTable({
    super.key,
    required this.reports,
    required this.today,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final width = box.maxWidth;
      final period = width >= AppDimensions.treasuryReportPeriodFrom;
      final wide = width >= AppDimensions.treasuryReportWideFrom;
      if (width < AppBreakpoints.dataTableCardsMax) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, report) in reports.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              ReportCard(report: report, onOpen: _opener(context, report)),
            ],
          ],
        );
      }
      return EteeloColumnTable(
        raised: true,
        tone: TreasuryTones.table,
        minWidth: ReportColumns.minWidth(period: period),
        widths: ReportColumns.widths(period: period, wide: wide),
        headerPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppDimensions.treasuryReportHeadPadding,
        ),
        headers: ReportColumns.headers(l10n, period: period),
        endAligned: {if (period) 3 else 2},
        rowCount: reports.length,
        row: (context, index) {
          final report = reports[index];
          return EtRiseIn(
            key: ValueKey(report.id),
            // Une ligne toutes les 30 ms (M2), les dernières ensemble.
            delay:
                AppMotion.cascadeStep *
                math.min(index, AppMotion.cascadeMaxSteps),
            child: reportRow(
              context,
              report: report,
              showPeriod: period,
              wide: wide,
              today: today,
              onOpen: _opener(context, report),
            ),
          );
        },
      );
    },
  );

  VoidCallback? _opener(BuildContext context, CashReport report) => online
      ? () => openCashReport(
          context,
          id: report.id,
          title: report.title,
          format: CashReportFormat.pdf,
        )
      : null;
}
