import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/enrollment_dashboard_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_soft_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;

/// À relancer : 10 élèves par page, Excel, « Ouvrir la Réinscription ».
class InsTdbRePendingPanel extends StatelessWidget {
  final EnrollmentReenrollmentState state;
  final bool compact;
  final String? className;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;
  final VoidCallback onExport;
  final VoidCallback onOpenModule;

  const InsTdbRePendingPanel({
    super.key,
    required this.state,
    required this.compact,
    required this.onPage,
    required this.onRetry,
    required this.onExport,
    required this.onOpenModule,
    this.className,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview!;
    final passed = overview.deadlinePassed;
    final page = state.pending;
    final total = page?.totalElements ?? 0;
    final status = passed
        ? l10n.insTdbReNotReenrolledStatus
        : l10n.insTdbRePendingStatus;
    final count = l10n.insTdbRePendingSubtitle(
      total,
      formatCount(total),
      status,
    );
    const tone = AppColors.insOcre;
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        EteeloExportButton.excel(onPressed: total > 0 ? onExport : null),
        InsTdbSoftButton(
          icon: Icons.sync_rounded,
          label: l10n.insTdbReOpenModule,
          onPressed: onOpenModule,
        ),
      ],
    );
    return ResultsPanel(
      icon: Icons.phone_in_talk_outlined,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbRePendingTitle,
      subtitle: className == null
          ? count
          : l10n.insTdbRePendingInClass(count, className!),
      action: compact ? null : actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (compact) ...[actions, const SizedBox(height: AppSpacing.md)],
          _body(context, l10n, overview),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    ReenrollmentOverview overview,
  ) {
    final page = state.pending;
    if (state.pendingFailure case final failure?) {
      return EnrollmentDashboardErrorState(failure: failure, onRetry: onRetry);
    }
    final size = state.pendingQuery?.size ?? 10;
    if (page == null) return EteeloListSkeleton(rowCount: size);
    if (page.rows.isEmpty) {
      return EteeloEmptyResult(
        label: className == null
            ? l10n.insTdbRePendingEmpty
            : l10n.insTdbRePendingEmptyClass,
      );
    }
    final from = page.page * size + 1;
    final to = from + page.rows.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < page.rows.length; i++)
                _PendingLine(
                  row: page.rows[i],
                  year: overview.previousAcademicYearName,
                  passed: overview.deadlinePassed,
                  last: i == page.rows.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloTableFooter(
          range: l10n.insTdbStudentsRange(from, to, page.totalElements),
          currentPage: page.page + 1,
          totalPages: page.totalPages,
          enabled: !state.pendingLoading,
          onPageSelected: (p) => onPage(p - 1),
        ),
      ],
    );
  }
}

class _PendingLine extends StatelessWidget {
  final PendingReenrollmentRow row;
  final String year;
  final bool passed;
  final bool last;

  const _PendingLine({
    required this.row,
    required this.year,
    required this.passed,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = row.previousLevelLabel ?? row.previousClassroomName;
    final line = level == null
        ? null
        : row.targetLevelLabel == null
        ? l10n.insTdbRePendingLineNoTarget(level, year)
        : l10n.insTdbRePendingLine(level, year, row.targetLevelLabel!);
    final ink = passed ? AppColors.error : AppColors.insOcre;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PersonAvatar(
                firstName: row.firstName ?? '',
                lastName: row.lastName,
                personId: row.studentId,
                studentPhotoOf: row.studentId,
                size: AppDimensions.enrollmentDashboardDayAvatarSize,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      PersonNameFormat.full(
                        lastName: row.lastName,
                        surname: row.surname,
                        firstName: row.firstName,
                      ),
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (line != null)
                      Text(
                        line,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMutedAa,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          EteeloTonePill(
            icon: Icons.schedule_rounded,
            label: passed
                ? l10n.insTdbReNotReenrolledPill
                : l10n.insTdbRePendingPill,
            ink: ink,
            soft: DashboardTones.teinte(ink, _toneSoftPercent),
          ),
        ],
      ),
    );
  }
}
