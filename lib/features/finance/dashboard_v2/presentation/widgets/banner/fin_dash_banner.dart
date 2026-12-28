import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/banner/fin_dash_period_bar.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/banner/fin_dash_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : titre, taux du jour, période, quatre tuiles et onglets. Il reste
/// en place sous un chargement, un vide ou une erreur : la période doit
/// rester accessible, c'est souvent elle qui fait sortir du vide.
class FinDashBanner extends StatelessWidget {
  final FinDashboard? dashboard;

  /// La lecture a échoué : sans chiffres gardés, « — », jamais zéro.
  final bool failed;
  final String schoolYear;
  final DateTime? yearStart;
  final FinDashWindow window;
  final FinDashView view;
  final int? journalCount;

  /// Le journal porte des noms : sans `finance.payment.read`, pas d'onglet.
  final bool showJournal;
  final double width;
  final ValueChanged<FinDashWindow> onWindow;
  final ValueChanged<FinDashView> onView;
  final ValueChanged<String>? onTill;
  final VoidCallback? onMobileMoney;

  const FinDashBanner({
    super.key,
    required this.dashboard,
    this.failed = false,
    required this.schoolYear,
    required this.window,
    required this.view,
    required this.width,
    required this.onWindow,
    required this.onView,
    required this.onTill,
    required this.onMobileMoney,
    this.journalCount,
    this.showJournal = true,
    this.yearStart,
  });

  /// La marge de la maquette hors téléphone, en plus de celle du bandeau.
  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final d = dashboard;
    final rate = d?.equivalent?.rate;
    final rateText = rate == null
        ? null
        : l10n.finDashRateValue(
            // Le taux se lit en francs pour un dollar (« 2 850 »).
            MoneyFormat.amountOnly(Money((rate * 100).round(), 'CDF')),
          );
    final ratePill = rateText == null
        ? KubaBannerPill(
            icon: Icons.sync_alt_rounded,
            text: l10n.finDashRateMissing,
          )
        : _RatePill(prefix: l10n.finDashRatePrefix, value: rateText);

    final caption = d == null
        ? null
        : [
            FinDashLabels.window(d, l10n),
            FinDashLabels.comparison(d, l10n),
          ].join(' · ');

    final head = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.start,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            KubaBannerOvertitle(
              l10n.finDashOvertitle(FinDashLabels.schoolYear(schoolYear)),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.finDashTitle,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.kubaBannerOn,
                fontSize: narrow
                    ? AppTypography.headlineMedium.fontSize
                    : AppTypography.headlineLarge.fontSize,
              ),
            ),
          ],
        ),
        // « Taux non saisi » se dit d'une réponse, pas d'une attente.
        if (d != null) ratePill,
      ],
    );

    final tabs = KubaBannerTabs<FinDashView>(
      semanticsLabel: l10n.finDashViewsA11y,
      expand: narrow,
      selected: view,
      onSelected: onView,
      tabs: [
        KubaBannerTab(
          value: FinDashView.overview,
          label: narrow
              ? l10n.finDashViewOverviewShort
              : l10n.finDashViewOverview,
          icon: narrow ? null : Icons.grid_view_rounded,
        ),
        if (showJournal)
          KubaBannerTab(
            value: FinDashView.journal,
            label: narrow
                ? l10n.finDashViewJournalShort
                : l10n.finDashViewJournal,
            icon: narrow ? null : Icons.receipt_long_outlined,
            count: journalCount,
          ),
      ],
    );

    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            const SizedBox(height: AppSpacing.md),
            FinDashPeriodBar(
              window: window,
              onWindow: onWindow,
              caption: caption,
              yearStart: yearStart,
            ),
            const SizedBox(height: AppSpacing.lg),
            FinDashTiles(
              dashboard: d,
              failed: failed,
              width: width,
              onTill: onTill,
              onMobileMoney: onMobileMoney,
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(alignment: AlignmentDirectional.centerStart, child: tabs),
          ],
        ),
      ),
    );
  }
}

/// « Taux du jour **1 $ = 2 850 FC** » : la pilule du socle met en gras le
/// début du texte, la maquette met en gras la fin.
class _RatePill extends StatelessWidget {
  final String prefix;
  final String value;

  const _RatePill({required this.prefix, required this.value});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOn,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.tight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sync_alt_rounded,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.orDoux,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$prefix  '),
                    TextSpan(
                      text: value,
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
