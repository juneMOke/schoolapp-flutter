import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_register_day_actions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_progress_ring.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du registre : le jour et ses flèches, l'horaire, l'avancement,
/// « Tous présents » et « Valider le rapport ». Sans fichier lu (chargement,
/// erreur), il ne garde que sa tête.
class RegisterBanner extends StatelessWidget {
  final StaffAttendanceState state;
  final double width;

  const RegisterBanner({super.key, required this.state, required this.width});

  @override
  Widget build(BuildContext context) => PermissionAware(builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = state.load == StaffAttendanceLoad.ready;
    final register = state.register;
    return HrPresenceBanner(
      title: l10n.subMenuHrPresenceRegister,
      intro: l10n.hrPresRegIntro,
      width: width,
      ledger: true,
      actions: [HrPresenceNetworkPill(pending: ready ? register.pending : 0)],
      children: [if (ready) _dayLine(context, l10n, register)],
    );
  }

  Widget _dayLine(
    BuildContext context,
    AppLocalizations l10n,
    StaffDayRegister register,
  ) {
    final actions = StaffRegisterActions(context);
    final canSet = PermissionGate.allowsAccess(
      context,
      kStaffAttendanceManageAccess,
    );
    final day = _DayNavigation(
      state: state,
      days: actions.days,
      narrow: HrWindow.isNarrow(context),
    );
    // Les réglages sont à la direction seule : les autres lisent l'horaire.
    final schedule = RegisterSchedulePill(
      schedule: state.snapshot.settings,
      onTap: canSet ? () => unawaited(actions.openSettings()) : null,
    );
    final progress = _Progress(register: register);
    final gestures = actions.canEditDay && !register.isEmpty
        ? [
            if (register.shownUnmarked.isNotEmpty)
              RegisterBannerButton(
                round: true,
                icon: Icons.checklist_rounded,
                tooltip: l10n.hrPresRegMarkRest,
                onPressed: () => actions.markUnmarked(PresenceStatus.present),
              ),
            KubaButton(
              label: l10n.staffAttendanceValidateReport,
              icon: Icons.task_outlined,
              height: AppDimensions.minTouchTarget,
              onPressed: () => unawaited(actions.validate(register)),
            ),
          ]
        : const <Widget>[];
    if (width < AppBreakpoints.sideBySideMin) {
      return Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          day,
          schedule,
          progress,
          if (gestures.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: gestures,
            ),
        ],
      );
    }
    return Row(
      children: [
        // Le jour et l'horaire se partagent ce que l'avancement laisse : la
        // date a priorité, c'est elle qu'on vérifie avant de pointer.
        Expanded(
          child: Row(
            children: [
              Flexible(flex: 5, child: day),
              const SizedBox(width: AppSpacing.md),
              Flexible(flex: 3, child: schedule),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        progress,
        for (final gesture in gestures) ...[
          const SizedBox(width: AppSpacing.md),
          gesture,
        ],
      ],
    );
  }
}

/// Les flèches, le jour (qui ouvre le calendrier) et le retour à aujourd'hui.
class _DayNavigation extends StatelessWidget {
  final StaffAttendanceState state;
  final PresenceRegisterDayActions days;
  final bool narrow;

  const _DayNavigation({
    required this.state,
    required this.days,
    required this.narrow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      // Sur téléphone, la date passe à la ligne entre les deux flèches, qui
      // restent toujours à l'écran.
      mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
      children: [
        RegisterBannerButton(
          icon: Icons.chevron_left,
          tooltip: l10n.presenceMarkPreviousDay,
          onPressed: state.canStepBack ? () => days.stepDay(-1) : null,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          fit: narrow ? FlexFit.tight : FlexFit.loose,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KubaBannerOvertitle(
                state.isToday
                    ? l10n.staffAttendanceEyebrowToday
                    : l10n.staffAttendanceEyebrowPast,
              ),
              RegisterDayButton(
                day: state.day,
                onPick: () => unawaited(days.pickDay()),
              ),
              if (!state.isToday)
                TextButton(
                  onPressed: days.goToday,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orDoux,
                    minimumSize: const Size(
                      AppDimensions.minTouchTarget,
                      AppDimensions.minTouchTarget,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(l10n.presenceMarkGoToday),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        RegisterBannerButton(
          icon: Icons.chevron_right,
          tooltip: l10n.presenceMarkNextDay,
          onPressed: state.isToday ? null : () => days.stepDay(1),
        ),
      ],
    );
  }
}

/// « 29 % · 4 / 14 · 10 à pointer · 2 sur la tablette ».
class _Progress extends StatelessWidget {
  final StaffDayRegister register;

  const _Progress({required this.register});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final toMark = register.count(PresenceStatus.none);
    final detail = [
      if (register.isEmpty)
        l10n.staffAttendanceEmptyTitle
      else if (toMark == 0)
        l10n.hrPresRegEveryoneMarked
      else
        l10n.presenceMarkBadgeToMark(toMark),
      if (register.pending > 0) l10n.presenceMarkOnTablet(register.pending),
    ].join(' · ');
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RegisterProgressRing(
            marked: register.marked,
            total: register.all.length,
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '${register.marked}',
                    children: [
                      TextSpan(
                        text: ' / ${register.all.length}',
                        style: const TextStyle(
                          color: AppColors.kubaBannerOnMuted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
