import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Filtre « Arriérés {année N-1} » de la Réinscription (R22), sous la carte
/// de recherche bi-mode : un filtre de résultat, pas un troisième mode.
///
/// « Avec arriérés » seul suffit à lancer la liste : sans recherche en cours,
/// il ouvre toute la cohorte N-1 puis la filtre — c'est la base des relances
/// de début d'année.
class ReRegistrationArrearsFilter extends StatelessWidget {
  /// Nom de l'année N-1 (« 2025-2026 »), s'il est connu.
  final String? previousYearName;

  const ReRegistrationArrearsFilter({super.key, this.previousYearName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = context.select(
      (EnrollmentLocalListBloc b) => b.state.arrearsFilter,
    );
    final year = previousYearName?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          SizedBox(
            width: AppDimensions.enrollmentArrearsFilterWidth,
            child: EteeloSelectInput<ArrearsFilter>(
              label: year.isEmpty
                  ? l10n.arrearsFilterLabelNoYear
                  : l10n.arrearsFilterLabel(year),
              value: value,
              items: [
                EteeloSelectItem(
                  value: ArrearsFilter.all,
                  label: l10n.arrearsFilterAll,
                ),
                EteeloSelectItem(
                  value: ArrearsFilter.withArrears,
                  label: l10n.arrearsFilterWith,
                ),
                EteeloSelectItem(
                  value: ArrearsFilter.upToDate,
                  label: l10n.arrearsFilterUpToDate,
                ),
              ],
              onChanged: (picked) => _onChanged(context, picked),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.arrearsFilterHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onChanged(BuildContext context, ArrearsFilter? picked) {
    final filter = picked ?? ArrearsFilter.all;
    final bloc = context.read<EnrollmentLocalListBloc>();
    bloc.add(LocalListArrearsFilterChanged(filter));
    // Aucune recherche en cours : « Avec arriérés » / « À jour » ouvre toute
    // la cohorte, que le filtre restreint aussitôt.
    final searched =
        bloc.state.summariesQueryType ==
        EnrollmentSummaryQueryType.byAcademicInfo;
    if (filter != ArrearsFilter.all && !searched) {
      bloc.add(
        const LocalListByAcademicInfoRequested(
          firstName: '',
          lastName: '',
          surname: '',
          schoolLevelGroupId: '',
          schoolLevelId: '',
        ),
      );
    }
  }
}
