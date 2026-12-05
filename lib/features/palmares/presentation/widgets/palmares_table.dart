import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le palmarès d'une classe, dans l'ordre du serveur : classés par place, puis
/// les non classés. L'élève reste à l'écran quand les branches défilent ; sur
/// téléphone, une carte par élève.
class PalmaresTable extends StatelessWidget {
  final Palmares palmares;

  const PalmaresTable({super.key, required this.palmares});

  /// L'élève prend le reste ; la largeur plancher lui garde la sienne.
  List<double?> get _widths => [
    null,
    AppDimensions.palmaresColSex,
    for (final _ in palmares.branches) AppDimensions.palmaresColBranch,
    AppDimensions.palmaresColTotal,
    AppDimensions.palmaresColPercent,
    AppDimensions.palmaresColPlace,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final branches = palmares.branches;
    final widths = _widths;
    final last = widths.length - 1;
    return EteeloColumnTable(
      minWidth:
          widths.fold<double>(0, (sum, w) => sum + (w ?? 0)) +
          AppDimensions.palmaresColStudent +
          2 * AppSpacing.sm,
      widths: widths,
      frozenFirstColumn: true,
      raised: true,
      cardsBelow: AppBreakpoints.dataTableCardsMax,
      endAligned: {for (var i = 2; i <= last; i++) i},
      headers: [
        l10n.palmaresColStudent,
        l10n.palmaresColSex,
        for (final branche in branches) branche.libelleCourt,
        l10n.palmaresColTotal,
        l10n.palmaresColPercent,
        l10n.palmaresColPlace,
      ],
      rowCount: palmares.eleves.length,
      row: (context, index) => _row(l10n, palmares.eleves[index], widths),
    );
  }

  EteeloColumnTableRow _row(
    AppLocalizations l10n,
    PalmaresEleve eleve,
    List<double?> widths,
  ) {
    final figures = EteeloColumnTableRow.figures();
    final muted = EteeloColumnTableRow.figures(color: AppColors.textMuted);
    return EteeloColumnTableRow(
      widths: widths,
      cells: [
        Text(
          PalmaresFormat.name(eleve),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelLarge,
        ),
        Text(_sex(l10n, eleve.genre), style: muted),
        for (final branche in palmares.branches)
          Text(
            PalmaresFormat.score(eleve.totaux[branche.ligneId]),
            textAlign: TextAlign.end,
            style: eleve.totaux[branche.ligneId] == null ? muted : figures,
          ),
        Text(
          PalmaresFormat.score(eleve.total),
          textAlign: TextAlign.end,
          style: EteeloColumnTableRow.figures(strong: true),
        ),
        Text(
          eleve.pourcentage == null
              ? PalmaresFormat.dash
              : l10n.palmaresPercentValue(
                  PalmaresFormat.percent(eleve.pourcentage!),
                ),
          textAlign: TextAlign.end,
          style: EteeloColumnTableRow.figures(
            color: AppColors.bleuProfond,
            strong: true,
          ),
        ),
        Text(
          PalmaresFormat.place(l10n, eleve),
          textAlign: TextAlign.end,
          style: eleve.nonClasse ? muted : figures,
        ),
      ],
    );
  }

  static String _sex(AppLocalizations l10n, ClassroomMemberGender? genre) =>
      switch (genre) {
        ClassroomMemberGender.male => l10n.palmaresSexMale,
        ClassroomMemberGender.female => l10n.palmaresSexFemale,
        _ => PalmaresFormat.dash,
      };
}
