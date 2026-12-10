import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/audience_student.dart';

/// L'audience sur le fil : une union discriminée par `mode`.
abstract final class AudienceWire {
  static Map<String, Object?> toJson(AnnouncementAudience audience) => {
    'mode': audience.mode.wire,
    ...switch (audience) {
      SchoolAudience() => const <String, Object?>{},
      LevelsAudience(:final levelIds) => {'levelIds': levelIds},
      ClassroomsAudience(:final classroomIds) => {'classroomIds': classroomIds},
      StudentsAudience(:final studentIds) => {'studentIds': studentIds},
      OverdueAudience(:final feeCode, :final tariffCode, :final overdueDays) =>
        {
          'feeCode': feeCode,
          'tariffCode': tariffCode,
          'overdueDays': overdueDays,
        },
      final RecoveryAudience r => {
        'recovery': {
          'feeCodes': r.feeCodes,
          'scope': r.scope,
          'scopeId': r.scopeId,
          'rule': r.rule,
          'thresholdInCents': r.thresholdInCents,
          'tab': r.tab,
          'classroomId': r.classroomId,
          'situation': r.situation,
          'marked': r.marked,
        },
      },
    },
  };

  /// `null` pour un mode inconnu : le communiqué qui le porte est écarté.
  static AnnouncementAudience? fromJson(Object? raw) {
    if (raw is! Map) return null;
    return switch (AudienceMode.fromWire(raw.text('mode'))) {
      AudienceMode.school => const SchoolAudience(),
      AudienceMode.levels => LevelsAudience(raw.texts('levelIds')),
      AudienceMode.classrooms => ClassroomsAudience(raw.texts('classroomIds')),
      AudienceMode.students => _students(raw),
      AudienceMode.overdue => _overdue(raw),
      AudienceMode.recovery => _recovery(raw['recovery']),
      null => null,
    };
  }

  /// Les noms rendus avec l'audience, quand le serveur les donne ; sinon les
  /// seuls identifiants.
  static StudentsAudience _students(Map<dynamic, dynamic> raw) {
    final students = raw['students'];
    final known = [
      if (students is List)
        for (final item in students) ?studentOf(item),
    ];
    return known.isEmpty
        ? StudentsAudience.ids(raw.texts('studentIds'))
        : StudentsAudience(known);
  }

  static OverdueAudience _overdue(Map<dynamic, dynamic> raw) {
    final feeCode = raw.text('feeCode');
    return OverdueAudience(
      feeCode: feeCode,
      tariffCode: feeCode == null ? null : raw.text('tariffCode'),
      overdueDays: raw.integer('overdueDays') ?? 0,
    );
  }

  /// Les défauts sont ceux du serveur ; sans frais, l'audience est illisible.
  static RecoveryAudience? _recovery(Object? raw) {
    if (raw is! Map) return null;
    final feeCodes = raw.texts('feeCodes');
    if (feeCodes.isEmpty) return null;
    return RecoveryAudience(
      feeCodes: feeCodes,
      scope: raw.text('scope') ?? 'SCHOOL',
      scopeId: raw.text('scopeId'),
      rule: raw.text('rule') ?? 'SOME_PAYMENT',
      thresholdInCents: raw.integer('thresholdInCents'),
      tab: raw.text('tab') ?? 'TO_CHASE',
      classroomId: raw.text('classroomId'),
      situation: raw.text('situation'),
      marked: raw['marked'] == true,
    );
  }

  /// Un élève de la recherche (`AnnouncementStudentHit`) : nom en trois
  /// parties — le post-nom s'appelle `surname` sur le fil —, et sa classe,
  /// sinon son niveau. Sans identifiant ni nom, il est écarté.
  static AudienceStudent? studentOf(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final lastName = raw.text('lastName');
    if (id == null || lastName == null) return null;
    return AudienceStudent(
      id: id,
      lastName: lastName,
      middleName: raw.text('surname'),
      firstName: raw.text('firstName'),
      classroomLabel: raw.text('classroomName') ?? raw.text('levelName'),
    );
  }
}
