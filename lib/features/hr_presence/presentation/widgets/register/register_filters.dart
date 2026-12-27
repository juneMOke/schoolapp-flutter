import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres du registre : le statut (en liste seulement, la file **est** le
/// statut), la catégorie, l'affichage et la recherche.
class RegisterFilters extends StatelessWidget {
  final StaffAttendanceState state;
  final double width;

  const RegisterFilters({super.key, required this.state, required this.width});

  bool get _list => state.viewMode == CollectionViewMode.list;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<StaffAttendanceCubit>();
    final wide = width >= AppBreakpoints.sideBySideMin;
    final search = DebouncedSearchField(
      label: l10n.staffAttendanceSearchLabel,
      hint: l10n.staffAttendanceSearchLabel,
      query: state.dayQuery.text,
      onChanged: cubit.setDayText,
      hideLabel: true,
      clearLabel: l10n.selectSearchClear,
    );
    final filters = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [if (_list) _status(l10n, cubit), _category(l10n, cubit)],
    );
    final trailing = [
      _view(l10n, cubit),
      if (wide)
        SizedBox(width: AppDimensions.hrPresRegSearchWidth, child: search)
      else
        search,
    ];
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          filters,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: trailing.first,
          ),
          trailing.last,
        ],
      );
    }
    final tools = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: trailing,
    );
    // En liste, le statut s'ajoute à la catégorie : les outils passent dessous,
    // toujours à droite.
    if (_list) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          filters,
          Align(alignment: AlignmentDirectional.centerEnd, child: tools),
        ],
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [filters, tools],
    );
  }

  Widget _status(AppLocalizations l10n, StaffAttendanceCubit cubit) {
    final register = state.register;
    // Pas de nombre avant la première lecture : « 0 » serait faux.
    final known = state.load == StaffAttendanceLoad.ready;
    return HrSegments<PresenceStatus?>(
      semanticsLabel: l10n.hrPresRegStatusA11y,
      selected: state.dayQuery.status,
      onSelected: cubit.setDayStatus,
      options: [
        (
          value: null,
          label: l10n.presenceMarkFilterAll,
          dot: null,
          count: known ? register.all.length : null,
        ),
        for (final status in PresenceStatus.values)
          (
            value: status,
            label: PresenceLabels.filter(l10n, status),
            dot: PresenceTone.of(status).color,
            count: known ? register.count(status) : null,
          ),
      ],
    );
  }

  Widget _category(AppLocalizations l10n, StaffAttendanceCubit cubit) =>
      HrSegments<StaffCategory?>(
        semanticsLabel: l10n.hrCategoryFilterLabel,
        selected: state.dayQuery.category,
        onSelected: cubit.setDayCategory,
        options: [
          (value: null, label: l10n.hrFileCategoryAll, dot: null, count: null),
          (
            value: StaffCategory.teacher,
            label: StaffLabels.category(l10n, StaffCategory.teacher),
            dot: AppColors.hrCategoryTeacher,
            count: null,
          ),
          (
            value: StaffCategory.administrative,
            label: StaffLabels.category(l10n, StaffCategory.administrative),
            dot: AppColors.hrCategoryAdministrative,
            count: null,
          ),
          (
            value: StaffCategory.support,
            label: StaffLabels.category(l10n, StaffCategory.support),
            dot: AppColors.hrCategorySupport,
            count: null,
          ),
        ],
      );

  Widget _view(AppLocalizations l10n, StaffAttendanceCubit cubit) =>
      HrSegments<CollectionViewMode>(
        semanticsLabel: l10n.hrPresRegViewA11y,
        selected: state.viewMode,
        onSelected: cubit.setViewMode,
        options: [
          (
            value: CollectionViewMode.grid,
            label: l10n.hrPresRegViewArrivals,
            dot: null,
            count: null,
          ),
          (
            value: CollectionViewMode.list,
            label: l10n.hrPresRegViewList,
            dot: null,
            count: null,
          ),
        ],
      );
}
