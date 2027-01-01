import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_detail_args.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/course_programme/presentation/bloc/chapitre_cubit.dart';
import 'package:school_app_flutter/features/course_programme/presentation/bloc/programme_cubit.dart';
import 'package:school_app_flutter/features/course_programme/presentation/bloc/programme_state.dart';
import 'package:school_app_flutter/features/course_programme/presentation/pages/chapitre_detail_page.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';

/// Un chapitre ouvert par la fiche v1, classe par classe, en attendant
/// l'écran Chapitre commun à toutes les classes : la première classe qui le
/// suit.
class ChapterBridgePage extends StatelessWidget {
  final TeacherCourse course;
  final ProgrammeChapter chapter;
  final VoidCallback onBack;

  const ChapterBridgePage({
    super.key,
    required this.course,
    required this.chapter,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = [
      for (final c in course.programme.classes)
        if (course.classChapter(chapter.id, c.id) case final found?) (c, found),
    ];
    if (classes.isEmpty) return ProgrammeEmptyLine(l10n.mcrPendingNote);
    final (classroom, found) = classes.first;
    return MultiBlocProvider(
      key: ValueKey(found.chapitreId),
      providers: [
        BlocProvider<ProgrammeCubit>(
          create: (_) =>
              GetIt.instance<ProgrammeCubit>(param1: found.coursId)..load(),
        ),
        BlocProvider<ChapitreCubit>(
          create: (_) =>
              GetIt.instance<ChapitreCubit>(param1: found.chapitreId)..load(),
        ),
      ],
      child: BlocBuilder<ProgrammeCubit, ProgrammeState>(
        builder: (context, state) => ChapitreDetailPage(
          cours: CoursDetailArgs(
            coursId: found.coursId,
            brancheNom: course.programme.summary.subject,
            classroomName: classroom.name,
            visual: AcademicsClassVisual.forIndex(course.toneOf(classroom)),
          ),
          titre: chapter.title,
          sousPeriodes: state.sousPeriodes,
          onOpenEvaluation: CoursNavigation.evaluationOpener(
            context,
            found.coursId,
          ),
          newId: context.read<ProgrammeCubit>().newId,
          onBack: onBack,
        ),
      ),
    );
  }
}
