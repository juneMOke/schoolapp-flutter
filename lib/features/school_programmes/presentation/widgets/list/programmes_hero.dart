import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau des programmes : le niveau, et les trois façons de le regarder.
class ProgrammesHero extends StatelessWidget {
  /// Au-delà, le choix du niveau passe dans une liste.
  static const _maxTabs = 3;

  final SchoolProgrammesState state;
  final ValueChanged<String> onLevel;
  final ValueChanged<ProgrammesView> onView;

  const ProgrammesHero({
    super.key,
    required this.state,
    required this.onLevel,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview;
    final ready = state.load == ProgrammesLoad.ready;
    final narrow = AgendaHero.isNarrow(context);
    return CoursHero(
      eyebrow: l10n.opgEyebrow,
      title: l10n.opgTitle,
      meta: [
        if (ready) ...[
          CoursHeroMeta(
            Icons.people_outline_rounded,
            l10n.opgClasses(overview.classes.length),
          ),
          CoursHeroMeta(
            Icons.menu_book_outlined,
            l10n.opgBranches(overview.programmes.length),
          ),
        ],
      ],
      action: overview.levels.length < 2 ? null : _levels(l10n, narrow),
      blocks: [
        if (ready && overview.programmes.isNotEmpty)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.opgViews,
            child: LayoutBuilder(
              builder: (context, box) {
                const gap = AppSpacing.md - 2;
                final tiles = [
                  for (final view in ProgrammesView.values)
                    _tile(l10n, view, narrow),
                ];
                final fits =
                    (box.maxWidth - 2 * gap) / tiles.length >=
                    MediaQuery.textScalerOf(
                      context,
                    ).scale(AppDimensions.opgViewTileMin);
                return fits
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: gap,
                          children: [
                            for (final tile in tiles) Expanded(child: tile),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: gap,
                        children: tiles,
                      );
              },
            ),
          ),
      ],
    );
  }

  Widget _levels(AppLocalizations l10n, bool narrow) {
    final levels = state.overview.levels;
    final selected = state.levelId ?? state.overview.level!.id;
    // À côté du titre, le bandeau ne borne pas la largeur.
    return LayoutBuilder(
      builder: (context, box) {
        final expand = narrow && box.hasBoundedWidth;
        if (levels.length <= _maxTabs) {
          return KubaBannerTabs<String>(
            expand: expand,
            semanticsLabel: l10n.opgLevels,
            selected: selected,
            onSelected: onLevel,
            tabs: [
              for (final level in levels)
                KubaBannerTab(value: level.id, label: level.name),
            ],
          );
        }
        return SizedBox(
          width: expand ? box.maxWidth : AppDimensions.opgClassCard,
          child: ResultsBannerSelect<String>(
            semanticsLabel: l10n.opgLevels,
            placeholder: l10n.opgLevels,
            options: [
              for (final level in levels) (value: level.id, label: level.name),
            ],
            value: selected,
            onChanged: onLevel,
          ),
        );
      },
    );
  }

  Widget _tile(AppLocalizations l10n, ProgrammesView view, bool narrow) {
    final overview = state.overview;
    final (icon, label, count, detail) = switch (view) {
      ProgrammesView.all => (
        Icons.menu_book_outlined,
        narrow ? l10n.opgAllShort : l10n.opgAll,
        overview.programmes.length,
        null,
      ),
      ProgrammesView.late => (
        Icons.history_rounded,
        l10n.opgLate,
        overview.lateOnes.length,
        l10n.opgLateDetail,
      ),
      ProgrammesView.untreated => (
        Icons.block_rounded,
        narrow ? l10n.opgUntreatedShort : l10n.opgUntreated,
        overview.untreated,
        l10n.opgUntreatedDetail,
      ),
    };
    return CoursHeroChoice(
      selected: state.view == view,
      onTap: () => onView(view),
      semantics: ['$label. $count', ?detail].join(' '),
      builder: (context, ink, muted) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.tight,
            children: [
              Icon(icon, size: AppDimensions.crsMetaIcon, color: ink),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '$count',
                style: AppTypography.agendaTileFigure.copyWith(color: ink),
              ),
              if (detail != null && !narrow)
                Expanded(
                  child: Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: muted),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
