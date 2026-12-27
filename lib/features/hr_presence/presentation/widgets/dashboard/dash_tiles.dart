import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre tuiles de la période : présence, retards, absences non
/// justifiées, jours-agent non pointés. De front, ou deux par deux.
class DashTiles extends StatelessWidget {
  /// `null` : la période se lit, chaque tuile écrit « — ».
  final HrAttendanceKpis? kpis;

  /// L'école retient-elle les absences ? `null` : ce compte ne le sait pas.
  final bool? deducted;
  final double width;
  final VoidCallback onLate;
  final VoidCallback onUnjustified;
  final VoidCallback onUnscored;

  const DashTiles({
    super.key,
    required this.kpis,
    required this.deducted,
    required this.width,
    required this.onLate,
    required this.onUnjustified,
    required this.onUnscored,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final short = HrWindow.isNarrow(context);
    final kpis = this.kpis;
    final tiles = [
      _tile(
        l10n,
        icon: Icons.how_to_reg_outlined,
        label: short ? l10n.hrPresDashTileRateShort : l10n.hrPresenceKpiRate,
        spoken: l10n.hrPresenceKpiRate,
        accent: AppColors.finDashTileCdf,
        value: kpis?.presenceRatePct,
        format: (v) => l10n.presenceRateValue(v.round()),
        detail: kpis == null
            ? null
            : l10n.hrPresDashTileRateDetail(kpis.scored, kpis.unscored),
      ),
      _tile(
        l10n,
        icon: Icons.schedule_rounded,
        label: l10n.hrPresenceKpiLate,
        accent: AppColors.orDoux,
        value: kpis?.late,
        detail: switch (kpis) {
          null => null,
          HrAttendanceKpis(punctualityPct: final pct?) =>
            l10n.hrPresenceKpiLateSubline(kpis.lateMinutes, pct),
          _ => l10n.hrPresenceMinutes(kpis.lateMinutes),
        },
        onTap: onLate,
      ),
      _tile(
        l10n,
        icon: Icons.highlight_off_rounded,
        label: short
            ? l10n.hrPresDashTileUnjustifiedShort
            : l10n.hrPresenceKpiUnjustified,
        spoken: l10n.hrPresenceKpiUnjustified,
        accent: AppColors.finDashTrendDownInk,
        value: kpis?.unjustifiedAbsences,
        detail: kpis == null
            ? null
            : switch (deducted) {
                true => l10n.hrPresDashTileUnjustifiedDeducted,
                false => l10n.hrPresDashTileUnjustifiedKept,
                null => l10n.hrPresDashTileUnjustifiedNeutral,
              },
        onTap: onUnjustified,
      ),
      _tile(
        l10n,
        icon: Icons.back_hand_outlined,
        label: short
            ? l10n.hrPresDashTileUnscoredShort
            : l10n.hrPresDashTileUnscored,
        spoken: l10n.hrPresDashTileUnscored,
        accent: AppColors.orDoux,
        value: kpis?.unscored,
        detail: kpis == null
            ? null
            : kpis.unscored == 0
            ? l10n.hrPresDashTileUnscoredNone
            : l10n.hrPresDashTileUnscoredSome,
        onTap: onUnscored,
      ),
    ];
    final arriving = DashboardMotion.of(context).figuresMove;
    final perRow = width >= AppBreakpoints.sideBySideMin ? tiles.length : 2;
    final gap = short ? AppSpacing.sm : AppSpacing.md;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + perRow; j++) ...[
                  if (j > i) SizedBox(width: gap),
                  Expanded(
                    child: DashboardArrival(
                      index: j + 1,
                      enabled: arriving,
                      child: tiles[j],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _count(num value) => formatCount(value.round());

  /// [spoken] : le libellé entier, pour qui écoute la tuile raccourcie.
  Widget _tile(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required int? value,
    required String? detail,
    String? spoken,
    String Function(num value) format = _count,
    VoidCallback? onTap,
  }) => BannerTile(
    icon: icon,
    label: label,
    accent: accent,
    values: [
      value == null
          ? BannerTileValue(0, (_) => l10n.hrPresenceNoValue)
          : BannerTileValue(value, format),
    ],
    detail: detail,
    onTap: onTap,
    headArrow: true,
    pressable: true,
    fitLabel: true,
    semanticsLabel: l10n.finDashTileA11y(
      spoken ?? label,
      value == null ? l10n.hrPresenceNoValue : format(value),
      detail ?? '',
    ),
  );
}
