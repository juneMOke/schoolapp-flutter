import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_rules.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Matricule, période d'inscription » : le lien qui déplie Matricule et
/// Inscrits, avec un compteur quand l'un d'eux est actif et replié.
class FirstEnrollmentMoreCriteria extends StatelessWidget {
  final FirstEnrollmentQuery query;
  final TextEditingController matricule;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback onSubmit;

  const FirstEnrollmentMoreCriteria({
    super.key,
    required this.query,
    required this.matricule,
    required this.open,
    required this.onToggle,
    required this.onQuery,
    required this.onSubmit,
  });

  int get _active =>
      (query.matricule.isNotEmpty ? 1 : 0) +
      (query.period != EnrolledPeriod.year ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTextStyles.bodyStrong.copyWith(
      color: AppColors.bleuProfond,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onToggle,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              // Le chevron s'aligne sur le bord des champs (maquette).
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            ),
            icon: AnimatedRotation(
              turns: open ? 0.25 : 0,
              duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
              child: const Icon(
                Icons.chevron_right,
                color: AppColors.bleuProfond,
              ),
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    open ? l10n.feLessCriteria : l10n.feMoreCriteria,
                    style: style,
                  ),
                ),
                if (!open && _active > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Badge(
                    label: Text('$_active'),
                    backgroundColor: AppColors.terreCuite,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (open)
          WizardFieldsGrid(
            maxColumns: 2,
            fields: [
              WizardGridField(
                EteeloTextInput(
                  controller: matricule,
                  label: l10n.feMatricule,
                  placeholder: l10n.feMatriculeExample,
                  capitalization: EteeloTextCapitalization.upper,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => onSubmit(),
                  // Un matricule complet part tout de suite (R7, A4).
                  onChanged: (text) {
                    if (FirstEnrollmentRules.isCompleteMatricule(text)) {
                      onSubmit();
                    }
                  },
                ),
              ),
              WizardGridField(
                EteeloSelectInput<EnrolledPeriod>(
                  label: l10n.feEnrolled,
                  value: query.period,
                  searchable: false,
                  items: [
                    for (final p in EnrolledPeriod.values)
                      EteeloSelectItem(
                        value: p,
                        label: FirstEnrollmentListLook.periodLabel(p, l10n),
                      ),
                  ],
                  onChanged: (p) {
                    if (p != null) onQuery(query.copyWith(period: p));
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }
}
