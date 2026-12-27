import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_format_buttons.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les colonnes du tableau des rapports (A5) : RAPPORT (le reste, 220 au
/// moins) · PÉRIODE COUVERTE · STATUT · CONSULTER (à droite).
abstract final class ReportColumns {
  static List<double?> widths({required bool period, bool wide = false}) => [
    null,
    if (period)
      wide
          ? AppDimensions.treasuryReportPeriodWideWidth
          : AppDimensions.treasuryReportPeriodWidth,
    wide
        ? AppDimensions.treasuryReportStatusWideWidth
        : AppDimensions.treasuryReportStatusWidth,
    AppDimensions.treasuryReportConsultWidth,
  ];

  static double minWidth({required bool period}) =>
      AppDimensions.treasuryReportTitleMinWidth +
      (period ? AppDimensions.treasuryReportPeriodWidth : 0) +
      AppDimensions.treasuryReportStatusWidth +
      AppDimensions.treasuryReportConsultWidth +
      2 * AppSpacing.lg;

  static List<String> headers(AppLocalizations l10n, {required bool period}) =>
      [
        l10n.treasuryReportColReport,
        if (period) l10n.treasuryReportColPeriod,
        l10n.treasuryReportColStatus,
        l10n.treasuryReportColConsult,
      ];

  /// Le liseré : vert définitif, ocre provisoire.
  static Color accentOf(CashReport report) =>
      report.isFinal ? AppColors.treasuryCdfInk : AppColors.orDoux;

  static IconData iconOf(CashReportKind kind) => switch (kind) {
    CashReportKind.daily => Icons.schedule,
    CashReportKind.weekly => Icons.calendar_today_outlined,
    CashReportKind.monthly => Icons.date_range,
    CashReportKind.yearly => Icons.event_available,
    CashReportKind.period => Icons.filter_alt_outlined,
  };
}

/// Une ligne de rapport. Toucher la ligne ouvre le PDF ; les deux boutons
/// ouvrent PDF ou Excel.
EteeloColumnTableRow reportRow(
  BuildContext context, {
  required CashReport report,
  required DateTime today,
  required VoidCallback? onOpen,
  bool showPeriod = true,
  bool wide = false,
}) {
  final l10n = AppLocalizations.of(context)!;
  final daily = report.kind == CashReportKind.daily;
  // Une période en cours s'arrête à aujourd'hui, comme ses chiffres.
  final running = report.inProgress && !daily;
  final to = running && report.to.isAfter(today) ? today : report.to;
  final period = report.from == to
      ? l10n.treasuryReportDay(report.from)
      : l10n.treasuryRangeLabel(report.from, to);
  return EteeloColumnTableRow(
    widths: ReportColumns.widths(period: showPeriod, wide: wide),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppDimensions.treasuryReportRowPadding,
    ),
    onTap: onOpen,
    // Le liseré dit le statut avant qu'on lise la pastille.
    accent: ReportColumns.accentOf(report),
    hoverBackground: AppColors.surfaceAlt,
    focusOutline: AppColors.orDoux,
    cells: [
      _TitleCell(report: report, isToday: daily && report.from == today),
      if (showPeriod)
        Text(
          running ? '$period ${l10n.treasuryReportUntilToday}' : period,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ReportStatusCell(report: report),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ReportFormatButtons(
          reportId: report.id,
          title: report.title,
          eye: true,
          enabled: onOpen != null,
        ),
      ),
    ],
  );
}

class _TitleCell extends StatelessWidget {
  final CashReport report;
  final bool isToday;

  const _TitleCell({required this.report, required this.isToday});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final running = !report.isFinal;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight:
            AppDimensions.treasuryReportRowMinHeight -
            2 * AppDimensions.treasuryReportRowPadding,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.treasuryReportPictogram,
            height: AppDimensions.treasuryReportPictogram,
            decoration: BoxDecoration(
              color: running
                  ? AppColors.treasuryPendingSoft
                  : AppColors.treasuryOpeningSoft,
              borderRadius: BorderRadius.circular(
                AppDimensions.treasuryFormatButtonRadius,
              ),
            ),
            child: Icon(
              ReportColumns.iconOf(report.kind),
              size: AppSpacing.lg,
              color: AppColors.terreCuite,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall,
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      [
                        report.id,
                        for (final c in report.currencies) c.code,
                      ].join(' · '),
                      style: AppTextStyles.codeMuted,
                    ),
                    if (isToday)
                      TreasuryBadge(
                        label: l10n.treasuryToday,
                        ink: AppColors.surfaceRaised,
                        fill: AppColors.terreCuite,
                        dense: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportStatusCell extends StatelessWidget {
  final CashReport report;

  const ReportStatusCell({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provisional = !report.isFinal;
    final tone = provisional ? TreasuryTones.pending : TreasuryTones.inflow;
    final status = TreasuryBadge(
      icon: provisional ? Icons.schedule : Icons.check,
      label: !provisional
          ? l10n.treasuryReportFinal
          : report.kind == CashReportKind.daily
          ? l10n.treasuryReportProvisionalDay
          : report.inProgress
          ? l10n.treasuryReportProvisionalPeriod
          : l10n.treasuryReportProvisionalMissed,
      ink: tone.ink,
      fill: tone.soft,
      border: tone.border,
    );
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (provisional)
          _Hint(message: l10n.treasuryReportProvisionalHint, child: status)
        else
          status,
        if (report.archived)
          _Hint(
            message: l10n.treasuryReportArchivedHint,
            child: TreasuryBadge(
              icon: Icons.inventory_2_outlined,
              label: l10n.treasuryReportArchived,
              ink: AppColors.textSecondary,
              fill: AppColors.surfaceAlt,
              border: AppColors.border,
            ),
          ),
      ],
    );
  }
}

/// L'explication d'une pastille : au survol sur un poste, à l'appui au doigt
/// (l'appui long ne se devine pas), assez longtemps pour une phrase.
class _Hint extends StatelessWidget {
  final String message;
  final Widget child;

  const _Hint({required this.message, required this.child});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    triggerMode: TooltipTriggerMode.tap,
    showDuration: AppMotion.tooltipShowDuration,
    child: child,
  );
}
