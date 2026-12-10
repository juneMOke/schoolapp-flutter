import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_frise_cell.dart';
import 'package:school_app_flutter/core/components/results/results_frise_view.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise des étapes (spec §4.8, extension de celle du tableau de bord) :
/// le % saisi à la place de la moyenne, l'examen sur le sable, les étapes à
/// venir en pointillés. Toucher une case choisit l'étape (I3) ; toucher un
/// trimestre, sa première étape ouverte et incomplète (I2).
class CoteStepFrise extends StatelessWidget {
  final CoteClasse classe;
  final CoteStepBoard board;
  final String selectedId;
  final ValueChanged<String> onPick;

  const CoteStepFrise({
    super.key,
    required this.classe,
    required this.board,
    required this.selectedId,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final flat = classe.unite.parEtape;
    final groups = flat
        ? [
            ResultsFriseGroupData(
              trailing: '',
              cells: [for (final s in board.steps) _cell(l10n, s)],
            ),
          ]
        : [
            for (final g in board.groups)
              ResultsFriseGroupData(
                key: g.periode.id,
                pickable: g.defaultStep != null,
                title: CoteLabels.groupLibelle(l10n, g.periode),
                trailing: l10n.coteStepSaisi(
                  CoteStepLabels.percent(g.progress),
                ),
                trailingMuted: true,
                cells: [for (final s in g.steps) _cell(l10n, s)],
              ),
          ];
    return ResultsFriseView(
      groups: groups,
      selectedKey: selectedId,
      flat: flat,
      dashedUpcoming: true,
      cellMinWidth: AppDimensions.coteFriseCellMinWidth,
      onPick: (key) {
        final step = board.stepOf(key);
        if (step != null) return onPick(step.id);
        final group = board.groups
            .where((g) => g.periode.id == key)
            .firstOrNull;
        final target = group?.defaultStep;
        if (target != null) onPick(target.id);
      },
    );
  }

  ResultsFriseCellData _cell(AppLocalizations l10n, CoteStep s) {
    final status = CoteStepLabels.stepLook(l10n, s.status);
    return ResultsFriseCellData(
      key: s.id,
      code: CoteStepLabels.code(l10n, classe, s),
      semanticsLabel:
          '${CoteStepLabels.long(l10n, classe, s)}, ${status.label}, '
          '${CoteStepLabels.saisi(l10n, s)}',
      value: s.progress * 100,
      format: (v) => '${v.round()}%',
      gauge: s.progress * 100,
      gaugeColor: AppColors.warning,
      footer: status.label,
      icon: CoteStepLabels.icon(s.status),
      iconInk: CoteStepLabels.ink(s.status),
      upcoming: s.status == CoteStepStatus.upcoming,
      sand: s.isExam,
      pickable: s.selectable,
    );
  }
}
