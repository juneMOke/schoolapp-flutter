import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/course_programme/domain/services/contenu_limits.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';

/// Un bloc en cours de saisie ; une liste s'écrit un élément par ligne.
class LessonBlockLine {
  final String id;
  final LessonBlockType type;
  final TextEditingController text;
  final TextEditingController answer;

  LessonBlockLine(this.id, this.type, {String text = '', String answer = ''})
    : text = TextEditingController(text: text),
      answer = TextEditingController(text: answer);

  factory LessonBlockLine.of(LessonBlock b) => LessonBlockLine(
    b.id,
    b.type,
    text: b.type == LessonBlockType.list ? b.items.join('\n') : b.text,
    answer: b.answer ?? '',
  );

  LessonBlock get block {
    final value = text.text.trim();
    final reply = answer.text.trim();
    return type == LessonBlockType.list
        ? LessonBlock(
            id: id,
            type: type,
            items: [
              for (final line in value.split('\n'))
                if (line.trim().isNotEmpty) line.trim(),
            ],
          )
        : LessonBlock(
            id: id,
            type: type,
            text: value,
            answer: type == LessonBlockType.exercise && reply.isNotEmpty
                ? reply
                : null,
          );
  }

  void dispose() {
    text.dispose();
    answer.dispose();
  }
}

/// Le contenu d'une leçon pendant la saisie. Prévient à chaque changement ;
/// l'éditeur choisit quand il l'enregistre.
class LessonContentDraft extends ChangeNotifier {
  /// Les bornes du serveur, pour une liste.
  static const int maxItems = 100;
  static const int maxItemLength = 2000;

  final String Function() _newId;
  final List<LessonBlockLine> lines;
  ({LessonBlockLine line, int index})? _removed;

  LessonContentDraft(
    List<LessonBlock> blocks, {
    required String Function() newId,
  }) : _newId = newId,
       lines = [for (final b in blocks) LessonBlockLine.of(b)] {
    lines.forEach(_listen);
  }

  void _listen(LessonBlockLine line) {
    line.text.addListener(notifyListeners);
    line.answer.addListener(notifyListeners);
  }

  /// Un bloc vide ne s'enregistre pas.
  List<LessonBlock> get blocks => [
    for (final line in lines)
      if (line.block case final block when !block.isEmpty) block,
  ];

  bool get canAdd => lines.length < ContenuLimits.maxBlocs;

  bool get tooHeavy =>
      utf8.encode(jsonEncode([for (final b in blocks) b.toJson()])).length >
      ContenuLimits.maxBytes;

  bool get itemsTooLong => blocks.any(
    (b) =>
        b.items.length > maxItems ||
        b.items.any((i) => i.length > maxItemLength),
  );

  bool get hasRemoved => _removed != null;

  void add(LessonBlockType type, [String text = '']) {
    if (!canAdd) return;
    final line = LessonBlockLine(_newId(), type, text: text);
    _listen(line);
    lines.add(line);
    notifyListeners();
  }

  void move(LessonBlockLine line, int by) {
    final from = lines.indexOf(line);
    final to = from + by;
    if (from < 0 || to < 0 || to >= lines.length) return;
    lines.insert(to, lines.removeAt(from));
    notifyListeners();
  }

  void remove(LessonBlockLine line) {
    final index = lines.indexOf(line);
    if (index < 0) return;
    _removed?.line.dispose();
    _removed = (line: line, index: index);
    lines.removeAt(index);
    notifyListeners();
  }

  /// Remet le dernier bloc supprimé à sa place.
  void restore() {
    final removed = _removed;
    if (removed == null || !canAdd) return;
    _removed = null;
    lines.insert(removed.index.clamp(0, lines.length), removed.line);
    notifyListeners();
  }

  @override
  void dispose() {
    _removed?.line.dispose();
    for (final line in lines) {
      line.dispose();
    }
    super.dispose();
  }
}
