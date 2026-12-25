import 'dart:async';

import 'package:url_launcher/url_launcher.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_dialog.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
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
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Résultats par classe — **comment va cette classe, et chacun
/// de ses élèves ?** Tout est calculé par le serveur (règle 14) sur la
/// classe et la cible de l'adresse ; la fiche d'un élève s'ouvre
/// en fenêtre, dans la même adresse (`eleve=`).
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
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    // Une adresse qui porte déjà un élève : la question est posée avant que
    // les écouteurs ne vivent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openSheet());
    });
  }

  /// La fenêtre suit la question : un élève l'ouvre, plus d'élève la ferme
  /// (elle s'en charge). Fermée à la main, elle vide l'adresse.
  Future<void> _openSheet() async {
    final sheet = context.read<ClassResultsSheetCubit>();
    if (_sheetOpen || sheet.state.question == null) return;
    _sheetOpen = true;
    await ClassSheetDialog.show(context);
    _sheetOpen = false;
    if (!sheet.isClosed && sheet.state.question != null) sheet.clear();
  }

  /// Changer de temps ne se voit que par le mouvement : on le dit (Q14).
  void _announce(BuildContext context, ClassResultsState state) {
    final header = state.results?.entete;
    if (header == null) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        AppLocalizations.of(context)!.rcvRanksUpdated(header.cibleLibelle),
        Directionality.of(context),
      ),
    );
  }

  Future<void> _contactAdmin() async {
    await launchUrl(Uri(scheme: 'mailto', path: AppConstants.supportEmail));
  }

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
        BlocListener<ClassResultsCubit, ClassResultsState>(
          listenWhen: (p, c) =>
              c.status == ClassResultsStatus.success &&
              p.results != null &&
              p.classroomId == c.classroomId &&
              p.generation != c.generation,
          listener: _announce,
        ),
        BlocListener<ClassResultsSheetCubit, ClassResultsSheetState>(
          listenWhen: (p, c) => p.question == null && c.question != null,
          listener: (_, _) => unawaited(_openSheet()),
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
        child: PageRefreshScope(
          onRefresh: () => context.read<ClassResultsCubit>().retry(),
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClassResultsBody(onContactAdmin: _contactAdmin),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
