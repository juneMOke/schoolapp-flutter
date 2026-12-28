import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// Un élève trouvé dans l'école ; [classroom] nul : pas encore placé.
class StudentHit extends Equatable {
  final BoardStudent student;
  final BoardCycle cycle;
  final BoardLevel level;
  final BoardClass? classroom;

  const StudentHit({
    required this.student,
    required this.cycle,
    required this.level,
    this.classroom,
  });

  @override
  List<Object?> get props => [student, cycle.family, level.id, classroom?.id];
}

/// La recherche des Listes d'élèves : nom, post-nom, prénom, matricule et
/// téléphone du parent, sans accents ni majuscules.
abstract final class StudentSearch {
  /// En deçà, une suite de chiffres ne cherche pas dans les téléphones : elle
  /// trouverait toute l'école.
  static const _phoneMinDigits = 3;

  static final _phoneLike = RegExp(r'^[\d\s+().-]+$');

  static bool matches(
    BoardStudent student,
    String text, {
    required bool withPhone,
  }) {
    if (text.trim().isEmpty) return true;
    if (SearchNormalizationHelper.containsAllWords([
      student.lastName,
      student.surname,
      student.firstName,
      student.matricule,
    ], text)) {
      return true;
    }
    return withPhone && _phoneMatches(student.guardian?.phone, text);
  }

  static bool _phoneMatches(String? phone, String text) {
    if (phone == null || !_phoneLike.hasMatch(text.trim())) return false;
    final typed = PhoneNumberFormat.digitsOnly(text);
    if (typed.length < _phoneMinDigits) return false;
    final digits = PhoneNumberFormat.digitsOnly(phone);
    // « 089… » se compose au pays ; la base garde « +24389… ».
    return digits.contains(typed) ||
        '0${PhoneNumberFormat.nationalPartOf(phone)}'.contains(typed);
  }

  /// Tous les élèves de l'école qui répondent à [text], par ordre de nom.
  static List<StudentHit> inSchool(
    ClassesBoard board,
    String text, {
    required bool withPhone,
  }) {
    if (text.trim().isEmpty) return const [];
    final hits = <StudentHit>[
      for (final cycle in board.cycles)
        for (final level in cycle.levels) ...[
          for (final classroom in level.classes)
            for (final student in classroom.students)
              if (matches(student, text, withPhone: withPhone))
                StudentHit(
                  student: student,
                  cycle: cycle,
                  level: level,
                  classroom: classroom,
                ),
          for (final student in level.unplaced)
            if (matches(student, text, withPhone: withPhone))
              StudentHit(student: student, cycle: cycle, level: level),
        ],
    ];
    return hits..sort((a, b) => byName(a.student, b.student));
  }

  static final Comparator<BoardStudent> byName = PersonNameComparator.by(
    lastName: (s) => s.lastName,
    surname: (s) => s.surname,
    firstName: (s) => s.firstName,
    id: (s) => s.id,
  );

  /// Les passages de [source] que [text] a trouvés, `(début, fin)` dans la
  /// chaîne d'origine : une lettre accentuée ou une ligature garde sa place.
  static List<(int, int)> highlights(String source, String text) {
    final folded = StringBuffer();
    final origin = <int>[];
    for (var i = 0; i < source.length; i++) {
      final char = source[i];
      final plain = char.trim().isEmpty
          ? ' '
          : SearchNormalizationHelper.normalize(char);
      folded.write(plain);
      origin.addAll(List.filled(plain.length, i));
    }
    final haystack = folded.toString();
    final hit = List.filled(source.length, false);
    final words = SearchNormalizationHelper.normalize(
      text,
    ).split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    for (final word in words) {
      for (
        var at = haystack.indexOf(word);
        at >= 0;
        at = haystack.indexOf(word, at + 1)
      ) {
        hit.fillRange(origin[at], origin[at + word.length - 1] + 1, true);
      }
    }
    final ranges = <(int, int)>[];
    for (var i = 0; i < hit.length; i++) {
      if (!hit[i]) continue;
      final start = i;
      while (i < hit.length && hit[i]) {
        i++;
      }
      ranges.add((start, i));
    }
    return ranges;
  }
}
