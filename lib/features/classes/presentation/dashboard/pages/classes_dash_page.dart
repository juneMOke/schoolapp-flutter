import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/classes/presentation/common/class_verdicts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_screen.dart';

/// Classes ▸ Tableau de bord (v2) : combien d'élèves sont en classe, comment
/// ils se répartissent, et si l'équilibre filles / garçons tient. Lecture
/// seule.
///
/// Se monte sous `ClassesFeatureScope`, qui fournit la lecture commune.
class ClassesDashPage extends StatelessWidget {
  const ClassesDashPage({super.key});

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: BlocProvider<ClassesDashCubit>(
      create: (_) => getIt<ClassesDashCubit>(),
      child: const ClassVerdicts(child: ClassesDashScreen()),
    ),
  );
}
