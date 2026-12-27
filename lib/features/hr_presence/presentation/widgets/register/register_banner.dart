import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_navigation.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_progress.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du registre : le jour et ses flèches, l'horaire, l'avancement,
/// « Tous présents » et « Valider le rapport ». En erreur, il ne garde que sa
/// tête ; pendant le chargement, le jour reste.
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
      actions: [
        HrPresenceNetworkPill(
          pending: ready ? register.pending : 0,
          failed: ready ? register.failed : 0,
        ),
      ],
      children: [
        if (state.load != StaffAttendanceLoad.failure)
          _dayLine(context, l10n, register),
      ],
    );
  }

  Widget _dayLine(
    BuildContext context,
    AppLocalizations l10n,
    StaffDayRegister register,
  ) {
    final actions = StaffRegisterActions(context);
    final ready = state.load == StaffAttendanceLoad.ready;
    final canSet =
        ready &&
        PermissionGate.allowsAccess(context, kStaffAttendanceManageAccess);
    final leading = [
      RegisterDayNavigation(
        state: state,
        days: actions.days,
        narrow: HrWindow.isNarrow(context),
      ),
      // Tant que la tablette n'est pas lue, l'horaire de l'école est inconnu :
      // on n'en affiche pas un par défaut.
      if (ready)
        // Les réglages sont à la direction seule : les autres lisent l'horaire.
        RegisterSchedulePill(
          schedule: state.snapshot.settings,
          onTap: canSet ? () => unawaited(actions.openSettings()) : null,
        ),
    ];
    final trailing = [
      // Un fichier vide n'a pas d'avancement : « 0 % » n'y dirait rien.
      if (!ready)
        const RegisterProgressGhost()
      else if (!register.isEmpty)
        RegisterProgress(
          register: register,
          tight:
              width >= AppBreakpoints.sideBySideMin &&
              width < AppBreakpoints.hrRegisterBannerRoomyMin,
        ),
    ];
    final gestures = ready && actions.canEditDay && !register.isEmpty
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
          ...leading,
          ...trailing,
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
    // Le jour et l'horaire tiennent chacun sur une ligne ; ce qui ne tient
    // plus à côté — l'avancement et les gestes, ensemble — passe dessous.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.md,
      children: [
        _group(leading),
        _group([...trailing, ...gestures]),
      ],
    );
  }

  static Widget _group(List<Widget> parts) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.sm,
    children: [for (final part in parts) Flexible(child: part)],
  );
}
