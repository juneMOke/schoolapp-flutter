import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_reason_dialog.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_justify.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/hr_register_location.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_close_popin.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_online.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_month_location.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/staff_attendance_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Les gestes du récapitulatif et les droits qui les ouvrent : la carte de
/// clôture et la barre du téléphone font exactement la même chose.
class RecapGestures {
  final BuildContext context;

  const RecapGestures(this.context);

  /// Le motif d'une réouverture : 1 à 500 caractères (contrat back).
  static const reopenReasonMax = 500;

  HrPresenceRecapCubit get _cubit => context.read<HrPresenceRecapCubit>();

  bool get canWrite =>
      PermissionGate.allowsAccess(context, kStaffAttendanceWriteAccess);

  /// Clore part par l'outbox, qui exige aussi le droit d'écrire.
  bool get canClose =>
      canWrite &&
      PermissionGate.allowsAccess(context, kStaffAttendanceManageAccess);

  bool get canReopen =>
      canWrite &&
      PermissionGate.allowsAccess(context, kStaffAttendanceReopenAccess);

  bool get canOpenPayroll =>
      PermissionGate.allowsAccess(context, kPayrollReadAccess);

  void openDay(String day) => _go(MenuConstants.hrPresenceRegisterId, {
    HrRegisterLocation.dayParam: day,
  });

  void openPayroll(String month) =>
      _go(MenuConstants.hrPayrollId, {PayrollMonthLocation.monthParam: month});

  void _go(String subMenuId, Map<String, String> query) => context.go(
    Uri(
      path: AppRoutesNames.homeSubMenuPath(subMenuId),
      queryParameters: query,
    ).toString(),
  );

  Future<void> justify(HrAttendanceUnjustifiedDay absence) async {
    final cubit = _cubit;
    final written = await justifyHrPresenceDay(
      context,
      staffMemberId: absence.staffMemberId,
      day: absence.date,
    );
    if (written && !cubit.isClosed) {
      await cubit.justified(absence.staffMemberId, absence.date);
    }
  }

  /// [kept] : la Paie les retient vraiment ; sinon on ne fait que les
  /// confirmer (vacataire à l'heure, école qui ne retient pas).
  Future<void> retain(
    List<HrAttendanceUnjustifiedDay> absences, {
    required bool kept,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final written = await _cubit.retain(absences);
    if (!context.mounted) return;
    if (!written) {
      AppSnackBar.showError(context, l10n.hrPresRecapToastKeepFailed);
      return;
    }
    AppSnackBar.showSuccess(
      context,
      kept
          ? l10n.hrPresRecapToastKept(absences.length)
          : l10n.hrPresRecapToastSeen(absences.length),
    );
  }

  Future<void> close(HrAttendanceRecap recap) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    final closed = await showKubaPopin<bool>(
      context,
      RecapClosePopin(
        recap: recap,
        today: cubit.today,
        onClose: cubit.closeMonth,
      ),
    );
    if (closed != true || !context.mounted) return;
    AppSnackBar.showSuccess(
      context,
      [
        l10n.hrPresRecapToastClosed(
          RecapText.capitalized(RecapText.month(context, recap.month)),
        ),
        RecapOnline.now(context)
            ? l10n.hrPresRecapToastClosedOnline
            : l10n.hrPresRecapToastClosedOffline,
      ].join(' · '),
    );
  }

  /// Rouvrir exige un motif : il est consigné avec le geste.
  Future<void> reopen(HrAttendanceRecap recap) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = _cubit;
    final reason = await EteeloReasonDialog.show(
      context,
      EteeloReasonDialog(
        title: l10n.hrPresenceRecapReopenTitle(
          RecapText.month(context, recap.month),
        ),
        confirmLabel: l10n.hrPresenceRecapReopen,
        cancelLabel: l10n.hrPresenceRecapReopenCancel,
        fieldLabel: l10n.hrPresenceRecapReopenReason,
        requiredError: l10n.hrPresenceRecapReopenReasonRequired,
        helper: l10n.hrPresenceRecapReopenHelper,
        maxLength: reopenReasonMax,
      ),
    );
    if (reason == null || reason.isEmpty || !context.mounted) return;
    final notice = await cubit.reopenMonth(reason);
    if (notice != null && context.mounted) {
      showStaffAttendanceNotice(context, notice);
    }
  }
}
