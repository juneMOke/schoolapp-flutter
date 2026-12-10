import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/pages/class_results_body.dart';
import 'package:school_app_flutter/features/class_results/presentation/pages/class_results_feature_scope.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_documents.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_location.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Résultats par classe — **comment va cette classe, et chacun
/// de ses élèves ?** Tout est calculé par le serveur (règle 14) sur la
/// classe et la cible de l'adresse ; la fiche d'un élève est une page à
/// part, dans la même adresse (`eleve=`).
class ClassResultsPage extends StatelessWidget {
  const ClassResultsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ClassResultsFeatureScope(child: ClassResultsView());
}

/// La vue, sous des blocs fournis par l'appelant (la page, ou un test).
class ClassResultsView extends StatefulWidget {
  const ClassResultsView({super.key});

  @override
  State<ClassResultsView> createState() => _ClassResultsViewState();
}

class _ClassResultsViewState extends State<ClassResultsView> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _onYear(context, context.read<AcademicYearContextBloc>().state);
  }

  /// L'année connue : les classes pour les listes, puis la question de
  /// l'adresse (un F5 la retrouve).
  void _onYear(BuildContext context, AcademicYearContextState state) {
    final year = state.context?.academicYear.id;
    if (year == null) return;
    context.read<ClassroomOfflineBloc>().add(
      OfflineClassroomsRequested(academicYearId: year),
    );
    unawaited(
      ClassResultsLocation.ask(context, ClassResultsLocation.opening(context)),
    );
  }

  static String _today(BuildContext context, String? raw) {
    if (raw == null) return '—';
    final day = DateTime.tryParse(raw);
    return day == null ? raw : ResultsFormat.day(context, day);
  }

  /// La fiche suit la cible de la page : ses listes sont les mêmes (C19).
  void _followCible(BuildContext context) {
    final results = context.read<ClassResultsCubit>().state.results;
    final sheet = context.read<ClassResultsSheetCubit>();
    final question = sheet.state.question;
    if (results == null || question == null) return;
    final shown = question.cibleKey ?? sheet.state.sheet?.entete.cibleKey;
    final target = results.entete.cibleKey;
    if (shown == null || shown == target) return;
    if (question.classroomId != results.entete.classroomId) return;
    unawaited(
      sheet.load((
        classroomId: question.classroomId,
        studentId: question.studentId,
        cibleKey: target,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (p, c) =>
              p.context?.academicYear.id != c.context?.academicYear.id,
          listener: _onYear,
        ),
        BlocListener<ClassResultsCubit, ClassResultsState>(
          listenWhen: (p, c) =>
              c.status == ClassResultsStatus.success &&
              p.results?.entete.cibleKey != c.results?.entete.cibleKey,
          listener: (context, _) => _followCible(context),
        ),
        BlocListener<ClassResultsSheetCubit, ClassResultsSheetState>(
          listenWhen: (p, c) => p.sheet != c.sheet && c.sheet != null,
          listener: (context, _) => _followCible(context),
        ),
        BlocListener<ClassResultsDocumentsCubit, ClassResultsDocumentsState>(
          listenWhen: (p, c) => p.ticket != c.ticket,
          listener: (context, state) =>
              unawaited(showClassResultsDocument(context, state)),
        ),
      ],
      child: ClassResultsLocation(
        child: TreasuryRefreshScope(
          onRefresh: () => context.read<ClassResultsCubit>().retry(),
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocBuilder<ClassResultsCubit, ClassResultsState>(
                  buildWhen: (p, c) => p.results?.entete != c.results?.entete,
                  builder: (context, state) {
                    final header = state.results?.entete;
                    return EteeloPageHeader(
                      eyebrow: l10n.rclEyebrow,
                      title: l10n.rclTitle,
                      subtitle: header == null
                          ? l10n.rtbPageSubtitleNoYear
                          : l10n.rclSubtitle(
                              header.anneeScolaire,
                              _today(context, header.aujourdhui),
                              header.seuil,
                            ),
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.spacingL),
                const ClassResultsBody(),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
