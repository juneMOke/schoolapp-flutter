import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_filters.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_legend.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_list_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_month_cards.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_month_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_year_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte de la liste : son titre, les filtres, le mois ou l'année, le pied
/// et la légende — ou l'état vide qui dit pourquoi elle l'est.
class FicheListCard extends StatelessWidget {
  final HrPresenceProfilesState state;
  final bool narrow;

  const FicheListCard({super.key, required this.state, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    final loading = state.status == HrPresenceProfilesStatus.loading;
    if (state.staff.isEmpty && !loading) {
      return EteeloEmptyResult(
        label: l10n.hrPresFileEmptyTitle,
        description: l10n.hrPresFileEmptyMessage,
        medallionIcon: Icons.groups_outlined,
        fullWidthCard: true,
        minHeight: 0,
      );
    }
    final month = PresenceLabels.month(
      MaterialLocalizations.of(context),
      state.month,
    );
    if (state.isHoliday && !loading) {
      return EteeloEmptyResult(
        label: l10n.presenceMarkHolidayTitle(month),
        description: l10n.hrPresFileHolidayMessage,
        medallionIcon: Icons.beach_access_outlined,
        fullWidthCard: true,
        minHeight: 0,
        primaryAction: state.isCurrentMonth
            ? null
            : KubaButton(
                label: l10n.hrPresFileCurrentMonth,
                icon: Icons.calendar_today_outlined,
                tone: KubaButtonTone.outline,
                height: AppDimensions.minTouchTarget,
                onPressed: cubit.goCurrentMonth,
              ),
      );
    }
    return Container(
      padding: EdgeInsets.all(
        HrWindow.isNarrow(context) ? AppSpacing.md : AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _Head(
            icon: state.yearly
                ? Icons.calendar_today_outlined
                : Icons.groups_outlined,
            title: state.yearly
                ? l10n.hrPresFileYearListTitle
                : l10n.hrPresFileListTitle(month),
            hint: state.yearly
                ? l10n.hrPresFileYearListHint
                : l10n.hrPresFileListHint,
          ),
          FicheFilters(state: state, narrow: narrow),
          if (loading)
            FicheListSkeleton(narrow: narrow)
          else
            ..._rows(context, l10n, cubit),
        ],
      ),
    );
  }

  List<Widget> _rows(
    BuildContext context,
    AppLocalizations l10n,
    HrPresenceProfilesCubit cubit,
  ) {
    final rows = state.visibleRows;
    if (rows.isEmpty) {
      return [
        EteeloEmptyResult(
          label: l10n.hrPresenceStaffEmptyTitle,
          description: l10n.hrPresFileNoMatch,
          fullWidthCard: true,
          minHeight: 0,
          primaryAction: KubaButton(
            label: l10n.hrPresenceStaffShowAll,
            tone: KubaButtonTone.outline,
            height: AppDimensions.minTouchTarget,
            onPressed: cubit.clearFilters,
          ),
        ),
      ];
    }
    final size = state.pageSize;
    final pages = (rows.length / size).ceil();
    // Une relecture peut raccourcir la liste.
    final page = state.page.clamp(1, pages);
    final first = (page - 1) * size;
    final shown = rows.skip(first).take(size).toList();
    return [
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brLg,
          child: Material(
            color: AppColors.surfaceRaised,
            child: state.yearly
                ? FicheYearTable(
                    state: state,
                    rows: shown,
                    narrow: narrow,
                    onOpen: (id, month) => cubit.openAgent(id, month: month),
                  )
                : narrow
                ? FicheMonthCards(
                    state: state,
                    rows: shown,
                    onOpen: cubit.openAgent,
                  )
                : FicheMonthTable(
                    state: state,
                    rows: shown,
                    onOpen: cubit.openAgent,
                  ),
          ),
        ),
      ),
      RegisterListFooter(
        range: l10n.hrDashRange(first + 1, first + shown.length, rows.length),
        size: size,
        page: page,
        pages: pages,
        onSize: cubit.setPageSize,
        onPage: cubit.setPage,
      ),
      const Divider(height: 1, color: AppColors.border),
      FicheLegend(yearly: state.yearly),
    ];
  }
}

class _Head extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;

  const _Head({required this.icon, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: AppDimensions.hrPresFileSquare,
            height: AppDimensions.hrPresFileSquare,
            decoration: BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: AppRadius.brSm,
              border: Border.all(color: AppColors.presenceProfileRegularBorder),
            ),
            child: Icon(
              icon,
              size: AppSpacing.gridGap + AppSpacing.xs,
              color: AppColors.bleuArdoise,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  hint,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.bleuArdoise.withValues(alpha: 0.4),
              AppColors.bleuArdoise.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ],
  );
}
