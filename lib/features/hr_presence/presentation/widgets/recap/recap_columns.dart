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

  const RecapTableHeader({super.key, required this.money});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget title(String text, {TextAlign? align}) => Text(
      text.toUpperCase(),
      textAlign: align,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.textOnDark,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      color: AppColors.terreCuite,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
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
