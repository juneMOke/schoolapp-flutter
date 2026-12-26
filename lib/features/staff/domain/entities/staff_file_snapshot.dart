import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_type.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Tout ce que la tablette sait du fichier du personnel, lu en une fois.
class StaffFileSnapshot extends Equatable {
  /// Les fiches, dans l'ordre de l'état civil.
  final List<StaffMember> members;

  /// Les pièces versées, par agent. Vide pour un compte sans
  /// `hr.document.read` : le flux ne lui est jamais annoncé.
  final Map<String, List<StaffDocument>> documentsByMember;

  /// Où en sont les contrats posés sur la tablette, par agent (le pire de ses
  /// périodes). Vide pour un compte qui ne lit pas la paie.
  final Map<String, RecordSyncState> contractSyncByMember;

  /// Les gestes de contrat (pose ou correction) pas encore acceptés par le
  /// serveur, toutes personnes confondues.
  final int pendingContracts;

  /// Les pièces du dossier et les contrats qui les exigent.
  final List<StaffDocumentType> documentTypes;

  /// Le fichier a-t-il déjà été descendu une fois sur cette tablette ? Sans
  /// cela, un fichier vide ne dit rien : jamais téléchargé n'est pas vide.
  final bool hasEverSynced;

  const StaffFileSnapshot({
    required this.members,
    required this.documentsByMember,
    required this.documentTypes,
    required this.hasEverSynced,
    this.contractSyncByMember = const {},
    this.pendingContracts = 0,
  });

  static const StaffFileSnapshot empty = StaffFileSnapshot(
    members: [],
    documentsByMember: {},
    documentTypes: [],
    hasEverSynced: false,
  );

  @override
  List<Object?> get props => [
    members,
    documentsByMember,
    contractSyncByMember,
    pendingContracts,
    documentTypes,
    hasEverSynced,
  ];
}
