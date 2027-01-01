import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_diploma.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';

/// Le brouillon de création, en JSON et retour — tel que tapé, sans rien
/// normaliser : c'est l'enregistrement qui juge.
abstract final class StaffCreationDraftCodec {
  static Map<String, Object?> toJson(StaffCreationDraft draft) => {
    'step': draft.step,
    'member': _memberToJson(draft.member),
    if (draft.contract case final contract?)
      'contract': _contractToJson(contract),
  };

  static StaffCreationDraft fromJson(Map<String, dynamic> json) {
    final contract = json['contract'] as Map<String, dynamic>?;
    return StaffCreationDraft(
      step: (json['step'] as num?)?.toInt() ?? 0,
      member: _memberFromJson(json['member'] as Map<String, dynamic>),
      contract: contract == null ? null : _contractFromJson(contract),
    );
  }

  static Map<String, Object?> _memberToJson(StaffMemberDraft m) => {
    'id': m.id,
    'lastName': m.lastName,
    'middleName': m.middleName,
    'firstName': m.firstName,
    'sex': m.sex?.wire,
    'birthDate': m.birthDate,
    'entryDate': m.entryDate,
    'phone': m.phone,
    'email': m.email,
    'city': m.city,
    'district': m.district,
    'municipality': m.municipality,
    'neighborhood': m.neighborhood,
    'address': m.address,
    'category': m.category?.wire,
    'jobTitle': m.jobTitle,
    'grade': m.grade,
    'branches': m.branches,
    'diplomas': [
      for (final d in m.diplomas)
        {
          'level': d.level,
          'title': d.title,
          'institution': d.institution,
          'graduationYear': d.graduationYear,
        },
    ],
  };

  static StaffMemberDraft _memberFromJson(Map<String, dynamic> json) {
    String text(String key) => json[key] as String? ?? '';
    return StaffMemberDraft(
      id: json['id'] as String,
      lastName: text('lastName'),
      middleName: text('middleName'),
      firstName: text('firstName'),
      sex: StaffSex.fromWire(json['sex'] as String?),
      birthDate: json['birthDate'] as String?,
      entryDate: json['entryDate'] as String?,
      phone: text('phone'),
      email: text('email'),
      city: text('city'),
      district: text('district'),
      municipality: text('municipality'),
      neighborhood: text('neighborhood'),
      address: text('address'),
      category: StaffCategory.fromWire(json['category'] as String?),
      jobTitle: text('jobTitle'),
      grade: text('grade'),
      branches: [
        for (final branch in json['branches'] as List<dynamic>? ?? const [])
          branch as String,
      ],
      diplomas: [
        for (final raw in json['diplomas'] as List<dynamic>? ?? const [])
          if (raw is Map<String, dynamic>)
            StaffDiploma(
              level: raw['level'] as String? ?? '',
              title: raw['title'] as String? ?? '',
              institution: raw['institution'] as String?,
              graduationYear: (raw['graduationYear'] as num?)?.toInt(),
            ),
      ],
    );
  }

  static Map<String, Object?> _contractToJson(StaffContractDraft c) => {
    'kind': c.kind?.wire,
    'payMode': c.payMode?.wire,
    'effectiveFrom': c.effectiveFrom,
    'endsOn': c.endsOn,
    'amount': c.amount,
    'currency': c.currency,
    'secopeNumber': c.secopeNumber,
    'bonus': c.bonus,
    'bonusCurrency': c.bonusCurrency,
  };

  static StaffContractDraft _contractFromJson(Map<String, dynamic> json) {
    const empty = StaffContractDraft();
    return StaffContractDraft(
      kind: StaffContractKind.fromWire(json['kind'] as String?),
      payMode: StaffPayMode.fromWire(json['payMode'] as String?),
      effectiveFrom: json['effectiveFrom'] as String?,
      endsOn: json['endsOn'] as String?,
      amount: json['amount'] as String? ?? '',
      currency: json['currency'] as String? ?? empty.currency,
      secopeNumber: json['secopeNumber'] as String? ?? '',
      bonus: json['bonus'] as String? ?? '',
      bonusCurrency: json['bonusCurrency'] as String? ?? empty.bonusCurrency,
    );
  }
}
