import 'package:school_app_flutter/features/treasury/domain/entities/treasury_period.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_figure.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/selectable_balance_line.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/treasury_balance_line.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La courbe du solde d'une caisse sur la période (A4) : l'en-tête chiffré
/// en montants exacts (ouverture, entrées, sorties, solde et sa variation,
/// écarts s'il y en a), puis le solde tranche par tranche, l'ouverture en
/// ligne de repère. Les tranches à venir n'ont pas de point.
class RegisterBalanceChart extends StatelessWidget {
  final RegisterSeries series;
  final EvolutionGranularity granularity;

  /// « Cette semaine » nomme ses jours (lun., mar.) ; une période libre les
  /// date (12 oct.).
  final EvolutionPeriod period;

  /// Toucher un point ouvre le rapport de sa tranche (R7).
  final ValueChanged<EvolutionPoint>? onOpenPoint;

  const RegisterBalanceChart({
    super.key,
    required this.series,
    required this.granularity,
    required this.period,
    this.onOpenPoint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final register = series.register;
    final currency = register.currency;
    final s = series.synthesis;
    final accent = CurrencyTones.accent(currency.code);
    final known = [
      for (final (index, p) in series.points.indexed)
        if (p.balanceInCents != null) (index, p),
    ];
    // En paysage, un téléphone est large mais bas.
    final low =
        MediaQuery.sizeOf(context).height <
        AppBreakpoints.treasuryChartLowHeightMax;
    return Semantics(
      label: l10n.treasuryChartSemantics(
        register.name,
        TreasuryFormat.money(s.openingInCents, currency),
        TreasuryFormat.money(s.closingInCents, currency),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(
            AppDimensions.treasuryPanelRadius,
          ),
          border: Border.all(color: AppColors.border),
          boxShadow: TreasuryTones.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.treasuryRegisterCardPadV),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Head(
                    header: _Header(
                      register: register,
                      subtitle: l10n.treasuryChartBalance(
                        granularityLabel(l10n, granularity),
                      ),
                    ),
                    figures: _Figures(synthesis: s, currency: currency),
                    beside: width >= AppBreakpoints.treasuryChartCompactMax,
                    width: width,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (known.isEmpty)
                    Text(
                      l10n.treasuryChartNoPoint,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    SelectableBalanceLine(
                      height: low
                          ? AppDimensions.treasuryChartHeightLow
                          : _heightFor(width),
                      currency: currency,
                      openingInCents: s.openingInCents,
                      lineColor: accent,
                      onOpenSlot: onOpenPoint == null
                          ? null
                          : (index) => onOpenPoint!(series.points[index]),
                      slots: [
                        for (final (index, p) in series.points.indexed)
                          BalanceSlot(
                            label: bucketLabel(
                              l10n,
                              granularity,
                              period,
                              p,
                              index,
                            ),
                            balanceInCents: p.balanceInCents,
                            inflowsInCents: p.inflowsInCents,
                            outflowsInCents: p.outflowsInCents,
                            partial: p.partial,
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// La hauteur suit la largeur reçue par la courbe, comme dans la maquette.
  static double _heightFor(double width) => switch (width) {
    < AppBreakpoints.treasuryChartPhoneMax =>
      AppDimensions.treasuryChartHeightPhone,
    < AppBreakpoints.treasuryChartCompactMax =>
      AppDimensions.treasuryChartHeightCompact,
    _ => AppDimensions.treasuryChartHeight,
  };

  static String granularityLabel(
    AppLocalizations l10n,
    EvolutionGranularity granularity,
  ) => switch (granularity) {
    EvolutionGranularity.hour => l10n.treasuryGranHour,
    EvolutionGranularity.day => l10n.treasuryGranDay,
    EvolutionGranularity.week => l10n.treasuryGranWeek,
    EvolutionGranularity.month => l10n.treasuryGranMonth,
  };

  /// Le libellé d'axe d'une tranche, lu à l'heure de l'école : « 9 h »,
  /// « lun. », « S2 », « oct. ».
  static String bucketLabel(
    AppLocalizations l10n,
    EvolutionGranularity granularity,
    EvolutionPeriod period,
    EvolutionPoint point,
    int index,
  ) {
    final start = SchoolTime.wallClock(point.start);
    return switch (granularity) {
      EvolutionGranularity.hour => l10n.treasuryHourBucket(start.hour),
      EvolutionGranularity.day =>
        period == EvolutionPeriod.week
            ? l10n.treasuryDayBucket(start)
            : l10n.treasuryShortDateBucket(start),
      // Une période libre en semaines se date (« 5 oct. ») ; un mois les
      // numérote (S1 … Sn).
      EvolutionGranularity.week =>
        period == EvolutionPeriod.custom
            ? l10n.treasuryShortDateBucket(start)
            : l10n.treasuryWeekBucket(index + 1),
      EvolutionGranularity.month => l10n.treasuryMonthBucket(start),
    };
  }
}

/// La caisse et ses chiffres : côte à côte quand la carte le permet, sinon
/// l'un sous l'autre.
class _Head extends StatelessWidget {
  final Widget header;
  final Widget figures;
  final bool beside;
  final double width;

  const _Head({
    required this.header,
    required this.figures,
    required this.beside,
    required this.width,
  });

  @override
  Widget build(BuildContext context) => beside
      ? Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: width * AppDimensions.treasuryChartHeadShare,
              ),
              child: header,
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: figures),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpacing.md),
            figures,
          ],
        );
}

class _Header extends StatelessWidget {
  final CashRegister register;
  final String subtitle;

  const _Header({required this.register, required this.subtitle});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: AppDimensions.treasuryIconBox,
        height: AppDimensions.treasuryIconBox,
        decoration: BoxDecoration(
          gradient: TreasuryTones.gradient(register.currency),
          borderRadius: BorderRadius.circular(
            AppDimensions.treasuryIconBoxRadius,
          ),
        ),
        child: const Icon(
          Icons.payments_outlined,
          size: AppSpacing.lg + 2,
          color: AppColors.surfaceRaised,
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(register.name, style: AppTypography.titleSmall),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Ouverture, entrées, sorties, écarts s'il y en a, puis le solde et sa
/// variation (entrées − sorties) / ouverture ; « — » si l'ouverture vaut 0.
class _Figures extends StatelessWidget {
  final CashSynthesis synthesis;
  final TreasuryCurrency currency;

  const _Figures({required this.synthesis, required this.currency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = synthesis;
    final variation = s.variationPercent;
    final trend = variation == null
        ? '—'
        : '${variation > 0
              ? '▲ +'
              : variation < 0
              ? '▼ '
              : ''}$variation %';
    final trendInk = variation == null || variation == 0
        ? AppColors.textSecondary
        : variation > 0
        ? TreasuryTones.inflow.ink
        : TreasuryTones.outflow.ink;
    return TreasuryFigureGrid(
      lastSpan: 2,
      children: [
        TreasuryFigure(
          icon: Icons.calendar_today_outlined,
          label: l10n.treasuryOpening,
          value: TreasuryFormat.money(s.openingInCents, currency),
          tone: TreasuryTones.opening,
          alignEnd: true,
        ),
        TreasuryFigure(
          icon: Icons.download_outlined,
          label: l10n.treasuryInflows,
          value: TreasuryFormat.signedMoney(s.inflowsInCents, currency),
          tone: TreasuryTones.inflow,
          alignEnd: true,
        ),
        TreasuryFigure(
          icon: Icons.upload_outlined,
          label: l10n.treasuryOutflows,
          value: TreasuryFormat.signedMoney(-s.outflowsInCents, currency),
          tone: TreasuryTones.outflow,
          alignEnd: true,
        ),
        // R17 : sans les écarts, ouverture + entrées − sorties ne tomberait
        // pas sur le solde.
        if (s.gapsInCents != 0)
          TreasuryFigure(
            icon: Icons.error_outline,
            label: l10n.treasuryChartGaps,
            value: TreasuryFormat.signedMoney(s.gapsInCents, currency),
            tone: TreasuryTones.outflow,
            alignEnd: true,
          ),
        TreasuryFigure(
          label: l10n.treasuryChartBalanceLabel,
          value: TreasuryFormat.money(s.closingInCents, currency),
          tone: TreasuryTones.currency(currency),
          alignEnd: true,
          valueInk: AppColors.textPrimary,
          valueSize: AppDimensions.treasuryPeriodTotalSize - 3,
          trailing: TextSpan(
            text: '  $trend',
            style: AppTypography.labelSmall.copyWith(
              color: trendInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
