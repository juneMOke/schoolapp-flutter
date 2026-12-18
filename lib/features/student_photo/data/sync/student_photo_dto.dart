import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// L'état d'une photo côté serveur — une ligne du flux `student.photos`, et ce
/// que rendent les deux écritures.
///
/// [sha256] `null` = pas de photo : retirée, ou jamais prise.
class StudentPhotoStateDto {
  final String studentId;
  final String? sha256;

  /// Empreinte de la vignette 96 px : l'`ETag` de `size=96`.
  final String? thumbnailSha256;
  final String? takenAt;
  final String? serverUpdatedAt;

  /// Le compte du dernier geste sur la photo (Dossier v2, contrat §2.6).
  final AuthorRefDto? updatedBy;

  const StudentPhotoStateDto({
    required this.studentId,
    this.sha256,
    this.thumbnailSha256,
    this.takenAt,
    this.serverUpdatedAt,
    this.updatedBy,
  });

  /// Les colonnes d'auteur, seulement quand le serveur le dit : un silence
  /// (serveur d'avant le champ) n'efface pas l'auteur connu.
  Map<String, Object?> get authorColumns => {
    if (updatedBy case final by?) ...{
      'updated_by_id': by.id,
      'updated_by_name': by.name,
    },
  };

  static StudentPhotoStateDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final studentId = raw.text('studentId');
    if (studentId == null) return null;
    final sha256 = raw.text('sha256')?.toLowerCase();
    return StudentPhotoStateDto(
      studentId: studentId,
      sha256: sha256,
      thumbnailSha256: raw.text('thumbnailSha256')?.toLowerCase(),
      takenAt: raw.instant('takenAt'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
      updatedBy: AuthorRefDto.tryParse(raw['updatedBy']),
    );
  }

  /// L'accusé d'une écriture : l'état courant, nu ou sous `photo`.
  static StudentPhotoStateDto parseAck(Object? json) {
    final body = json is Map && json['photo'] is Map ? json['photo'] : json;
    final state = tryParse(body);
    if (state == null) {
      throw const FormatException('Accusé de photo illisible');
    }
    return state;
  }
}

/// Page du flux `student.photos`.
class StudentPhotoPageDto extends ParsedKeysetPage<StudentPhotoStateDto> {
  StudentPhotoPageDto._(ParsedKeysetPage<StudentPhotoStateDto> parsed)
    : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory StudentPhotoPageDto.fromJson(Map<String, dynamic> json) =>
      StudentPhotoPageDto._(
        ParsedKeysetPage.fromJson(json, StudentPhotoStateDto.tryParse),
      );
}
