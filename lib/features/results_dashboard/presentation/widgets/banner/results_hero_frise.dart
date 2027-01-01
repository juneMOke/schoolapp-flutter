import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frise_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise de l'année (R1) : un groupe par trimestre ou semestre avec sa
/// moyenne, une case par période, puis l'année. Une ligne par rythme.
///
/// Trop étroite pour ses cases, elle défile de côté.
class ResultsHeroFrise extends StatelessWidget {
  final List<ResultsFrise> frises;
  final String? selectedKey;
  final ValueChanged<String> onPick;

  const ResultsHeroFrise({
    super.key,
    required this.frises,
    required this.selectedKey,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: AppLocalizations.of(context)!.rdFriseLabel(
      ResultsUnitScope.word(stages: ResultsFrise.allStages(frises)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, frise) in frises.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          if (frises.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                frise.cycles.map((c) => c.libelle).join(' · '),
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ),
          _line(context, frise),
        ],
      ],
    ),
  );

  Widget _line(BuildContext context, ResultsFrise frise) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final cell = AppDimensions.rdFriseCellMin * scale;
      final year = AppDimensions.rdFriseYear * scale;
      final cells = frise.groupes.fold<int>(0, (n, g) => n + g.cases.length);
      final natural =
          cells * (cell + AppDimensions.rdFriseCellGap) +
          frise.groupes.length *
              (2 * AppDimensions.rdFriseInset + AppDimensions.rdFriseGap) +
          year;
      final fits = natural <= constraints.maxWidth;
      final groups = [
        for (final (i, g) in frise.groupes.indexed)
          EtRiseIn(
            delay: AppMotion.panelStep * (i + 2),
            child: SizedBox(
              // Dans la frise qui défile, rien ne borne la largeur : le
              // groupe porte la sienne.
              width: fits
                  ? null
                  : g.cases.length * (cell + AppDimensions.rdFriseCellGap) +
                        2 * AppDimensions.rdFriseInset -
                        AppDimensions.rdFriseCellGap +
                        2,
              child: _Group(group: g, selectedKey: selectedKey, onPick: onPick),
            ),
          ),
      ];
      final last = frise.annee == null
          ? null
          : EtRiseIn(
              delay: AppMotion.panelStep * (groups.length + 2),
              child: SizedBox(width: year, child: _year(context, frise.annee!)),
            );
      final row = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: fits ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final (i, g) in groups.indexed) ...[
              if (i > 0) const SizedBox(width: AppDimensions.rdFriseGap),
              if (fits)
                Expanded(flex: frise.groupes[i].cases.length, child: g)
              else
                g,
            ],
            if (last != null) ...[
              const SizedBox(width: AppDimensions.rdFriseGap),
              last,
            ],
          ],
        ),
      );
      return fits
          ? row
          : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
    },
  );

  Widget _year(BuildContext context, ResultsFriseYear year) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsHeroTray(
      child: ResultsHeroCell(
        code: l10n.rdYear,
        value: year.moyenne,
        semanticsLabel: l10n.rdFriseValue(
          l10n.rdYear,
          ResultsFormat.whole(year.moyenne),
          ResultsFormat.statut(l10n, year.statut),
        ),
        selected: year.cibleKey == selectedKey,
        onTap: year.selectionnable ? () => onPick(year.cibleKey) : null,
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final ResultsFriseGroup group;
  final String? selectedKey;
  final ValueChanged<String> onPick;

  const _Group({
    required this.group,
    required this.selectedKey,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final key = group.cibleKey;
    final selected = key != null && key == selectedKey;
    final cells = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in group.cases.indexed) ...[
          if (i > 0) const SizedBox(width: AppDimensions.rdFriseCellGap),
          Expanded(child: _cell(context, c)),
        ],
      ],
    );
    return ResultsHeroTray(
      selected: selected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (group.libelle != null)
            _head(
              context,
              selected,
              group.selectionnable && key != null ? () => onPick(key) : null,
            ),
          Expanded(child: cells),
        ],
      ),
    );
  }

  Widget _head(BuildContext context, bool selected, VoidCallback? onTap) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      fontWeight: FontWeight.w600,
      color: selected ? AppColors.orDoux : AppColors.kubaBannerOnMuted,
    );
    final value = group.moyenne == null
        ? '—'
        : '${ResultsFormat.whole(group.moyenne)} %';
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      label: l10n.rdFriseValue(
        group.libelle!,
        ResultsFormat.whole(group.moyenne),
        group.statut == null
            ? ''
            : ResultsFormat.groupStatut(l10n, group.statut!),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.rdFriseCellRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.rdFriseHead,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    group.libelle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(value, style: style.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, ResultsFriseCase c) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsHeroCell(
      code: c.code,
      value: c.moyenne,
      icon: ResultsFormat.statutIcon(c.statut),
      iconInk: c.statut == ResultsStatut.enCours
          ? AppColors.orDoux
          : AppColors.kubaBannerOnMuted,
      upcoming: c.statut == ResultsStatut.aVenir,
      selected: c.cibleKey == selectedKey,
      semanticsLabel: l10n.rdFriseValue(
        c.libelle,
        ResultsFormat.whole(c.moyenne),
        ResultsFormat.statut(l10n, c.statut),
      ),
      onTap: c.selectionnable ? () => onPick(c.cibleKey) : null,
    );
  }
}
