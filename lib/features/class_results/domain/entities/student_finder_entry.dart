import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';

/// Un élève de l'école, dans sa classe de l'année, pour « Retrouver un
/// élève ». Les trois clés normalisées sont calculées une fois.
class StudentFinderEntry extends Equatable {
  final String studentId;
  final String classroomId;
  final String nom;
  final String? postnom;
  final String? prenom;
  final ClassroomMemberGender genre;

  StudentFinderEntry({
    required this.studentId,
    required this.classroomId,
    required this.nom,
    this.postnom,
    this.prenom,
    this.genre = ClassroomMemberGender.other,
  }) : keys = [
         for (final part in [nom, postnom, prenom])
           if (part != null && part.trim().isNotEmpty)
             SearchNormalizationHelper.normalize(part.trim()),
       ];

  /// Une clé par partie du nom, testées une à une, jamais concaténées : une
  /// clé unique trouverait des lettres à cheval sur deux noms.
  final List<String> keys;

  String get fullName => [
    nom,
    postnom,
    prenom,
  ].whereType<String>().where((p) => p.isNotEmpty).join(' ');

  @override
  List<Object?> get props => [studentId, classroomId, nom, postnom, prenom];
}
