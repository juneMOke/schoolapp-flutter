import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La disposition du bandeau, prise sur la **largeur reçue par la page** et
/// la hauteur de la fenêtre (spec §4.1, Q7, Q9).
enum InsTdbBannerLayout {
  /// Sous 540 : jauges l'une sous l'autre, onglets pleine largeur.
  stacked,

  /// De 540 à 760 : les trois jauges sur une ligne (Q7), effectif réduit.
  narrowRow,

  /// De 760 à 1100 : l'effectif, puis les trois jauges sur une ligne.
  row,

  /// Dès 1100 : l'effectif et les onglets à gauche, les jauges à droite.
  side,

  /// Fenêtre basse (sous 480) : effectif réduit, jauges sur une ligne sans
  /// sous-titres, pour que le bandeau ne prenne pas tout l'écran (Q9).
  /// L'effectif et trois jauges ne tiennent pas côte à côte sur 708 dp : les
  /// jauges restent dessous.
  low;

  static InsTdbBannerLayout of({
    required double receivedWidth,
    required double windowHeight,
  }) {
    if (windowHeight < AppBreakpoints.bannerCompactMaxHeight &&
        receivedWidth >= AppBreakpoints.dashboardGaugesRowMin) {
      return low;
    }
    if (receivedWidth >= AppBreakpoints.wideWindow) return side;
    if (receivedWidth >= AppBreakpoints.detailCompactMax) return row;
    if (receivedWidth >= AppBreakpoints.dashboardGaugesRowMin) return narrowRow;
    return stacked;
  }

  bool get compactHeadcount => this != side && this != row;
}

/// Bloc A : le bandeau sombre de l'effectif, ses trois jauges et les onglets.
/// Il porte sur l'année entière : la période du rythme ne le change pas (A3).
class InsTdbBanner extends StatelessWidget {
  final EnrollmentOverview overview;
  final InsTdbBannerLayout layout;

  /// Les onglets de la page (`SegmentedTabFilter` sur fond sombre).
  final Widget tabs;

  const InsTdbBanner({
    super.key,
    required this.overview,
    required this.layout,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final h = overview.headcount;
    final day = formatLongDay(SchoolTime.wallClock(overview.situationAt), l10n);
    final dense = layout == InsTdbBannerLayout.low;

    // Les chiffres se taisent pour le lecteur d'écran : le résumé du bandeau
    // les dit une fois. Les onglets, eux, restent atteignables.
    final head = ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          KubaBannerOvertitle(l10n.insTdbOvertitle(overview.academicYearName)),
          const SizedBox(height: AppSpacing.sm),
          InsTdbHeadcount(
            total: h.total,
            unit: l10n.insTdbHeadcountUnit(h.total),
            compact: layout.compactHeadcount,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              KubaBannerPill(
                text: l10n.insTdbAddedToday(formatCount(h.addedToday)),
                strong: '+${formatCount(h.addedToday)}',
              ),
              KubaBannerPill(
                text: l10n.insTdbAddedWeek(formatCount(h.addedThisWeek)),
                strong: '+${formatCount(h.addedThisWeek)}',
              ),
              KubaBannerPill(
                text: l10n.insTdbAsOf(day),
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),
        ],
      ),
    );

    // À l'arrivée (M1), les jauges entrent l'une après l'autre.
    final arriving = DashboardMotion.of(context).figuresMove;
    final gauges =
        [
              InsTdbGauge(
                label: l10n.insTdbGaugeGirls,
                percent: h.girlsPercent,
                percentText: (v) => l10n.insTdbPercent('$v'),
                detail: l10n.insTdbGaugeGirlsDetail(
                  h.girls,
                  h.boys,
                  formatCount(h.girls),
                  formatCount(h.boys),
                ),
                color: AppColors.enrollmentBannerGaugeGirls,
                dense: dense,
              ),
              InsTdbGauge(
                label: l10n.insTdbGaugeNew,
                percent: h.newPercent,
                percentText: (v) => l10n.insTdbPercent('$v'),
                detail: l10n.insTdbGaugeNewDetail(
                  formatCount(h.newStudents),
                  formatCount(h.formerStudents),
                ),
                color: AppColors.enrollmentBannerGaugeNew,
                dense: dense,
              ),
              InsTdbGauge(
                label: l10n.insTdbGaugeComplete,
                percent: h.completePercent,
                percentText: (v) => l10n.insTdbPercent('$v'),
                detail: l10n.insTdbGaugeCompleteDetail(
                  h.incompleteDossiers,
                  formatCount(h.incompleteDossiers),
                ),
                color: AppColors.enrollmentBannerGaugeComplete,
                dense: dense,
              ),
            ].indexed
            .map(
              (e) => DashboardArrival(
                index: e.$1 + 1,
                enabled: arriving,
                child: e.$2,
              ),
            )
            .toList();

    // Pas d'`IntrinsicHeight` : il mesurait les tuiles sans leur largeur
    // bornée, et un libellé passé à la ligne débordait en bas.
    Widget gaugesRow({double? tileMax}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < gauges.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: tileMax ?? double.infinity),
              child: ExcludeSemantics(child: gauges[i]),
            ),
          ),
        ],
      ],
    );

    // Les onglets gardent leur largeur ; en étroit, ils la prennent toute.
    final tabsBox = Align(
      alignment: AlignmentDirectional.centerStart,
      child: tabs,
    );

    final Widget body = switch (layout) {
      // La maquette donne environ trois huitièmes à l'effectif et trois aux
      // jauges : « Nouveaux élèves » tient alors sur une ligne.
      // L'effectif à gauche (deux cinquièmes, comme la maquette), les jauges
      // à droite ; les onglets dessous, à leur largeur : avec la
      // Réinscription, trois onglets ne tiennent pas sous l'effectif seul.
      InsTdbBannerLayout.side => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: head),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxl),
                  child: gaugesRow(
                    tileMax: AppDimensions.enrollmentBannerGaugeTileMax,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          tabsBox,
        ],
      ),
      InsTdbBannerLayout.row ||
      InsTdbBannerLayout.narrowRow ||
      InsTdbBannerLayout.low => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          const SizedBox(height: AppSpacing.lg),
          gaugesRow(),
          const SizedBox(height: AppSpacing.lg),
          tabsBox,
        ],
      ),
      InsTdbBannerLayout.stacked => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          const SizedBox(height: AppSpacing.lg),
          for (final g in gauges) ...[
            ExcludeSemantics(child: g),
            const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.xs),
          tabsBox,
        ],
      ),
    };

    return Semantics(
      container: true,
      label: l10n.insTdbBannerA11y(
        formatCount(h.total),
        overview.academicYearName,
        day,
        h.girlsPercent,
        h.newPercent,
        h.completePercent,
      ),
      child: KubaBanner(stripe: false, goldFilet: true, child: body),
    );
  }
}
