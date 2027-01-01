import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_type.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Ce qui a changé dans le fichier pendant qu'une fiche était ouverte — lu dans
/// le fichier lui-même, avant et après, sans rien demander à la fiche.
sealed class HrFileChange extends Equatable {
  final StaffMember member;

  const HrFileChange(this.member);

  @override
  List<Object?> get props => [member];

  /// La fiche [agentId] refermée, ou une création quand il est `null`. `null` :
  /// rien à annoncer.
  ///
  /// Un agent n'est « ajouté » que s'il porte un matricule provisoire : la
  /// tablette ne le pose qu'aux fiches qu'elle crée, pas à celles qui
  /// descendent du serveur au même moment.
  static HrFileChange? between(
    StaffFileSnapshot before,
    StaffFileSnapshot after, {
    required String? agentId,
  }) {
    if (agentId == null) {
      final known = {for (final member in before.members) member.id};
      final added = after.members
          .where((m) => !known.contains(m.id) && m.provisionalNumber != null)
          .firstOrNull;
      return added == null ? null : HrFileAdded(added);
    }
    final was = _find(before, agentId);
    final now = _find(after, agentId);
    if (was == null || now == null) return null;
    final had = {
      for (final document in before.documentsByMember[agentId] ?? const [])
        document.id,
    };
    final filed = (after.documentsByMember[agentId] ?? const [])
        .where((document) => !had.contains(document.id))
        .lastOrNull;
    if (filed != null) {
      final StaffDocumentType? type = after.documentTypes
          .where((type) => type.rawCode == filed.rawCode)
          .firstOrNull;
      if (type != null) return HrFileDocumentFiled(now, type.label);
    }
    return _content(was) == _content(now) ? null : HrFileUpdated(now);
  }

  static StaffMember? _find(StaffFileSnapshot file, String id) =>
      file.members.where((member) => member.id == id).firstOrNull;

  /// Ce que dit la fiche. Le matricule et l'état d'envoi n'en sont pas : le
  /// serveur les pose de lui-même.
  static _Content _content(StaffMember m) => _Content([
    m.lastName,
    m.middleName,
    m.firstName,
    m.sex,
    m.birthDate,
    m.entryDate,
    m.phoneNumber,
    m.email,
    m.city,
    m.district,
    m.municipality,
    m.neighborhood,
    m.address,
    m.category,
    m.jobTitle,
    m.grade,
    m.branches,
    m.diplomas,
    m.contracts,
  ]);
}

class HrFileAdded extends HrFileChange {
  const HrFileAdded(super.member);
}

class HrFileUpdated extends HrFileChange {
  const HrFileUpdated(super.member);
}

class HrFileDocumentFiled extends HrFileChange {
  final String label;

  const HrFileDocumentFiled(super.member, this.label);

  @override
  List<Object?> get props => [member, label];
}

class _Content extends Equatable {
  @override
  final List<Object?> props;

  const _Content(this.props);
}
