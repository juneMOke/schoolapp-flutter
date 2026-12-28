import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';

/// Une tuile du bandeau : libellé en capitales, chiffre, précision.
class ListsTile {
  final IconData icon;
  final String label;
  final num value;
  final String Function(num value) format;
  final String hint;
  final Color? figure;

  /// La tuile en avant : plus large, bordée d'or.
  final bool lead;

  /// Touchée, elle filtre ou mène ailleurs.
  final VoidCallback? onTap;

  /// Elle filtre en ce moment ; `null` : elle ne filtre pas.
  final bool? selected;

  const ListsTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.hint,
    this.format = _whole,
    this.figure,
    this.lead = false,
    this.onTap,
    this.selected,
  });

  static String _whole(num value) => '${value.round()}';
}

/// Le bandeau des deux vues : surtitre, titre, phrase, actions, une ligne de
/// résumé et les tuiles.
class ListsBanner extends StatelessWidget {
  final String overtitle;
  final String title;
  final Widget intro;
  final String summary;
  final List<ListsTile> tiles;
  final List<Widget> actions;

  const ListsBanner({
    super.key,
    required this.overtitle,
    required this.title,
    required this.intro,
    required this.summary,
    required this.tiles,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final narrow = ListsEnv.isNarrow(context);
    return KubaBanner(
      side: narrow ? AppSpacing.lg : AppSpacing.xl,
      bottom: AppSpacing.sectionGap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!narrow) const SizedBox(height: AppSpacing.xs),
          _head(narrow),
          const SizedBox(height: AppSpacing.lg),
          const Divider(height: 1, color: AppColors.calendarBannerTileBorder),
          const SizedBox(height: AppSpacing.md),
          Text(
            summary,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.kubaBannerOn,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _ListsTiles(tiles: tiles, narrow: narrow),
        ],
      ),
    );
  }

  Widget _head(bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(overtitle),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: narrow
                  ? AppTypography.headlineMedium.fontSize
                  : AppTypography.headlineLarge.fontSize,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.clsListIntroMax,
          ),
          child: DefaultTextStyle.merge(
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
            child: intro,
          ),
        ),
      ],
    );
    if (actions.isEmpty) return texts;
    final trailing = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: actions,
    );
    return narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [texts, trailing],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: texts),
              trailing,
            ],
          );
  }
}

class _ListsTiles extends StatelessWidget {
  final List<ListsTile> tiles;
  final bool narrow;

  const _ListsTiles({required this.tiles, required this.narrow});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Au téléphone couché, cinq tuiles tiennent encore en une rangée.
      if (box.maxWidth >= AppBreakpoints.dataTableCardsMax) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.clsListTileGap,
            children: [
              for (final tile in tiles)
                Expanded(
                  flex: tile.lead
                      ? (AppDimensions.clsListTileLead * 100).round()
                      : 100,
                  child: _Tile(tile),
                ),
            ],
          ),
        );
      }
      final lead = [
        for (final t in tiles)
          if (t.lead) t,
      ];
      final others = [
        for (final t in tiles)
          if (!t.lead) t,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.clsListTileGap,
        children: [
          for (final tile in lead) _Tile(tile),
          for (var i = 0; i < others.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimensions.clsListTileGap,
                children: [
                  Expanded(child: _Tile(others[i])),
                  Expanded(
                    child: i + 1 < others.length
                        ? _Tile(others[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _Tile extends StatelessWidget {
  final ListsTile tile;

  const _Tile(this.tile);

  @override
  Widget build(BuildContext context) {
    final selected = tile.selected ?? false;
    final accent = tile.figure ?? AppColors.orDoux;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final card = Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.clsListTileMin,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: tile.lead || selected
            ? AppColors.kubaBannerTileHover
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: tile.lead || selected
              ? AppColors.orDoux
              : AppColors.calendarBannerTileBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                tile.icon,
                size: AppDimensions.detailMiniIconSize,
                color: accent,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  tile.label.toUpperCase(),
                  style: AppTypography.labelCaps.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
              if (tile.onTap != null)
                Icon(
                  selected ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  size: AppDimensions.detailMiniIconSize,
                  color: selected
                      ? AppColors.orDoux
                      : AppColors.kubaBannerOnMuted,
                ),
            ],
          ),
          EtCountUp(
            value: tile.value,
            format: tile.format,
            style: AppTypography.titleLarge.copyWith(
              color: tile.figure ?? AppColors.kubaBannerOn,
              fontWeight: FontWeight.w700,
              fontSize: tile.lead
                  ? AppDimensions.clsListFigureLead
                  : AppDimensions.clsListFigure,
            ),
          ),
          Text(tile.hint, style: muted),
        ],
      ),
    );
    final label = '${tile.label}, ${tile.format(tile.value)}, ${tile.hint}';
    if (tile.onTap == null) {
      return Semantics(label: label, excludeSemantics: true, child: card);
    }
    return Semantics(
      button: true,
      selected: tile.selected,
      label: label,
      onTap: tile.onTap,
      excludeSemantics: true,
      child: EtPressable(
        onTap: tile.onTap,
        borderRadius: AppRadius.brLg,
        child: card,
      ),
    );
  }
}
