import 'package:equatable/equatable.dart';

/// Un diplôme déclaré sur la fiche, du plus élevé au plus ancien.
class StaffDiploma extends Equatable {
  /// Niveau (« Licence », « D6 »…), texte libre borné par la liste du poste.
  final String level;
  final String title;
  final String? institution;
  final int? graduationYear;

  const StaffDiploma({
    required this.level,
    required this.title,
    this.institution,
    this.graduationYear,
  });

  /// Une ligne ouverte où rien n'a encore été saisi.
  bool get isBlank =>
      level.trim().isEmpty &&
      title.trim().isEmpty &&
      (institution?.trim().isEmpty ?? true) &&
      graduationYear == null;

  /// Entamée, sans niveau ou sans intitulé.
  bool get isIncomplete =>
      !isBlank && (level.trim().isEmpty || title.trim().isEmpty);

  @override
  List<Object?> get props => [level, title, institution, graduationYear];
}
