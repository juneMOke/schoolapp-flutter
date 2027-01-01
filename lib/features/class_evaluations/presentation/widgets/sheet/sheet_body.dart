import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/direction_notice.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/subject_panel.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/sheet/sheet_marks.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/sheet/sheet_results.dart';

/// L'onglet choisi d'une évaluation, en lecture.
class SheetBody extends StatelessWidget {
  final EvaluationSheet data;
  final SheetTab tab;

  /// Le cours de l'évaluation, une fois lu : sa courbe de l'année.
  final CourseEvaluations? course;
  final DateTime today;
  final ValueChanged<String> onOpen;

  const SheetBody({
    super.key,
    required this.data,
    required this.tab,
    required this.course,
    required this.today,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final touch = data.marksPublished == null ? data.direction : null;
    if (touch == null) return _tab();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DirectionNotice(touch: touch),
        _tab(),
      ],
    );
  }

  Widget _tab() => switch (tab) {
    SheetTab.subject => SubjectPanel(
      sujet: EvaluationSujet(
        cadre: EvaluationCadre(
          dureeMinutes: data.minutes,
          programme: data.programme,
          consignes: data.instructions,
        ),
        questions: data.questions,
      ),
      maxPoints: data.line.maxPoints ?? 0,
      chapters: data.chapters,
      onEdit: null,
      onGive: null,
    ),
    SheetTab.results => SheetResults(
      data: data,
      course: course,
      today: today,
      onOpen: onOpen,
    ),
    SheetTab.marks => SheetMarks(data: data, today: today),
  };
}
