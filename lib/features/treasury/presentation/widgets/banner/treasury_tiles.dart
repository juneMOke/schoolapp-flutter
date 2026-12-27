import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/balance_sparkline.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les tuiles du bandeau, les mêmes au tableau de bord et en Clôture : une par
/// caisse, la journée, les rapports provisoires. Elles parlent toujours
/// d'**aujourd'hui**, même quand la page montre un autre jour.
///
/// De front dès [AppBreakpoints.sideBySideMin] reçus, deux par deux en
/// dessous.
class TreasuryTiles extends StatelessWidget {
  final TreasuryOverview overview;
  final double width;

  /// Sans réseau : les soldes sont ceux de la dernière lecture.
  final bool offline;

  /// La page montre un autre jour ou une autre période : la tuile de la
  /// journée dit alors « Aujourd'hui ».
  final bool elsewhere;
  final ValueChanged<String> onRegister;
  final VoidCallback onDay;
  final VoidCallback onReports;

  const TreasuryTiles({
    super.key,
    required this.overview,
    required this.width,
    required this.offline,
    required this.onRegister,
    required this.onDay,
    required this.onReports,
    this.elsewhere = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final short = TreasuryWindow.isNarrow(context);
    final tiles = [
      for (final register in overview.registers)
        _register(l10n, register, short: short),
      _day(l10n, short: short),
      if (overview.unclosedPastDays case final count?)
        _reports(l10n, count, short: short),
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
                for (var j = i; j < i + perRow && j < tiles.length; j++) ...[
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

  Widget _register(
    AppLocalizations l10n,
    RegisterOverview overview, {
    required bool short,
  }) {
    final register = overview.register;
    final currency = register.currency;
    final delta = TreasuryFormat.signedMoney(
      overview.deltaTodayInCents,
      currency,
    );
    final state = _stateOf(l10n, overview);
    return _tile(
      l10n,
      icon: Icons.payments_outlined,
      label: offline
          ? l10n.treasuryTileRegisterProvisional(register.name)
          : register.name,
      // Au téléphone, « Caisse USD · provisoire » réduit ne se lit plus : il se
      // coupe, et la bande « hors ligne » dit déjà le reste.
      fitLabel: !(short && offline),
      accent: switch (currency) {
        TreasuryCurrency.usd => AppColors.finDashTileUsd,
        TreasuryCurrency.cdf => AppColors.finDashTileCdf,
      },
      value: BannerTileValue(
        overview.balanceInCents,
        (v) => TreasuryFormat.money(_whole(v, overview), currency),
      ),
      detail: '$delta $state',
      span: TextSpan(
        children: [
          TextSpan(
            text: delta,
            style: TextStyle(
              color: overview.deltaTodayInCents < 0
                  ? AppColors.finDashTrendDownInk
                  : AppColors.finDashTrendUpInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' $state'),
        ],
      ),
      aside: short || overview.recentDays.length < 2
          ? null
          : BalanceSparkline(
              days: overview.recentDays,
              size: const Size(
                AppDimensions.treasuryTileSparklineWidth,
                AppDimensions.treasuryTileSparklineHeight,
              ),
            ),
      onTap: () => onRegister(register.id),
    );
  }

  /// Un montant qui se compte reste entier en route : « 4 733,58 USD » le
  /// temps d'un battement se lirait comme un vrai solde.
  static int _whole(num value, RegisterOverview overview) =>
      value == overview.balanceInCents
      ? overview.balanceInCents
      : (value / 100).round() * 100;

  String _stateOf(AppLocalizations l10n, RegisterOverview register) {
    final closure = register.todayClosure;
    if (closure != null && register.isClosedToday) {
      return l10n.treasuryTileClosedAt(TreasuryFormat.time(closure.closedAt));
    }
    return overview.closableToday == false
        ? l10n.treasuryTileSunday
        : l10n.treasuryTileToClose;
  }

  Widget _day(AppLocalizations l10n, {required bool short}) {
    final total = overview.registers.length;
    final closed = overview.dayClosed;
    return _tile(
      l10n,
      icon: closed ? Icons.lock_outline : Icons.schedule_rounded,
      label: short
          ? (elsewhere ? l10n.treasuryToday : l10n.treasuryTileDayShort)
          : elsewhere
          ? l10n.treasuryTileDayToday(overview.businessDate)
          : l10n.treasuryTileDay(overview.businessDate),
      accent: AppColors.orDoux,
      value: BannerTileValue(
        overview.closedToday,
        (v) => '${v.round()} / $total',
      ),
      detail: closed
          ? l10n.treasuryTileDayAllClosed
          : l10n.treasuryTileDayPending(total),
      onTap: onDay,
    );
  }

  Widget _reports(AppLocalizations l10n, int count, {required bool short}) =>
      _tile(
        l10n,
        icon: Icons.description_outlined,
        label: short ? l10n.treasuryTileReportsShort : l10n.treasuryTileReports,
        accent: count == 0
            ? AppColors.finDashTileCdf
            : AppColors.finDashTrendDownInk,
        value: BannerTileValue(count, (v) => '${v.round()}'),
        detail: l10n.treasuryTileReportsDetail(count),
        onTap: onReports,
      );

  Widget _tile(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required BannerTileValue value,
    required String detail,
    required VoidCallback onTap,
    InlineSpan? span,
    Widget? aside,
    bool fitLabel = true,
  }) => BannerTile(
    icon: icon,
    label: label,
    accent: accent,
    values: [value],
    detail: detail,
    detailSpan: span,
    aside: aside,
    onTap: onTap,
    headArrow: true,
    pressable: true,
    fitLabel: fitLabel,
    semanticsLabel: l10n.finDashTileA11y(
      label,
      value.format(value.value),
      detail,
    ),
  );
}
