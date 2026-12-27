import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Contrat, retenue, recherche.
class RecapFilters extends StatelessWidget {
  final HrPresenceRecapState state;
  final double width;

  const RecapFilters({super.key, required this.state, required this.width});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceRecapCubit>();
    final contract = _contract(l10n, cubit);
    // Seulement là où une retenue peut exister.
    final deduction = state.recap?.showsDeduction ?? false
        ? _deduction(l10n, cubit)
        : null;
    final search = DebouncedSearchField(
      label: l10n.hrPresRecapSearch,
      hint: l10n.hrPresRecapSearch,
      query: state.text,
      onChanged: cubit.setText,
      hideLabel: true,
      clearLabel: l10n.selectSearchClear,
    );
    if (width < AppBreakpoints.dataTableCardsMax) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: contract),
          if (deduction != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: deduction,
            ),
          search,
        ],
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        contract,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ?deduction,
            SizedBox(width: AppDimensions.hrPresRecapSearch, child: search),
          ],
        ),
      ],
    );
  }

  Widget _contract(AppLocalizations l10n, HrPresenceRecapCubit cubit) {
    final counts = state.contractCounts;
    return HrSegments<StaffContractFilter?>(
      semanticsLabel: l10n.hrPresRecapContract,
      selected: state.contract,
      onSelected: cubit.applyContract,
      options: [
        (
          value: null,
          label: l10n.presenceMarkFilterAll,
          dot: null,
          count: state.searchedCount,
        ),
        for (final filter in StaffContractFilter.values)
          // « Sans contrat » n'a sa place que s'il y en a, ou s'il est posé.
          if (filter != StaffContractFilter.none ||
              (counts[filter] ?? 0) > 0 ||
              state.contract == filter)
            (
              value: filter,
              label: switch (filter) {
                StaffContractFilter.permanent =>
                  l10n.hrPresRecapContractPermanent,
                StaffContractFilter.vacataire =>
                  l10n.hrPresRecapContractVacataire,
                StaffContractFilter.conventionne =>
                  l10n.hrPresRecapContractConventionne,
                StaffContractFilter.none => l10n.hrPresRecapContractNone,
              },
              dot: StaffContractTone.ofFilter(filter).color,
              count: counts[filter] ?? 0,
            ),
      ],
    );
  }

  Widget _deduction(AppLocalizations l10n, HrPresenceRecapCubit cubit) =>
      HrSegments<bool>(
        semanticsLabel: l10n.hrPresRecapDeductionFilter,
        selected: state.deductedFilter,
        onSelected: cubit.applyDeducted,
        options: [
          (
            value: false,
            label: l10n.presenceMarkFilterAll,
            dot: null,
            count: null,
          ),
          (
            value: true,
            label: l10n.hrPresenceRecapWithDeduction,
            dot: AppColors.presenceMarkAbsent,
            count: state.deductedCount,
          ),
        ],
      );
}
