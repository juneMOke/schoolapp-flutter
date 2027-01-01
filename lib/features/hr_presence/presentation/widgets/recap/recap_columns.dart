import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les colonnes du tableau : l'argent seulement pour qui lit la paie, les
/// heures sinon. L'en-tête, les lignes et le total suivent les mêmes parts.
class RecapColumns extends StatelessWidget {
  final Widget agent;
  final Widget presence;
  final Widget absences;

  /// Salaire prévu, retenue, à payer — ou les seules heures.
  final List<Widget> figures;
  final Widget? eye;

  /// La marge de l'en-tête, des lignes et du total : le liseré d'une ligne y
  /// tient, pour que les colonnes tombent les unes sous les autres.
  static const padding = EdgeInsetsDirectional.only(
    start: AppDimensions.hrPresRecapEdge + AppSpacing.md,
    end: AppSpacing.md,
  );

  const RecapColumns({
    super.key,
    required this.agent,
    required this.presence,
    required this.absences,
    required this.figures,
    this.eye,
  });

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.md,
    children: [
      Expanded(flex: 30, child: agent),
      Expanded(flex: 13, child: presence),
      Expanded(flex: 16, child: absences),
      for (final figure in figures)
        Expanded(
          flex: 13,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: figure,
          ),
        ),
      SizedBox(width: AppDimensions.minTouchTarget, child: eye),
    ],
  );
}

class RecapTableHeader extends StatelessWidget {
  final bool money;

  /// Pendant la lecture : l'en-tête crème des lignes fantômes.
  final bool waiting;

  const RecapTableHeader({
    super.key,
    required this.money,
    this.waiting = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget title(String text, {TextAlign? align}) => Text(
      text.toUpperCase(),
      textAlign: align,
      style: AppTypography.labelSmall.copyWith(
        color: waiting ? AppColors.textMutedAa : AppColors.textOnDark,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      color: waiting ? AppColors.papier : AppColors.terreCuite,
      padding: RecapColumns.padding.add(
        const EdgeInsets.symmetric(vertical: AppSpacing.md),
      ),
      child: RecapColumns(
        agent: title(l10n.hrPresRecapColAgent),
        presence: title(l10n.hrPresRecapColPresence),
        absences: title(l10n.hrPresRecapColAbsence),
        figures: [
          if (money) ...[
            title(l10n.hrPresRecapColPlanned, align: TextAlign.end),
            title(l10n.hrPresRecapColDeduction, align: TextAlign.end),
            title(l10n.hrPresRecapToPay, align: TextAlign.end),
          ] else
            title(l10n.hrPresRecapColHours, align: TextAlign.end),
        ],
      ),
    );
  }
}
