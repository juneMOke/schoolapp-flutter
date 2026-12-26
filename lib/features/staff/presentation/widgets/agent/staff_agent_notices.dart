import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'il faut savoir avant la section : un brouillon repris ou en attente,
/// une fiche que le serveur a refusée.
class StaffAgentNotices extends StatelessWidget {
  final StaffAgentState state;

  const StaffAgentNotices({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<StaffAgentCubit>();
    final member = state.member;
    final refused = member?.syncState == RecordSyncState.failed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isCreating && state.draftStatus == StaffDraftStatus.restored)
          _draft(l10n.hrAgentDraftRestored, [
            _button(
              l10n.hrAgentDraftRestart,
              () => unawaited(_restart(context, cubit)),
            ),
          ]),
        if (state.isCreating && state.draftStatus == StaffDraftStatus.offered)
          _draft(l10n.hrAgentDraftOffered, [
            _button(
              l10n.hrAgentDraftDelete,
              () => unawaited(cubit.discardDraft()),
            ),
            _button(l10n.hrAgentDraftResume, cubit.resumeDraft),
          ]),
        if (!state.isCreating && state.draftStatus == StaffDraftStatus.restored)
          _draft(l10n.hrAgentContractRestored, const []),
        if (refused && !state.isEditable)
          Semantics(
            container: true,
            liveRegion: true,
            child: EteeloNotice.tinted(
              message: l10n.hrAgentRefused(member?.syncError ?? '—'),
              icon: Icons.error_outline,
              ink: AppColors.error,
              background: AppColors.feeStatusDueSoft,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              action: state.rights.profile && !state.saving
                  ? _button(
                      l10n.hrAgentRetry,
                      () => unawaited(cubit.retryMember()),
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  /// « Recommencer » efface tout : la question se pose dès que la saisie va
  /// plus loin que le brouillon repris.
  Future<void> _restart(BuildContext context, StaffAgentCubit cubit) async {
    if (cubit.changedSinceDraft) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showAppConfirmationDialog(
        context: context,
        title: l10n.hrAgentRestartTitle,
        message: l10n.hrAgentRestartMessage,
        confirmLabel: l10n.hrAgentDraftRestart,
        cancelLabel: l10n.hrAgentLeaveStay,
        isDestructive: true,
      );
      if (!confirmed || cubit.isClosed) return;
    }
    await cubit.discardDraft();
  }

  Widget _draft(String message, List<Widget> actions) => Semantics(
    container: true,
    liveRegion: true,
    child: EteeloNotice.tinted(
      message: message,
      icon: Icons.edit_note_outlined,
      ink: AppColors.bleuArdoise,
      background: AppColors.bleuArdoiseSoft,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      action: actions.isEmpty ? null : Wrap(children: actions),
    ),
  );

  Widget _button(String label, VoidCallback onPressed) =>
      EteeloButton.ghost(label: label, fullWidth: false, onPressed: onPressed);
}
