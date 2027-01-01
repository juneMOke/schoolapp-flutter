import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_eleve_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Abs · Disp » (R6) ; un second appui l'enlève. [long] : « Absent »,
/// « Dispensé », pour un élève à la fois.
class CoteStatutButtons extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteEleve eleve;
  final bool long;

  const CoteStatutButtons({
    super.key,
    required this.data,
    required this.eleve,
    this.long = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          context,
          CoteStatut.absent,
          long ? l10n.coteRowAbsent : l10n.coteButtonAbsent,
          l10n.coteRowAbsent,
        ),
        SizedBox(width: long ? AppSpacing.sm : AppSpacing.xs),
        _button(
          context,
          CoteStatut.dispense,
          long ? l10n.coteRowExempt : l10n.coteButtonExempt,
          l10n.coteRowExempt,
        ),
      ],
    );
  }

  Widget _button(
    BuildContext context,
    CoteStatut statut,
    String label,
    String full,
  ) {
    final on = data.hasStatut(eleve, statut);
    final radius = BorderRadius.circular(AppDimensions.coteListItemRadius);
    final height = long
        ? AppDimensions.coteStatutLong
        : AppDimensions.coteStatutHeight;
    final target = pointerTarget(context, height);
    final drawn = long ? height : target;
    return Semantics(
      button: true,
      toggled: on,
      label: '$full, ${eleve.displayName}',
      excludeSemantics: true,
      onTap: () => _toggle(context, statut),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          // Le clavier a ses touches A et D : Tab va de case en case.
          canRequestFocus: false,
          onTap: () => _toggle(context, statut),
          // Un élève à la fois : le bouton dessiné est plus fin que sa cible.
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: (target - drawn) / 2),
            child: Ink(
              decoration: BoxDecoration(
                color: on ? AppColors.textSecondary : AppColors.surfaceRaised,
                borderRadius: radius,
                border: Border.all(
                  color: on ? AppColors.textSecondary : AppColors.border,
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: pointerTarget(
                    context,
                    AppDimensions.coteStatutWidth,
                  ),
                  minHeight: drawn,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: long ? AppSpacing.md : AppSpacing.xs,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      label,
                      style: AppTypography.labelMedium.copyWith(
                        color: on
                            ? AppColors.textOnDark
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggle(BuildContext context, CoteStatut statut) {
    final bloc = context.read<CoteSaisieBloc>();
    for (final key in data.statutTargets(eleve, statut)) {
      bloc.add(CoteStatutToggled(key, statut));
    }
  }
}
