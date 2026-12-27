import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_justification_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_document_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Justifier un agent : le motif, la précision **et la pièce**. La même
/// fenêtre partout où l'on justifie ; l'appelant écrit la justification, puis
/// appelle [StaffJustificationAnswer.settleAttachment].
abstract final class StaffJustificationFlow {
  /// La justification est écrite, ou l'était déjà à l'identique (`null`) :
  /// sa pièce peut partir. Refusée, la pièce le serait aussi.
  static bool accepted(StaffAttendanceNotice? notice) =>
      notice == null ||
      notice.kind == StaffAttendanceNoticeKind.justified ||
      notice.kind == StaffAttendanceNoticeKind.justificationRemoved;

  static Future<StaffJustificationAnswer?> ask(
    BuildContext context, {
    required String name,
    required StaffAttendanceRecord record,
  }) async {
    final loaded = await getIt<LoadStaffAttendanceDocumentUseCase>()(record.id);
    if (!context.mounted) return null;
    final l10n = AppLocalizations.of(context)!;
    final draft = StaffAttachmentDraft(loaded.fold((_) => null, (doc) => doc));
    final choice = await PresenceJustificationDialog.show<StaffAbsenceReason>(
      context,
      name: name,
      status: record.status,
      lateMinutes: record.lateMinutes,
      day: record.workDate,
      initial: record.justification,
      reasons: StaffAbsenceReason.values,
      reasonLabel: (reason) => StaffAttendanceLabels.reason(l10n, reason),
      attachment: StaffAttachmentField(draft: draft, agentName: name),
      kuba: true,
    );
    return choice == null
        ? null
        : StaffJustificationAnswer._(record, choice.justification, draft);
  }
}

/// Ce que la fenêtre a rendu.
class StaffJustificationAnswer {
  final StaffAttendanceRecord _record;

  /// `null` : la justification est retirée, et sa pièce avec elle.
  final StaffAttendanceJustification? justification;
  final StaffAttachmentDraft _draft;

  const StaffJustificationAnswer._(
    this._record,
    this.justification,
    this._draft,
  );

  /// Joint, renvoie ou retire la pièce, **une fois la justification écrite** : elle
  /// part après elle.
  Future<void> settleAttachment(BuildContext context) async {
    if (justification == null) return;
    final picked = _draft.picked;
    final result = picked != null
        ? await getIt<AttachStaffAttendanceDocumentUseCase>()(_record, picked)
        : _draft.removesInitial
        ? await getIt<RemoveStaffAttendanceDocumentUseCase>()(_record.id)
        : _draft.kept?.syncState == RecordSyncState.failed
        ? await getIt<ResendStaffAttendanceDocumentUseCase>()(
            _record,
            _draft.kept!,
          )
        : null;
    if (result == null || !context.mounted) return;
    result.fold(
      (_) => AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.staffAttachmentFailed,
      ),
      (_) {},
    );
  }
}
