import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_failure_messages.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la page agent dit une fois, après un geste.
abstract final class StaffAgentAnnouncer {
  static void agent(BuildContext context, StaffAgentState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.notice) {
      case StaffAgentNotice.created:
        AppSnackBar.showSuccess(
          context,
          l10n.staffSavedCreated(state.member?.fullName ?? ''),
        );
      case StaffAgentNotice.updated:
        AppSnackBar.showSuccess(context, l10n.staffSavedUpdated);
      case StaffAgentNotice.unchanged:
        AppSnackBar.showInfo(context, l10n.hrAgentUnchanged);
      case StaffAgentNotice.contractSaved:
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
          StaffFailureMessages.save(
            l10n,
            state.failure,
            // Annuler une période n'a pas de saisie à garder.
            fallback: state.isEditable
                ? l10n.hrAgentContractFailed
                : l10n.staffContractSaveFailed,
          ),
        );
      case null:
        break;
    }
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
        AppSnackBar.showSuccess(context, l10n.hrAgentDocumentAdded(label));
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
