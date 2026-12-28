import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';

/// Les tuiles d'un bandeau d'Agenda : une rangée dont la première est plus
/// large ; au téléphone, la première seule puis deux par deux.
class AgendaHeroTiles extends StatelessWidget {
  final List<Widget> tiles;

  /// Sous cette largeur par tuile, à partir de 760, les trois premières
  /// tiennent la rangée et le reste passe dessous. `null` — le défaut — : une
  /// seule rangée.
  final double? minTileWidth;

  const AgendaHeroTiles({super.key, required this.tiles, this.minTileWidth});

  static const _firstRow = 3;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    Widget rise(int i) =>
        EtRiseIn(delay: AppMotion.panelStep * (i + 2), child: tiles[i]);
    Widget row(List<Widget> children) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.agendaTileGap,
        children: children,
      ),
    );
    Widget span(int from, int to) => row([
      for (var i = from; i < to; i++)
        Expanded(
          flex: i == 0
              ? AppDimensions.agendaTileLeadFlex
              : AppDimensions.agendaTileFlex,
          child: rise(i),
        ),
    ]);
    if (!AgendaHero.isNarrow(context)) {
      final min = minTileWidth;
      if (min == null || tiles.length <= _firstRow) {
        return span(0, tiles.length);
      }
      return LayoutBuilder(
        builder: (context, box) => box.maxWidth >= min * tiles.length
            ? span(0, tiles.length)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimensions.agendaTileGap,
                children: [span(0, _firstRow), span(_firstRow, tiles.length)],
              ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.agendaTileGap,
      children: [
        rise(0),
        for (var i = 1; i < tiles.length; i += 2)
          row([
            Expanded(child: rise(i)),
            Expanded(
              child: i + 1 < tiles.length
                  ? rise(i + 1)
                  : const SizedBox.shrink(),
            ),
          ]),
      ],
    );
  }
}

/// Une tuile : icône et libellé en capitales, valeur (texte, ou nombre qui
/// défile), précision. Avec [onTap], une flèche la dit cliquable ; [selected]
/// marque le filtre qu'elle pose.
class AgendaHeroTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? text;

  /// Un nombre : il défile jusqu'à sa valeur. Exclut [text].
  final int? count;
  final String Function(num value)? format;
  final String detail;
  final VoidCallback? onTap;

  /// La première tuile : voile plus clair et bord or.
  final bool lead;
  final bool selected;
  final Color? valueColor;
  final Color? iconColor;

  const AgendaHeroTile({
    super.key,
    required this.icon,
    required this.label,
    required this.detail,
    this.text,
    this.count,
    this.format,
    this.onTap,
    this.lead = false,
    this.selected = false,
    this.valueColor,
    this.iconColor,
  }) : assert((text == null) != (count == null), 'un texte ou un nombre');

  String _format(num value) => format?.call(value) ?? '${value.round()}';

  @override
  Widget build(BuildContext context) {
    final narrow = AgendaHero.isNarrow(context);
    final body = Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: narrow
            ? AppDimensions.agendaTilePadNarrow
            : AppDimensions.agendaTilePad,
        vertical: AppDimensions.agendaTilePadV,
      ),
      decoration: BoxDecoration(
        color: lead || selected
            ? AppColors.agendaHeroLead
            : AppColors.agendaHeroTile,
        borderRadius: BorderRadius.circular(AppDimensions.agendaTileRadius),
        border: Border.all(
          color: selected
              ? AppColors.orDoux
              : lead
              ? AppColors.agendaHeroLeadBorder
              : AppColors.calendarBannerTileBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labelRow(),
          const SizedBox(height: AppSpacing.xs / 2),
          _value(narrow),
          Text(
            detail,
            maxLines: narrow && !lead ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
    final spoken = '$label. ${text ?? _format(count!)}. $detail';
    if (onTap == null) {
      return Semantics(label: spoken, excludeSemantics: true, child: body);
    }
    return Semantics(
      button: true,
      selected: selected ? true : null,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
      child: EtPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.agendaTileRadius),
        child: body,
      ),
    );
  }

  Widget _labelRow() => Row(
    children: [
      Icon(
        icon,
        size: AppDimensions.agendaTileIcon,
        color: iconColor ?? AppColors.orDoux,
      ),
      const SizedBox(width: AppSpacing.tight),
      // Un libellé trop long se réduit plutôt que de se couper.
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
              fontWeight: FontWeight.w600,
              letterSpacing: AppTypography.capsLetterSpacing,
            ),
          ),
        ),
      ),
      if (onTap != null)
        Icon(
          selected ? Icons.check_rounded : Icons.arrow_forward_rounded,
          size: AppDimensions.agendaTileIcon,
          color: selected ? AppColors.orDoux : AppColors.kubaBannerOnMuted,
        ),
    ],
  );

  /// La valeur se réduit plutôt que de se couper ; dans une petite tuile de
  /// téléphone, un texte long passe à la ligne, il deviendrait illisible.
  Widget _value(bool narrow) {
    final style =
        (narrow && !lead
                ? AppTypography.agendaTileFigureNarrow
                : AppTypography.agendaTileFigure)
            .copyWith(
              color: valueColor ?? AppColors.kubaBannerOn,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
    if (narrow && !lead && text != null) {
      return Text(
        text!,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: count == null
          ? Text(text!, maxLines: 1, style: style)
          : EtCountUp(value: count!, format: _format, style: style),
    );
  }
}
