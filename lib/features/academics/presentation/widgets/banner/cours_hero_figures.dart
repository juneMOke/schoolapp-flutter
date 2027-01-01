import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';

/// Une tuile du bandeau : elle compte, et filtre la page.
typedef CoursHeroFigure<T> = ({
  T value,
  IconData icon,
  String label,
  int count,
  String? detail,
});

/// Les tuiles qui comptent et filtrent, côte à côte ou l'une sous l'autre.
class CoursHeroFigures<T> extends StatelessWidget {
  final String semanticsLabel;
  final List<CoursHeroFigure<T>> figures;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Au téléphone, deux tuiles par rangée ; faux par défaut.
  final bool pairs;

  const CoursHeroFigures({
    super.key,
    required this.semanticsLabel,
    required this.figures,
    required this.selected,
    required this.onSelected,
    this.pairs = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticsLabel,
    child: LayoutBuilder(
      builder: (context, box) {
        const gap = AppSpacing.md - 2;
        final narrow = AgendaHero.isNarrow(context);
        final tiles = [for (final f in figures) _tile(f, narrow)];
        if (pairs && narrow) {
          return Column(
            spacing: gap,
            children: [
              for (var i = 0; i < tiles.length; i += 2)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                      for (final tile in tiles.skip(i).take(2))
                        Expanded(child: tile),
                    ],
                  ),
                ),
            ],
          );
        }
        final fits =
            (box.maxWidth - (tiles.length - 1) * gap) / tiles.length >=
            MediaQuery.textScalerOf(
              context,
            ).scale(AppDimensions.opgViewTileMin);
        return fits
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [for (final tile in tiles) Expanded(child: tile)],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: tiles,
              );
      },
    ),
  );

  Widget _tile(CoursHeroFigure<T> figure, bool narrow) {
    final (:value, :icon, :label, :count, :detail) = figure;
    return CoursHeroChoice(
      selected: selected == value,
      onTap: () => onSelected(value),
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
