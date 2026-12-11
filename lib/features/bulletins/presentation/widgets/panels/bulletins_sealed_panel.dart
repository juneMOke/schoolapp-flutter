import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_remise_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Bulletins scellés » (spec B10) : la remise aux familles (remis,
/// envoyés aux parents, non remis), la plage des numéros, et ce qu'on fait
/// pour corriger une note.
class BulletinsSealedPanel extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinScelle> bulletins;

  const BulletinsSealedPanel({
    super.key,
    required this.unite,
    required this.bulletins,
  });

  /// La plage « N° premier à dernier », dans l'ordre des numéros.
  static (String, String)? range(List<BulletinScelle> bulletins) {
    final numbers = bulletins.map((b) => b.numero).whereType<String>().toList()
      ..sort();
    if (numbers.isEmpty) return null;
    return (numbers.first, numbers.last);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int count(BulletinRemise r) => bulletins.where((b) => b.remise == r).length;
    final counts = {for (final r in BulletinRemise.values) r: count(r)};
    final date = unite.scelleLe ?? bulletins.firstOrNull?.scelleLe;
    final span = range(bulletins);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            for (final r in BulletinRemise.values)
              ResultsPop(
                child: _RemiseChip(remise: r, count: counts[r]!),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingM),
        _StackedBar(counts: counts, total: bulletins.length),
        if (span != null) ...[
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            span.$1 == span.$2
                ? l10n.bulletinsSealedNumber(span.$1)
                : l10n.bulletinsSealedRange(span.$1, span.$2),
            style: AppTextStyles.codeMuted.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
    final right = Container(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      decoration: BoxDecoration(
        color: AppColors.bulHelpSurface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: AppDimensions.detailMiniIconSize,
            color: AppColors.bleuArdoise,
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.bulletinsSealedHelpLead),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: Semantics(
                      link: true,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: () => context.go(
                            AppRoutesNames.homeSubMenuPath(
                              MenuConstants.resultatsTableauId,
                            ),
                          ),
                          // Le texte d'un WidgetSpan est déjà agrandi par son
                          // paragraphe : ne pas l'agrandir une seconde fois.
                          child: Text(
                            l10n.bulletinsSealedHelpLink,
                            textScaler: TextScaler.noScaling,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.bleuArdoise,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextSpan(text: l10n.bulletinsSealedHelpTail),
                ],
              ),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
    return ResultsPanel(
      icon: Icons.lock_outline,
      tone: AppColors.vertSavane,
      toneSoft: AppColors.rtbClosedSoft,
      title: l10n.bulletinsSealedTitle(BulletinsFormat.unite(l10n, unite)),
      subtitle: l10n.bulletinsSealedSubtitle(
        BulletinsFormat.day(date),
        bulletins.length,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < AppBreakpoints.classResultsCardsMax
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  left,
                  const SizedBox(height: AppDimensions.spacingM),
                  right,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: left),
                  const SizedBox(width: AppDimensions.spacingXL),
                  Expanded(flex: 2, child: right),
                ],
              ),
      ),
    );
  }
}

class _RemiseChip extends StatelessWidget {
  final BulletinRemise remise;
  final int count;

  const _RemiseChip({required this.remise, required this.count});

  @override
  Widget build(BuildContext context) {
    final look = BulletinsRemiseLook.of(AppLocalizations.of(context)!, remise);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.chipPaddingH,
        vertical: AppDimensions.bulletinsChipPaddingV,
      ),
      decoration: BoxDecoration(
        color: look.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            look.icon,
            size: AppDimensions.detailMiniIconSize,
            color: look.ink,
          ),
          const SizedBox(width: AppDimensions.spacingXS),
          Flexible(
            child: Text(
              '${look.label} · $count',
              style: AppTextStyles.caption.copyWith(
                color: look.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La barre empilée remis | envoyés | non remis, qui pousse à l'arrivée.
class _StackedBar extends StatelessWidget {
  final Map<BulletinRemise, int> counts;
  final int total;

  const _StackedBar({required this.counts, required this.total});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (total == 0) return const SizedBox.shrink();
    Widget bar(double t) => ClipRRect(
      borderRadius: AppRadius.brPill,
      child: SizedBox(
        height: AppDimensions.bulletinsGauge,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in BulletinRemise.values)
              if (counts[r]! > 0)
                Expanded(
                  flex: counts[r]!,
                  child: r == BulletinRemise.nonRemis
                      ? const SizedBox.shrink()
                      : FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: t,
                          child: ColoredBox(
                            color: BulletinsRemiseLook.of(l10n, r).bar,
                          ),
                        ),
                ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.rtbGaugeTrack,
        borderRadius: AppRadius.brPill,
      ),
      child: resultsMotion(context)
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.entranceSlow,
              curve: AppMotion.outCurve,
              builder: (context, t, _) => bar(t),
            )
          : bar(1),
    );
  }
}
