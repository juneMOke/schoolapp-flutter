import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_step_card.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pour quelle période ? » : une rangée par trimestre, puis l'année.
class DocumentsPeriodStep extends StatelessWidget {
  final DocumentsChoices choices;
  final ResultDocumentChoice choice;
  final ValueChanged<String> onPick;

  const DocumentsPeriodStep({
    super.key,
    required this.choices,
    required this.choice,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final frises = choices.frisesOf(choice);
    final kind = choice.kind;
    return DocumentsStepCard(
      number: 3,
      title: l10n.docStepWhen(ResultsUnitScope.of(context)),
      note: switch (kind) {
        ResultDocumentKind.fiche => l10n.docWhenFiche(
          ResultsUnitScope.of(context),
        ),
        ResultDocumentKind.evolution => l10n.docWhenEvolution(
          ResultsUnitScope.of(context),
        ),
        _ => l10n.docWhenNote,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Au doigt, la cible déborde déjà la pastille : l'écart est dedans.
        spacing: math.max(
          0,
          AppDimensions.docCellGap -
              pointerTarget(context, AppDimensions.docPeriodHeight) +
              AppDimensions.docPeriodHeight,
        ),
        children: [
          // À rythmes mêlés, des prix n'ont que l'année : une seule pastille.
          if (choices.yearOnly(choice))
            ?_year(l10n, frises.first, AppDimensions.docPeriodTerm)
          else
            for (final f in frises) ...[
              if (frises.length > 1)
                Text(
                  f.cycles.map((c) => c.libelle).join(' · '),
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (kind.asksPeriod) ..._rows(context, l10n, f) else _open(f),
            ],
        ],
      ),
    );
  }

  /// La fiche d'évolution : les périodes déjà ouvertes, à lire seulement.
  Widget _open(ResultsFrise f) => Wrap(
    spacing: AppDimensions.rdFriseCellGap,
    runSpacing: AppDimensions.rdFriseCellGap,
    children: [
      for (final c in f.cases)
        if (c.selectionnable)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.tight,
            ),
            decoration: const BoxDecoration(
              color: AppColors.rdEye,
              borderRadius: AppRadius.brPill,
            ),
            child: Text(
              c.code,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.bleuArdoise,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
    ],
  );

  List<Widget> _rows(
    BuildContext context,
    AppLocalizations l10n,
    ResultsFrise f,
  ) {
    final term = ResultsHeroFrame.isNarrow(context)
        ? AppDimensions.docPeriodTermCompact
        : AppDimensions.docPeriodTerm;
    Widget line(List<Widget> children) => Wrap(
      spacing: AppDimensions.rdFriseCellGap,
      runSpacing: AppDimensions.rdFriseCellGap,
      children: children,
    );
    return [
      for (final g in f.groupes)
        line([
          if (g.libelle != null)
            _pill(
              l10n,
              label: g.libelle!,
              cibleKey: g.cibleKey,
              statut: g.statut ?? ResultsStatut.unknown,
              enabled: g.selectionnable && g.cibleKey != null,
              width: term,
            ),
          for (final c in g.cases)
            _pill(
              l10n,
              label: c.code,
              cibleKey: c.cibleKey,
              statut: c.statut,
              enabled: c.selectionnable,
              width: AppDimensions.docPeriodCell,
            ),
        ]),
      ?_year(l10n, f, term),
    ];
  }

  Widget? _year(AppLocalizations l10n, ResultsFrise f, double width) {
    final year = f.annee;
    if (!choice.kind.offersYear || year == null) return null;
    return _pill(
      l10n,
      label: l10n.rdYear,
      cibleKey: year.cibleKey,
      statut: year.statut,
      enabled: year.selectionnable,
      width: width,
    );
  }

  Widget _pill(
    AppLocalizations l10n, {
    required String label,
    required String? cibleKey,
    required ResultsStatut statut,
    required bool enabled,
    required double width,
  }) => DocumentsPeriodPill(
    label: label,
    closed: statut.isClosed,
    enabled: enabled,
    selected: cibleKey != null && cibleKey == choice.cibleKey,
    statusLabel: ResultsFormat.statut(l10n, statut),
    minWidth: width,
    onTap: () => onPick(cibleKey!),
  );
}

/// Une étape : cadenas si elle est close, horloge si elle court, grisée si
/// elle est à venir. Choisie, elle surgit.
class DocumentsPeriodPill extends StatelessWidget {
  final String label;
  final bool closed;
  final bool enabled;
  final bool selected;
  final String statusLabel;
  final double minWidth;
  final VoidCallback onTap;

  const DocumentsPeriodPill({
    super.key,
    required this.label,
    required this.closed,
    required this.enabled,
    required this.selected,
    required this.statusLabel,
    required this.minWidth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = !enabled
        ? AppColors.rdNeutral
        : selected
        ? AppColors.surfaceRaised
        : AppColors.bleuProfond;
    final pill = Ink(
      height:
          AppDimensions.docPeriodHeight *
          MediaQuery.textScalerOf(context).scale(1),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.bleuProfond
            : enabled
            ? AppColors.surfaceRaised
            : AppColors.rdSheet,
        borderRadius: AppRadius.brPill,
        border: Border.all(
          color: selected
              ? AppColors.bleuProfond
              : enabled
              ? AppColors.rdSelectBorder
              : AppColors.docCardLine,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (enabled) ...[
            Icon(
              closed ? Icons.lock_outline_rounded : Icons.schedule_rounded,
              size: AppDimensions.rdStateIcon,
              color: closed && !selected ? AppColors.rdReady : AppColors.orDoux,
            ),
            const SizedBox(width: AppSpacing.tight),
          ],
          Text(
            label,
            style: AppTypography.resultsBannerControl.copyWith(color: ink),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$label, $statusLabel',
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: AppRadius.brPill,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: minWidth,
              minHeight: pointerTarget(context, AppDimensions.docPeriodHeight),
            ),
            child: IntrinsicWidth(
              child: Center(
                heightFactor: 1,
                child: SizedBox(
                  width: double.infinity,
                  child: selected
                      ? ResultsPop(key: ValueKey(label), child: pill)
                      : pill,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
