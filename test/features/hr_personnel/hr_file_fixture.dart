import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import 'hr_personnel_builders.dart';

/// Les quatorze agents de la maquette « Fichier du personnel » : 7 enseignants,
/// 5 administratifs, 2 d'appui ; 6 permanents, 5 vacataires, 3 conventionnés ;
/// 6 dossiers incomplets, 4 agents en attente d'envoi.
StaffFileSnapshot mockupFile({
  Map<String, RecordSyncState> sync = const {},
  bool withPieces = true,
}) {
  const p = StaffContractKind.permanent;
  const v = StaffContractKind.vacataire;
  const c = StaffContractKind.conventionne;
  const t = StaffCategory.teacher;
  const a = StaffCategory.administrative;
  const s = StaffCategory.support;
  final members = <StaffMember>[];
  final documents = <String, List<StaffDocument>>{};
  for (final (last, middle, first, number, cat, kind, job, branches, pieces, on)
      in [
        ('Bokele', 'Engambe', 'Josiane', '22', a, p, 'Secrétaire', '', 3, true),
        (
          'Kalala',
          'Mutombo',
          'Didier',
          '15',
          t,
          v,
          'Enseignant de cours',
          'Mathématiques, Physique',
          2,
          true,
        ),
        ('Kanku', 'Tshiala', 'Olivier', '23', s, v, 'Sentinelle', '', 2, true),
        (
          'Kasongo',
          'Banza',
          'Patrick',
          '25',
          a,
          p,
          'Directeur de discipline',
          '',
          3,
          false,
        ),
        (
          'Kiala',
          'Mvuemba',
          'Hervé',
          '',
          t,
          v,
          'Enseignant de cours',
          'Anglais',
          1,
          false,
        ),
        (
          'Lokwa',
          'Bosenge',
          'Fiston',
          '17',
          t,
          v,
          'Enseignant de cours',
          'Français',
          2,
          true,
        ),
        (
          'Mayala',
          'Nzuzi',
          'Ruth',
          '16',
          t,
          p,
          'Enseignant titulaire',
          '6e primaire A',
          3,
          false,
        ),
        (
          'Mbala',
          'Nkosi',
          'Aimée',
          '26',
          s,
          v,
          "Agent d'entretien",
          '',
          1,
          true,
        ),
        (
          'Mbuyi',
          'Kalombo',
          'Jean-Pierre',
          '13',
          a,
          c,
          'Préfet des études',
          '',
          3,
          true,
        ),
        (
          'Mputu',
          'Lelo',
          'Gisèle',
          '24',
          t,
          c,
          'Enseignant de cours',
          'Histoire, Géographie',
          3,
          true,
        ),
        (
          'Mwamba',
          'Ilunga',
          'Clarisse',
          '20',
          t,
          p,
          'Maître de maternelle',
          '3e maternelle',
          3,
          true,
        ),
        ('Ngoyi', 'Kabeya', 'Marthe', '18', a, p, 'Économe', '', 3, true),
        (
          'Nsimba',
          'Diasolwa',
          'Paul',
          '19',
          t,
          c,
          'Enseignant de cours',
          'Biologie',
          2,
          true,
        ),
        (
          'Tshibola',
          'Kabasele',
          'Anne',
          '21',
          a,
          p,
          'Bibliothécaire',
          '',
          3,
          false,
        ),
      ]) {
    final id = last.toLowerCase();
    members.add(
      agent(
        id,
        lastName: last,
        middleName: middle,
        firstName: first,
        category: cat,
        jobTitle: job,
        branches: branches.isEmpty ? const [] : branches.split(', '),
        contracts: [period(kind, id: 'c-$id')],
        staffNumber: number.isEmpty ? null : 'ETL-AG-00$number',
        provisionalNumber: number.isEmpty ? 'PROV-AG-24109' : null,
        syncState:
            sync[id] ?? (on ? RecordSyncState.synced : RecordSyncState.pending),
      ),
    );
    if (withPieces) {
      final codes = ['ID', 'DP', kind == v ? 'CP' : 'LD'];
      documents[id] = [
        for (final code in codes.take(pieces)) document(id, code),
      ];
    }
  }
  return snapshotOf(members, documents: documents);
}
