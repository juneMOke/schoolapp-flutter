import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_month_picker.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/on_dark_ink_well.dart';
import 'package:school_app_flutter/core/widgets/touch_target.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_equation.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_tile.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : le mois, ses jours de classe, puis l'argent du mois en
/// équation — ou, sans droit de paie, les seuls comptes de présence.
class RecapBanner extends StatelessWidget {
  final HrPresenceRecapState state;
  final double width;

  const RecapBanner({super.key, required this.state, required this.width});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recap = state.recap;
    final lock = state.localLock?.syncState;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return HrPresenceBanner(
      title: l10n.hrPresRecapTitle,
      intro: l10n.hrPresRecapIntro,
      width: width,
      ledger: true,
      actions: [
        HrPresenceNetworkPill(
          pending: state.unsynced + (lock == RecordSyncState.pending ? 1 : 0),
          failed: state.failed + (lock == RecordSyncState.failed ? 1 : 0),
        ),
      ],
      children: [
        _MonthLine(state: state),
        if (recap != null && recap.classDays > 0 && recap.staff.isNotEmpty)
          recap.hasPay
              ? RecapEquation(recap: recap, narrow: narrow)
              : _Counts(recap: recap, narrow: narrow),
      ],
    );
  }
}

/// « ‹ Septembre 2026 › 4 jours de classe à ce jour · clôturé le … ».
class _MonthLine extends StatelessWidget {
  final HrPresenceRecapState state;

  const _MonthLine({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceRecapCubit>();
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RegisterBannerButton(
              icon: Icons.chevron_left,
              tooltip: l10n.presenceMarkPreviousMonth,
              onPressed: state.canStepBack
                  ? () => unawaited(cubit.stepMonth(-1))
                  : null,
            ),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.hrPresRecapMonth,
                ),
                child: Semantics(
                  button: true,
                  child: Tooltip(
                    message: l10n.presenceMarkPickMonth,
                    child: OnDarkInkWell(
                      onTap: () => unawaited(_pick(context, cubit)),
                      borderRadius: AppRadius.brSm,
                      child: TouchTarget(
                        child: Text(
                          RecapText.capitalized(
                            RecapText.month(context, state.month),
                          ),
                          textAlign: TextAlign.center,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.kubaBannerOn,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            RegisterBannerButton(
              icon: Icons.chevron_right,
              tooltip: l10n.presenceMarkNextMonth,
              onPressed: state.isCurrentMonth
                  ? null
                  : () => unawaited(cubit.stepMonth(1)),
            ),
          ],
        ),
        if (state.recap case final recap?)
          Text(
            _about(context, l10n, recap),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        if (!state.isCurrentMonth)
          TextButton(
            onPressed: () => unawaited(cubit.goCurrentMonth()),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.orDoux,
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
            ),
            child: Text(l10n.presenceMarkCurrentMonth),
          ),
      ],
    );
  }

  String _about(
    BuildContext context,
    AppLocalizations l10n,
    HrAttendanceRecap recap,
  ) {
    final closedAt = state.isClosed
        ? RecapText.moment(context, recap.closedAt ?? state.localLock?.lockedAt)
        : null;
    return [
      if (recap.classDays == 0)
        l10n.hrPresRecapNoClassDays
      else if (recap.toDate)
        l10n.hrPresenceRecapClassDaysToDate(recap.classDays)
      else
        l10n.hrPresenceRecapClassDays(recap.classDays),
      if (closedAt != null) l10n.hrPresRecapClosedOn(closedAt),
      if (recap.hasPay && recap.payrollStatus == HrRecapPayrollStatus.validated)
        l10n.hrPresRecapFrozen,
    ].join(' · ');
  }

  Future<void> _pick(BuildContext context, HrPresenceRecapCubit cubit) async {
    final picked = await pickPresenceMonth(
      context,
      month: state.month,
      firstMonth: state.firstMonth,
      lastMonth: state.currentMonth,
    );
    if (picked != null && !cubit.isClosed) unawaited(cubit.showMonth(picked));
  }
}

/// Sans `hr.pay.read` : aucun montant, ce que dit la présence.
class _Counts extends StatelessWidget {
  final HrAttendanceRecap recap;
  final bool narrow;

  const _Counts({required this.recap, required this.narrow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = recap.totals.presenceRatePct;
    final tiles = [
      (
        l10n.hrPresRecapTileRate,
        rate == null ? l10n.hrPresenceNoValue : l10n.presenceRateValue(rate),
      ),
      (l10n.hrPresRecapTileUnjustified, '${recap.totals.unjustifiedAbsences}'),
      (l10n.hrPresRecapTileUnscored, '${recap.unscored}'),
    ];
    final children = [
      for (final (label, value) in tiles)
        RecapTile(
          label: label,
          narrow: narrow,
          child: Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              fontSize: AppDimensions.hrPresRecapFigure,
              fontWeight: FontWeight.w700,
              color: AppColors.kubaBannerOn,
            ),
          ),
        ),
    ];
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: children,
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [for (final tile in children) Expanded(child: tile)],
      ),
    );
  }
}
