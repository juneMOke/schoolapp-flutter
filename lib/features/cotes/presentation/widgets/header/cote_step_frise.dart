import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_frise.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise des étapes de la saisie (R2) : un groupe par trimestre, le % saisi
/// des étapes ouvertes, un cadenas sur les closes, des pointillés à venir.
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
    return ResultsBannerFrise(
      selectedKey: selectedId,
      onPick: onPick,
      groups: classe.unite.parEtape
          ? [
              (
                label: null,
                steps: [for (final s in board.steps) _step(l10n, s)],
              ),
            ]
          : [
              for (final g in board.groups)
                (
                  label: CoteStepLabels.groupCode(l10n, classe, g.periode),
                  steps: [for (final s in g.steps) _step(l10n, s)],
                ),
            ],
    );
  }

  ResultsBannerStep _step(AppLocalizations l10n, CoteStep s) {
    final status = CoteStepLabels.stepLook(l10n, s.status).label;
    final open = s.status == CoteStepStatus.open;
    return ResultsBannerStep(
      key: s.id,
      code: CoteStepLabels.code(l10n, classe, s),
      footer: open
          ? l10n.coteBandPercent(CoteStepLabels.percent(s.progress))
          : status,
      progress: s.progress,
      icon: CoteStepLabels.icon(s.status),
      iconInk: switch (s.status) {
        CoteStepStatus.closed => AppColors.resultsBannerSaved,
        CoteStepStatus.open => AppColors.resultsBannerWarning,
        CoteStepStatus.upcoming => AppColors.kubaBannerOnFaint,
      },
      upcoming: s.status == CoteStepStatus.upcoming,
      pickable: s.selectable,
      semanticsLabel:
          '${CoteStepLabels.long(l10n, classe, s)}, $status, '
          '${CoteStepLabels.saisi(l10n, s)}',
    );
  }
}
