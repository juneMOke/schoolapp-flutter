import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_profile_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres de la liste : recherche, catégorie, le profil choisi dans les
/// tuiles (à retirer d'un appui) et, sous 900, le tri.
class FicheFilters extends StatelessWidget {
  final HrPresenceProfilesState state;
  final bool narrow;

  const FicheFilters({super.key, required this.state, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    final search = DebouncedSearchField(
      query: state.text,
      label: l10n.hrPresFileSearchLabel,
      hint: l10n.hrPresFileSearch,
      hideLabel: true,
      clearLabel: l10n.selectSearchClear,
      delay: Duration.zero,
      onChanged: cubit.setText,
    );
    final categories = HrSegments<StaffCategory?>(
      options: [
        (value: null, label: l10n.hrFileCategoryAll, dot: null, count: null),
        for (final category in StaffCategory.values)
          (
            value: category,
            label: _category(l10n, category),
            dot: _dot(category),
            count: null,
          ),
      ],
      selected: state.category,
      onSelected: cubit.setCategory,
      semanticsLabel: l10n.hrCategoryFilterLabel,
    );
    final profile = state.profile;
    final extras = [
      if (profile != null)
        InputChip(
          label: Text(PresenceLabels.profile(l10n, profile)),
          labelStyle: AppTypography.labelMedium.copyWith(
            color: PresenceProfileTone.of(profile).ink,
          ),
          backgroundColor: PresenceProfileTone.of(profile).soft,
          side: BorderSide(color: PresenceProfileTone.of(profile).border),
          shape: const StadiumBorder(),
          deleteIconColor: PresenceProfileTone.of(profile).ink,
          deleteButtonTooltipMessage: l10n.hrPresFileClearProfile(
            PresenceLabels.profile(l10n, profile),
          ),
          onDeleted: () => cubit.toggleProfile(profile),
          onPressed: () => cubit.toggleProfile(profile),
        ),
      if (narrow) FicheSortPicker(state: state),
    ];
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (box.maxWidth < AppBreakpoints.dataTableCardsMax) ...[
            search,
            Align(alignment: Alignment.centerLeft, child: categories),
          ] else
            Row(
              children: [
                Expanded(child: search),
                const SizedBox(width: AppSpacing.md),
                categories,
              ],
            ),
          if (extras.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: extras,
            ),
        ],
      ),
    );
  }

  String _category(AppLocalizations l10n, StaffCategory category) => !narrow
      ? StaffLabels.category(l10n, category)
      : switch (category) {
          StaffCategory.teacher => l10n.hrPresFileCategoryTeacherShort,
          StaffCategory.administrative =>
            l10n.hrPresFileCategoryAdministrativeShort,
          StaffCategory.support => l10n.hrPresFileCategorySupportShort,
        };

  static Color _dot(StaffCategory category) => switch (category) {
    StaffCategory.teacher => AppColors.hrCategoryTeacher,
    StaffCategory.administrative => AppColors.hrCategoryAdministrative,
    StaffCategory.support => AppColors.hrCategorySupport,
  };
}

/// « Trier par », et le sens : le tableau des grands écrans le fait par ses
/// en-têtes.
class FicheSortPicker extends StatelessWidget {
  final HrPresenceProfilesState state;

  const FicheSortPicker({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SizedBox(
            width: AppDimensions.hrPresFileSortMenu,
            child: EteeloSelectInput<HrProfileSort>(
              label: l10n.hrPresFileSort,
              hideLabel: true,
              density: EteeloSelectDensity.compact,
              searchable: false,
              minWidth: AppDimensions.hrPresFileSortMenu,
              value: state.sort,
              items: [
                for (final sort in HrProfileSort.values)
                  EteeloSelectItem(value: sort, label: _label(l10n, sort)),
              ],
              onChanged: (sort) {
                if (sort != null && sort != state.sort) cubit.sortBy(sort);
              },
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.hrPresFileSortFlip,
          constraints: const BoxConstraints.tightFor(
            width: AppDimensions.minTouchTarget,
            height: AppDimensions.minTouchTarget,
          ),
          icon: Icon(
            state.ascending
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: AppDimensions.finCollectSwapIcon,
          ),
          onPressed: () => cubit.sortBy(state.sort),
        ),
      ],
    );
  }

  static String _label(AppLocalizations l10n, HrProfileSort sort) =>
      switch (sort) {
        HrProfileSort.name => l10n.hrPresFileSortName,
        HrProfileSort.rate => l10n.hrPresFileSortRate,
        HrProfileSort.late => l10n.hrPresFileLate,
        HrProfileSort.absences => l10n.hrPresFileAbsences,
      };
}
