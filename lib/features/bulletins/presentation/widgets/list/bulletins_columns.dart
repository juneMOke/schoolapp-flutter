import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les colonnes du tableau, les mêmes pour l'en-tête et les lignes : elles
/// suivent la taille du texte.
class BulletinsColumns {
  final double scale;
  final bool number;

  const BulletinsColumns._(this.scale, this.number);

  factory BulletinsColumns.of(BuildContext context, {required bool number}) =>
      BulletinsColumns._(MediaQuery.textScalerOf(context).scale(1), number);

  Widget row({
    required Widget check,
    required Widget place,
    required Widget student,
    required Widget percent,
    required Widget number,
    required Widget state,
    required Widget detail,
  }) {
    const gap = SizedBox(width: AppDimensions.rdFriseGap);
    Widget sized(double width, Widget child) =>
        SizedBox(width: width * scale, child: child);
    return Row(
      children: [
        // La case prend aussi la marge : une cible assez large au doigt.
        SizedBox(
          width:
              AppDimensions.buCheckBox +
              AppDimensions.rdTilePad +
              AppDimensions.rdFriseGap,
          child: check,
        ),
        sized(AppDimensions.buPlace, place),
        gap,
        Expanded(flex: 3, child: student),
        gap,
        sized(AppDimensions.buPercent, percent),
        gap,
        if (this.number) ...[sized(AppDimensions.buNumber, number), gap],
        Expanded(flex: 2, child: state),
        gap,
        detail,
        const SizedBox(width: AppDimensions.rdTilePad),
      ],
    );
  }
}

/// L'en-tête du tableau : « Tout sélectionner » et les titres.
class BulletinsHeadLine extends StatelessWidget {
  /// `null` : une partie des lignes est cochée.
  final bool? all;
  final bool number;
  final bool sealed;

  /// Le code de l'étape, au-dessus du pourcentage (« P4 »).
  final String percentLabel;
  final VoidCallback onToggleAll;

  const BulletinsHeadLine({
    super.key,
    required this.all,
    required this.number,
    required this.sealed,
    required this.percentLabel,
    required this.onToggleAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Text label(String text, [TextAlign? align]) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: AppTypography.rdMicro.copyWith(
        fontSize: AppTypography.labelMedium.fontSize,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
    return ColoredBox(
      color: AppColors.bulHelpSurface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.buHead),
        child: BulletinsColumns.of(context, number: number).row(
          check: SizedBox(
            height: pointerTarget(context, AppDimensions.buHead),
            child: BulletinCheck(
              value: all,
              label: l10n.bulletinsSelectAll,
              onTap: onToggleAll,
            ),
          ),
          place: label(l10n.bulletinsColPlace),
          student: label(l10n.bulletinsColStudent),
          percent: label(percentLabel, TextAlign.end),
          number: label(l10n.bulletinsColNumber),
          state: label(
            sealed ? l10n.bulletinsColState : l10n.bulletinsColStatus,
          ),
          detail: label(l10n.bulletinsColDetail, TextAlign.end),
        ),
      ),
    );
  }
}
