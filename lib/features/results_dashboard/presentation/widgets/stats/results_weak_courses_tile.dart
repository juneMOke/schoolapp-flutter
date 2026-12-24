import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_alert_tile.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_courses_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Cours les plus faibles » (R15) : les trois plus bas. Le tableau de bord
/// ne les donne pas à l'école ni au cycle : la carte les demande alors à part.
/// Sans réponse, elle garde son lien vers la liste.
class ResultsWeakCoursesTile extends StatefulWidget {
  final ResultsDashboard dashboard;
  final bool compact;

  const ResultsWeakCoursesTile({
    super.key,
    required this.dashboard,
    required this.compact,
  });

  @override
  State<ResultsWeakCoursesTile> createState() => _ResultsWeakCoursesTileState();
}

class _ResultsWeakCoursesTileState extends State<ResultsWeakCoursesTile> {
  static const _shown = 3;

  List<(String, double?)> _asked = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_ask());
  }

  @override
  void didUpdateWidget(ResultsWeakCoursesTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dashboard == widget.dashboard) return;
    _asked = const [];
    unawaited(_ask());
  }

  Future<void> _ask() async {
    final dashboard = widget.dashboard;
    final year = context.read<ResultsDashboardCubit>().state.academicYearId;
    if (year == null || dashboard.aSurveiller.coursFaibles.isNotEmpty) return;
    final result = await getIt<ResultsDashboardRepository>().courses(
      year,
      dashboard.entete.question,
    );
    // Le périmètre a pu changer pendant la lecture.
    if (!mounted || widget.dashboard != dashboard) return;
    result.fold((_) {}, (courses) {
      setState(() {
        _asked = [
          for (final c in courses.where((c) => c.moyenne != null).take(_shown))
            (c.libelle, c.moyenne),
        ];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final given = widget.dashboard.aSurveiller.coursFaibles;
    final courses = given.isEmpty
        ? _asked
        : [for (final c in given.take(_shown)) (c.libelle, c.moyenne)];
    return ResultsAlertTile(
      compact: widget.compact,
      icon: Icons.menu_book_outlined,
      ink: AppColors.bleuArdoise,
      fill: AppColors.rdAlertBlue,
      line: AppColors.rdAlertBlueLine,
      title: l10n.rdAlertCourses,
      text: [
        for (final (label, average) in courses)
          '$label ${ResultsFormat.whole(average)} %',
      ].join(' · '),
      link: l10n.rdSeeCourses,
      onTap: () => showResultsCourses(context, widget.dashboard),
    );
  }
}
