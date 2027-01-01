import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';

/// Une création d'agent interrompue, gardée sur la tablette jusqu'à son
/// enregistrement ou son abandon.
class StaffCreationDraft extends Equatable {
  final StaffMemberDraft member;
  final StaffContractDraft? contract;

  /// L'étape où la saisie s'est arrêtée, à partir de 0.
  final int step;

  const StaffCreationDraft({
    required this.member,
    this.contract,
    this.step = 0,
  });

  @override
  List<Object?> get props => [member, contract, step];
}
