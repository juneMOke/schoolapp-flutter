import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// Une ligne du journal du dossier (`EnrollmentDossierEventDelta`, contrat
/// §2.4). Lecture tolérante : une ligne sans id, inscription, type ou
/// instant est écartée (le reste de la page passe).
class DossierEventDto {
  final String id;
  final String enrollmentId;
  final String studentId;
  final String academicYearId;

  /// `CONFIRMED`, `EDITED` ou `CLASS_CHANGED`.
  final String kind;
  final List<String> sections;
  final List<String> missing;
  final String occurredAt;
  final AuthorRefDto? author;
  final String? serverUpdatedAt;

  const DossierEventDto({
    required this.id,
    required this.enrollmentId,
    required this.studentId,
    required this.academicYearId,
    required this.kind,
    this.sections = const [],
    this.missing = const [],
    required this.occurredAt,
    this.author,
    this.serverUpdatedAt,
  });

  static DossierEventDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final enrollmentId = raw.text('enrollmentId');
    final kind = raw.text('kind');
    final occurredAt = raw.instant('occurredAt');
    if (id == null ||
        enrollmentId == null ||
        kind == null ||
        occurredAt == null) {
      return null;
    }
    return DossierEventDto(
      id: id,
      enrollmentId: enrollmentId,
      studentId: raw.text('studentId') ?? '',
      academicYearId: raw.text('academicYearId') ?? '',
      kind: kind,
      sections: raw.texts('sections'),
      missing: raw.texts('missing'),
      occurredAt: occurredAt,
      author: AuthorRefDto.tryParse(raw['author']),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }
}

/// Page du flux `enrollment.dossier-events`.
class DossierEventPageDto extends ParsedKeysetPage<DossierEventDto> {
  DossierEventPageDto._(ParsedKeysetPage<DossierEventDto> parsed)
    : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory DossierEventPageDto.fromJson(Map<String, dynamic> json) =>
      DossierEventPageDto._(
        ParsedKeysetPage.fromJson(json, DossierEventDto.tryParse),
      );
}
