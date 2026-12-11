import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_rank_badge.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les lignes de la liste (spec B13) : tableau complet au poste, sans le
/// numéro sur tablette, cartes au téléphone. Cascade à l'arrivée.
class BulletinsTable extends StatelessWidget {
  final List<BulletinRow> rows;
  final Set<String> selected;
  final int? seuil;

  /// L'en-tête de la colonne du pourcentage : le code de l'étape (« P4 »).
  final String percentLabel;
  final ValueChanged<String> onToggle;
  final VoidCallback onToggleAll;
  final ValueChanged<BulletinRow> onOpen;
  final Object? replayKey;

  const BulletinsTable({
    super.key,
    required this.rows,
    required this.selected,
    required this.seuil,
    required this.percentLabel,
    required this.onToggle,
    required this.onToggleAll,
    required this.onOpen,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < AppBreakpoints.classResultsCardsMax) {
          return Column(
            children: [
              for (final (i, row) in rows.indexed)
                ResultsCascade(
                  index: i,
                  replayKey: replayKey,
                  child: _Card(
                    row: row,
                    seuil: seuil,
                    selected: selected.contains(row.key),
                    onToggle: () => onToggle(row.key),
                    onOpen: () => onOpen(row),
                  ),
                ),
            ],
          );
        }
        final full = width >= AppBreakpoints.classResultsFullMin;
        final table = Column(
          children: [
            _Header(
              full: full,
              percentLabel: percentLabel,
              all:
                  rows.isNotEmpty &&
                  rows.every((r) => selected.contains(r.key)),
              some: rows.any((r) => selected.contains(r.key)),
              onToggleAll: onToggleAll,
            ),
            for (final (i, row) in rows.indexed)
              ResultsCascade(
                index: i,
                replayKey: replayKey,
                child: _Line(
                  row: row,
                  full: full,
                  seuil: seuil,
                  selected: selected.contains(row.key),
                  onToggle: () => onToggle(row.key),
                  onOpen: () => onOpen(row),
                ),
              ),
          ],
        );
        // Le tableau encadré, en-tête teinté (maquette).
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: table,
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final bool full;
  final String percentLabel;
  final bool all;
  final bool some;
  final VoidCallback onToggleAll;

  const _Header({
    required this.full,
    required this.percentLabel,
    required this.all,
    required this.some,
    required this.onToggleAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTextStyles.tableHeader.copyWith(
      color: AppColors.textMuted,
    );
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      decoration: const BoxDecoration(
        color: AppColors.rtbGroupSurface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.bulletinsColCheck,
            child: Checkbox(
              tristate: true,
              value: all ? true : (some ? null : false),
              onChanged: (_) => onToggleAll(),
              semanticLabel: l10n.bulletinsSelectAll,
            ),
          ),
          SizedBox(
            width: AppDimensions.bulletinsColPlace,
            child: Text(l10n.bulletinsColPlace.toUpperCase(), style: style),
          ),
          Expanded(
            child: Text(l10n.bulletinsColStudent.toUpperCase(), style: style),
          ),
          SizedBox(
            width: AppDimensions.bulletinsColPercent,
            child: Text(percentLabel, style: style, textAlign: TextAlign.end),
          ),
          const SizedBox(width: AppDimensions.spacingL),
          if (full)
            SizedBox(
              width: AppDimensions.bulletinsColNumber,
              child: Text(l10n.bulletinsColNumber.toUpperCase(), style: style),
            ),
          SizedBox(
            width: AppDimensions.bulletinsColRemise,
            child: Text(l10n.bulletinsColState.toUpperCase(), style: style),
          ),
          const SizedBox(width: AppDimensions.bulletinsColAction),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final BulletinRow row;
  final bool full;
  final int? seuil;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const _Line({
    required this.row,
    required this.full,
    required this.seuil,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsHover(
      builder: (context, hover) => AnimatedContainer(
        duration: AppMotion.fast,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.bulletinsRowMinHeight,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.rtbSelectionBand
              : hover
              ? AppColors.rtbHoverWash
              : null,
          border: const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: InkWell(
          onTap: onOpen,
          child: Row(
            children: [
              SizedBox(
                width: AppDimensions.bulletinsColCheck,
                child: Checkbox(
                  value: selected,
                  onChanged: (_) => onToggle(),
                  semanticLabel: l10n.bulletinsSelectStudent(row.nom),
                ),
              ),
              SizedBox(
                width: AppDimensions.bulletinsColPlace,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ResultsRankBadge(place: row.place),
                ),
              ),
              Expanded(child: BulletinsStudentCell(row: row)),
              SizedBox(
                width: AppDimensions.bulletinsColPercent,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: BulletinsPercentText(row: row, seuil: seuil),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingL),
              if (full)
                SizedBox(
                  width: AppDimensions.bulletinsColNumber,
                  child: BulletinsNumberText(row: row),
                ),
              SizedBox(
                width: AppDimensions.bulletinsColRemise,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BulletinsStatePill(row: row),
                ),
              ),
              SizedBox(
                width: AppDimensions.bulletinsColAction,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: EteeloButton.secondary(
                    label: l10n.bulletinsOpenBulletin,
                    icon: Icons.description_outlined,
                    size: EteeloButtonSize.compact,
                    fullWidth: false,
                    onPressed: onOpen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final BulletinRow row;
  final int? seuil;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const _Card({
    required this.row,
    required this.seuil,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      decoration: BoxDecoration(
        color: selected ? AppColors.rtbSelectionBand : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  onChanged: (_) => onToggle(),
                  semanticLabel: l10n.bulletinsSelectStudent(row.nom),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ResultsRankBadge(place: row.place),
                          const SizedBox(width: AppDimensions.spacingS),
                          Expanded(
                            child: BulletinsStudentCell(row: row, nameLines: 2),
                          ),
                          const SizedBox(width: AppDimensions.spacingS),
                          BulletinsPercentText(row: row, seuil: seuil),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingS),
                      Wrap(
                        spacing: AppDimensions.spacingS,
                        runSpacing: AppDimensions.spacingXS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          BulletinsStatePill(row: row),
                          if (row.scelle) BulletinsNumberText(row: row),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
