import 'package:school_app_flutter/features/staff/domain/usecases/staff_contract_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_member_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_creation_draft_keeper.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';

/// Ce que la page agent lit et écrit : la fiche, les contrats, le brouillon,
/// et ce qui prévient que le fichier a changé sous elle.
class StaffAgentPorts {
  final SaveStaffMemberUseCase saveMember;
  final LoadStaffMemberUseCase loadMember;
  final LoadStaffContractsUseCase loadContracts;
  final AddStaffContractUseCase addContract;
  final CorrectStaffContractUseCase correctContract;
  final RetryStaffContractUseCase retryContract;
  final DiscardStaffContractUseCase discardContract;
  final StaffCreationDraftKeeper drafts;
  final StaffSnapshotSource source;

  const StaffAgentPorts({
    required this.saveMember,
    required this.loadMember,
    required this.loadContracts,
    required this.addContract,
    required this.correctContract,
    required this.retryContract,
    required this.discardContract,
    required this.drafts,
    required this.source,
  });
}
