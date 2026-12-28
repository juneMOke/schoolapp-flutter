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
    if (hasAllWords([
      student.lastName,
      student.surname,
      student.firstName,
      student.matricule,
    ], text)) {
      return true;
    }
    return withPhone && _phoneMatches(student.guardian?.phone, text);
  }

  /// Chaque mot de [text] est-il dans l'un des [fields] ? Sans égard à la
  /// casse, aux accents ni aux apostrophes : « ngoyi » trouve « N'GOYI ».
  static bool hasAllWords(Iterable<String?> fields, String text) {
    final haystack = _fold(fields.whereType<String>().join(' '));
    return _wordsOf(text).every(haystack.contains);
  }

  static List<String> _wordsOf(String text) => [
    for (final word in _fold(text).split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];

  static final _mark = RegExp(r'\p{M}', unicode: true);

  /// Droite, courbe, retournée, accent grave ou aigu, lettre modificative.
  static final _apostrophe = RegExp("['’‘‛`´ʼʻ′]");

  /// Les lettres composées que le repli partagé ne connaît pas : les tons des
  /// langues du pays et quelques noms étrangers.
  static const _composed = 'āăąǎēĕėęěīĭįǐōŏőǒūŭůűǔńňǹḿćčśšźžż';
  static const _plain = 'aaaaeeeeeiiiioooouuuuunnnmccsszzz';

  /// Le repli de la recherche, plus large que celui du tri, qui doit rester
  /// l'ordre partagé avec le serveur.
  static String _fold(String value) =>
      SearchNormalizationHelper.normalize(
        value,
      ).replaceAll(_mark, '').replaceAll(_apostrophe, '').split('').map((char) {
        final at = _composed.indexOf(char);
        return at < 0 ? char : _plain[at];
      }).join();

  static bool _phoneMatches(String? phone, String text) {
    if (phone == null || !_phoneLike.hasMatch(text.trim())) return false;
    final typed = PhoneNumberFormat.digitsOnly(text);
    if (typed.length < _phoneMinDigits) return false;
    final digits = PhoneNumberFormat.digitsOnly(phone);
    // « 089… » se compose au pays ; la base garde « +24389… ».
    return digits.contains(typed) ||
        '0${PhoneNumberFormat.nationalPartOf(phone)}'.contains(typed);
  }

  static Iterable<StudentHit> _everyone(ClassesBoard board) sync* {
    for (final cycle in board.cycles) {
      for (final level in cycle.levels) {
        for (final classroom in level.classes) {
          for (final student in classroom.students) {
            yield StudentHit(
              student: student,
              cycle: cycle,
              level: level,
              classroom: classroom,
            );
          }
        }
        for (final student in level.unplaced) {
          yield StudentHit(student: student, cycle: cycle, level: level);
        }
      }
    }
  }

  /// Où est cet élève dans [board] ; nul s'il n'y est plus.
  static StudentHit? locate(ClassesBoard board, String studentId) {
    for (final hit in _everyone(board)) {
      if (hit.student.id == studentId) return hit;
    }
    return null;
  }

  /// Tous les élèves de l'école qui répondent à [text], par ordre de nom.
  static List<StudentHit> inSchool(
    ClassesBoard board,
    String text, {
    required bool withPhone,
  }) {
    // Une apostrophe seule ne cherche rien.
    if (_wordsOf(text).isEmpty) return const [];
    return [
      for (final hit in _everyone(board))
        if (matches(hit.student, text, withPhone: withPhone)) hit,
    ]..sort((a, b) => byName(a.student, b.student));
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
      final plain = char.trim().isEmpty ? ' ' : _fold(char);
      folded.write(plain);
      origin.addAll(List.filled(plain.length, i));
    }
    final haystack = folded.toString();
    final hit = List.filled(source.length, false);
    for (final word in _wordsOf(text)) {
      for (
        var at = haystack.indexOf(word);
        at >= 0;
        at = haystack.indexOf(word, at + 1)
      ) {
        hit.fillRange(origin[at], origin[at + word.length - 1] + 1, true);
      }
    }
    // Un accent décomposé suit sa lettre.
    for (var i = 1; i < hit.length; i++) {
      if (hit[i - 1] && _mark.hasMatch(source[i])) hit[i] = true;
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
