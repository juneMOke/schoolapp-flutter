import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';

/// Une cote du flux de la tablette. `valeur` nulle sans [statut] : la cote a été
/// vidée.
class CoteDeltaDto {
  /// L'identifiant serveur de la ligne : celui que nomme sa pierre tombale.
  final String? id;
  final String studentId;
  final String coursId;
  final String colonneId;
  final CoteNature nature;

  bool get examen => nature == CoteNature.examen;
  final double? valeur;
  final CoteStatut? statut;
  final int? updatedAtMs;

  const CoteDeltaDto({
    this.id,
    required this.studentId,
    required this.coursId,
    required this.colonneId,
    required this.nature,
    this.valeur,
    this.statut,
    this.updatedAtMs,
  });

  /// `null` si la ligne est inutilisable : elle est sautée, le curseur avance.
  static CoteDeltaDto? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final studentId = raw['studentId'];
    final coursId = raw['coursId'];
    final colonne = CoteNature.fromWire(raw);
    if (studentId is! String || coursId is! String || colonne == null) {
      return null;
    }
    final valeur = raw['valeur'];
    return CoteDeltaDto(
      id: raw['id'] as String?,
      studentId: studentId,
      coursId: coursId,
      colonneId: colonne.colonneId,
      nature: colonne.nature,
      valeur: valeur is num ? valeur.toDouble() : null,
      statut: CoteStatut.tryParse(raw['statut']),
      updatedAtMs: EpochIsoHelper.tryToEpochMs(raw['updatedAt']),
    );
  }
}

class CotePageDto implements KeysetPageDto<CoteDeltaDto> {
  @override
  final List<CoteDeltaDto> items;
  @override
  final KeysetPageEnvelope page;

  const CotePageDto({required this.items, required this.page});

  factory CotePageDto.fromJson(Map<String, dynamic> json) => CotePageDto(
    items: [
      for (final raw in (json['items'] as List<dynamic>?) ?? const [])
        ?CoteDeltaDto.tryParse(raw),
    ],
    page: KeysetPageEnvelope.fromJson(json),
  );
}
