import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';

/// Où en est l'agent, comme au Fichier : le pire de sa fiche, de ses contrats
/// et de ses pièces.
RecordSyncState staffAgentSync(
  StaffAgentState agent,
  StaffDossierState dossier,
) {
  final member = agent.member?.syncState ?? RecordSyncState.pending;
  return agent.contracts
      .map((contract) => contract.sendState)
      .fold(
        StaffFileRow.worstOf(member, dossier.dossier.documents),
        StaffFileRow.worse,
      );
}
