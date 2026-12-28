import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_transfer_ack.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

Map<String, dynamic>? _map(Object? raw) =>
    raw is Map ? raw.cast<String, dynamic>() : null;

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) => [
  if (raw is List)
    for (final item in raw)
      if (_map(item) case final map?) parse(map),
];

int? _instant(Object? raw) =>
    DateTime.tryParse(raw?.toString() ?? '')?.millisecondsSinceEpoch;

/// Le corps d'un geste. Le serveur défait lui-même les lignes de l'original :
/// une annulation part sans élèves, et se rejoue donc à l'identique.
Map<String, Object?> movementBody(ClassroomMovement m) => {
  'movement': {
    'id': m.id,
    'academicYearId': m.academicYearId,
    'schoolLevelId': m.schoolLevelId,
    'kind': m.kind.wire,
    'revertsId': m.revertsId,
    'movedAt': EpochIsoHelper.toIso(m.movedAt.millisecondsSinceEpoch),
    'moves': [
      if (m.kind != MovementKind.undo)
        for (final line in m.effective)
          {
            'studentId': line.studentId,
            'fromClassroomId': line.from,
            'toClassroomId': line.to,
          },
    ],
  },
};

/// Une ligne jugée par le serveur : appliquée ([transferId] si l'élève a
/// changé de classe) ou passée ([reason]).
class MovementLineAck {
  final String studentId;
  final String? from;
  final String? to;
  final String? transferId;
  final String? reason;

  /// La classe de l'élève **maintenant** ; nulle s'il n'en a pas.
  final ClassroomMemberDto? membership;

  const MovementLineAck({
    required this.studentId,
    this.from,
    this.to,
    this.transferId,
    this.reason,
    this.membership,
  });

  factory MovementLineAck.fromJson(Map<String, dynamic> json) {
    final membership = _map(json['membership']);
    return MovementLineAck(
      studentId: json['studentId'] as String,
      from: json['fromClassroomId'] as String?,
      to: json['toClassroomId'] as String?,
      transferId: json['transferId'] as String?,
      reason: json['reason'] as String?,
      membership: membership == null
          ? null
          : ClassroomMemberDto.fromJson(membership),
    );
  }

  bool get isApplied => reason == null;
}

/// La réponse à un geste, la même au premier envoi et au rejeu.
class MovementAck {
  final String movementId;
  final int? serverUpdatedAt;
  final List<MovementLineAck> lines;
  final List<ClassroomCountsAck> classrooms;

  const MovementAck({
    required this.movementId,
    required this.lines,
    this.serverUpdatedAt,
    this.classrooms = const [],
  });

  /// Lève [FormatException] si la réponse n'a pas la forme du contrat : le
  /// geste se rejouera, sans rien écrire.
  factory MovementAck.parse(Object? raw) {
    final body = _map(raw);
    final movement = _map(body?['movement']);
    final id = movement?['id'];
    if (body == null || id is! String) {
      throw const FormatException('Réponse de mouvement illisible');
    }
    return MovementAck(
      movementId: id,
      serverUpdatedAt: _instant(movement?['serverUpdatedAt']),
      lines: [
        ..._list(body['applied'], MovementLineAck.fromJson),
        ..._list(body['skipped'], MovementLineAck.fromJson),
      ],
      classrooms: _list(body['classrooms'], ClassroomCountsAck.fromJson),
    );
  }
}

/// Un mouvement du flux `classroom.movements`.
class MovementDeltaDto {
  final ClassroomMovement movement;
  final int? serverUpdatedAt;

  const MovementDeltaDto(this.movement, this.serverUpdatedAt);

  static MovementDeltaDto? tryParse(Object? raw) {
    final json = _map(raw);
    final kind = MovementKind.fromWire(json?['kind'] as String?);
    final movedAt = _instant(json?['movedAt']);
    if (json == null || kind == null || movedAt == null) return null;
    if (json case {
      'id': final String id,
      'academicYearId': final String yearId,
      'schoolLevelId': final String levelId,
    }) {
      final author = _map(json['author']);
      return MovementDeltaDto(
        ClassroomMovement(
          id: id,
          academicYearId: yearId,
          schoolLevelId: levelId,
          kind: kind,
          revertsId: json['revertsId'] as String?,
          movedAt: DateTime.fromMillisecondsSinceEpoch(movedAt),
          authorId: author?['id'] as String?,
          authorName: author?['name'] as String?,
          authorRole: json['authorRole'] as String?,
          lines: _list(
            json['lines'],
            (l) => MovementLine(
              studentId: l['studentId'] as String,
              from: l['fromClassroomId'] as String?,
              to: l['toClassroomId'] as String?,
              outcome: l['outcome'] as String?,
            ),
          ),
        ),
        _instant(json['serverUpdatedAt']),
      );
    }
    return null;
  }
}

class MovementPageDto extends ParsedKeysetPage<MovementDeltaDto> {
  MovementPageDto._(ParsedKeysetPage<MovementDeltaDto> page)
    : super(items: page.items, page: page.page, skipped: page.skipped);

  factory MovementPageDto.fromJson(Map<String, dynamic> json) =>
      MovementPageDto._(
        ParsedKeysetPage.fromJson(json, MovementDeltaDto.tryParse),
      );
}
