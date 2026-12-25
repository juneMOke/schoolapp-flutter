import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_enter_key.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La légende des cases, et ce que fait Entrée. Trois états sont toujours là ;
/// les autres ne s'expliquent que quand la grille les montre.
class CoteBulletinLegend extends StatelessWidget {
  final List<CoteColumn> columns;
  final List<CoteCours> cours;
  final CoteMove enterMove;
  final VoidCallback onToggleEnter;

  /// Une case de l'élève montre la moyenne des évaluations.
  final bool hasCalculated;

  /// Une cote vient d'être remplacée par une écriture faite ailleurs.
  final bool hasChanged;

  const CoteBulletinLegend({
    super.key,
    required this.columns,
    required this.cours,
    required this.enterMove,
    required this.onToggleEnter,
    this.hasCalculated = false,
    this.hasChanged = false,
  });

  List<Widget> _items(AppLocalizations l10n, String unit) => [
    _Item(
      l10n.coteLegendEmpty,
      surface: AppColors.coteEmptySurface,
      border: AppColors.coteEmptyBorder,
      dashed: true,
    ),
    _Item(
      l10n.coteLegendPeriod(unit),
      surface: AppColors.surfaceRaised,
      border: AppColors.coteCellBorder,
    ),
    if (columns.any((c) => c.isExamen))
      _Item(
        CoteLabels.examLegend(l10n, columns, cours),
        surface: AppColors.coteExamSurface,
        border: AppColors.coteExamBorder,
      ),
    if (hasCalculated)
      _Item(
        l10n.coteLegendCalculated,
        surface: AppColors.surfaceRaised,
        border: AppColors.coteCellBorder,
        dashed: true,
      ),
    if (columns.any((c) => c.kind == CoteColumnKind.etape)) ...[
      _Item(
        l10n.coteLegendEtape,
        surface: AppColors.bleuArdoiseSoft,
        border: AppColors.bleuArdoiseSoft,
      ),
      _Item(
        l10n.coteLegendPartielle,
        surface: AppColors.bleuArdoiseSoft,
        border: AppColors.bleuArdoise,
        dashed: true,
      ),
    ],
    if (columns.any((c) => c.isGroupTotal))
      _Item(
        l10n.coteLegendTotal,
        surface: AppColors.bleuArdoiseSoft,
        border: AppColors.bleuArdoiseSoft,
      ),
    if (hasChanged)
      _Item(
        l10n.coteLegendChanged,
        surface: AppColors.coteChangedSurface,
        border: AppColors.coteChangedBorder,
      ),
    // Souligné comme la note qu'il décrit : le rouge seul ne suffit pas.
    _Item(
      l10n.coteLegendBelowHalf,
      surface: AppColors.error,
      border: AppColors.error,
      underlined: true,
    ),
    _Item(
      l10n.coteLegendHalfOrMore,
      surface: AppColors.vertSavane,
      border: AppColors.vertSavane,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: AppDimensions.coteLegend),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.coteGridEdge,
        vertical: AppSpacing.xs,
      ),
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        color: AppColors.blancCasse,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = _items(l10n, ResultsUnitScope.of(context));
          final key = CoteEnterKey(
            enterMove: enterMove,
            onToggle: onToggleEnter,
          );
          // Étroite : la touche partage le rang du dernier état.
          final narrow = constraints.maxWidth < AppBreakpoints.coteGridPhoneMax;
          final shared = narrow ? items.removeLast() : null;
          final wrap = Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: items,
          );
          if (shared == null) {
            return Row(
              children: [
                Expanded(child: wrap),
                const SizedBox(width: AppSpacing.sm),
                key,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xs),
              wrap,
              // Texte agrandi : la touche passe à la ligne plutôt que de rogner.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [shared, key],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String label;
  final Color surface;
  final Color border;
  final bool dashed;
  final bool underlined;

  const _Item(
    this.label, {
    required this.surface,
    required this.border,
    this.dashed = false,
    this.underlined = false,
  });

  static const _radius = BorderRadius.all(
    Radius.circular(AppDimensions.coteSwatchRadius),
  );

  @override
  Widget build(BuildContext context) {
    final swatch = Container(
      width: AppDimensions.coteLegendSwatch,
      height: AppDimensions.coteLegendSwatch,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: _radius,
        border: dashed ? null : Border.all(color: border),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dashed)
          CustomPaint(
            foregroundPainter: DashedRRectPainter(
              color: border,
              borderRadius: _radius,
              strokeWidth: 1,
              dash: AppDimensions.coteLegendDash,
              gap: AppDimensions.coteLegendDashGap,
            ),
            child: swatch,
          )
        else
          swatch,
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          child: Text(
            label,
            style: AppTypography.coteGridScale.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
              decoration: underlined ? TextDecoration.underline : null,
            ),
          ),
        ),
      ],
    );
  }
}
