import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_file_notice.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_file_change.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_failure_messages.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la page agent dit une fois, après un geste.
abstract final class StaffAgentAnnouncer {
  static bool _online(BuildContext context) =>
      context.read<SyncStatusCubit?>()?.state.status != SyncStatus.offline;

  static void agent(BuildContext context, StaffAgentState state) {
    final l10n = AppLocalizations.of(context)!;
    final unfiled = context.read<StaffDossierCubit>().state.unfiledLabels;
    final missing = unfiled.isEmpty
        ? null
        : l10n.hrAgentUnfiled(unfiled.length, unfiled.join(', '));
    switch (state.notice) {
      case StaffAgentNotice.created:
        final message = _written(context, HrFileAdded(state.member!));
        // Les deux se disent ensemble : un message chasse l'autre.
        missing == null
            ? AppSnackBar.showSuccess(context, message)
            : AppSnackBar.showWarning(context, '$message\n$missing');
      case StaffAgentNotice.updated:
        AppSnackBar.showSuccess(
          context,
          _written(context, HrFileUpdated(state.member!)),
        );
      case StaffAgentNotice.unchanged:
        AppSnackBar.showInfo(context, l10n.hrAgentUnchanged);
      case StaffAgentNotice.contractSaved:
        HrFileNotice.said(state.member!.id);
        AppSnackBar.showSuccess(context, l10n.staffContractSaved);
      case StaffAgentNotice.contractDiscarded:
        AppSnackBar.showInfo(context, l10n.hrAgentRefusalDiscarded);
      case StaffAgentNotice.saveFailed:
        AppSnackBar.showError(
          context,
          StaffFailureMessages.save(
            l10n,
            state.failure,
            fallback: l10n.staffSaveError,
          ),
        );
      case StaffAgentNotice.contractFailed:
        AppSnackBar.showError(
          context,
          [
            StaffFailureMessages.save(
              l10n,
              state.failure,
              // Annuler une période n'a pas de saisie à garder.
              fallback: state.isEditable
                  ? l10n.hrAgentContractFailed
                  : l10n.staffContractSaveFailed,
            ),
            ?missing,
          ].join('\n'),
        );
      case null:
        break;
    }
  }

  /// Dit [change], et le retient : l'écran qui a ouvert la fiche ne le
  /// répétera pas à sa fermeture.
  static String _written(BuildContext context, HrFileChange change) {
    HrFileNotice.said(change.member.id);
    return HrFileNotice.message(
      AppLocalizations.of(context)!,
      change,
      online: _online(context),
      justWritten: true,
    );
  }

  static void dossier(BuildContext context, StaffDossierState state) {
    final l10n = AppLocalizations.of(context)!;
    final label =
        state.dossier.types
            .where((type) => type.rawCode == state.outcomeCode)
            .firstOrNull
            ?.label ??
        '';
    switch (state.outcome) {
      case StaffDocumentOutcome.saved:
        final member = context.read<StaffAgentCubit>().state.member;
        if (member != null) HrFileNotice.said(member.id);
        AppSnackBar.showSuccess(
          context,
          [
            l10n.hrAgentDocumentAdded(label),
            // Prise pendant une création, elle n'est encore nulle part.
            if (member != null)
              HrFileNotice.documentDetail(l10n, online: _online(context)),
          ].join('\n'),
        );
      case StaffDocumentOutcome.retried:
        AppSnackBar.showSuccess(context, l10n.hrAgentDocumentRetried(label));
      case StaffDocumentOutcome.saveFailed:
        AppSnackBar.showError(
          context,
          StaffFailureMessages.save(
            l10n,
            state.failure,
            fallback: l10n.staffDocumentSaveFailed,
          ),
        );
      case StaffDocumentOutcome.openFailed:
        AppSnackBar.showError(
          context,
          StaffFailureMessages.open(l10n, state.failure),
        );
      case null:
        break;
    }
  }
}
