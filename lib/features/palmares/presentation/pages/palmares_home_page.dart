import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/sheet/palmares_sheet_dialog.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_body.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_scope.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_location.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Palmarès — **la liste officielle d'une classe**, prête à
/// proclamer, à imprimer et à remettre, avec ses prix et sa feuille de cotes.
/// Tout est calculé par le serveur (règle 14), sur la question de l'adresse :
/// classe, temps, onglet, élève ouvert.
class PalmaresHomePage extends StatelessWidget {
  const PalmaresHomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PalmaresHomeScope(child: PalmaresHomeView());
}

/// La vue, sous des blocs fournis par l'appelant (la page, ou un test).
class PalmaresHomeView extends StatefulWidget {
  const PalmaresHomeView({super.key});

  @override
  State<PalmaresHomeView> createState() => _PalmaresHomeViewState();
}

class _PalmaresHomeViewState extends State<PalmaresHomeView> {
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

  /// La fenêtre suit la question : un élève l'ouvre, plus d'élève la ferme.
  Future<void> _openSheet() async {
    final sheet = context.read<PalmaresSheetCubit>();
    if (_sheetOpen || sheet.state.question == null) return;
    _sheetOpen = true;
    await PalmaresSheetDialog.show(context);
    _sheetOpen = false;
    if (!sheet.isClosed && sheet.state.question != null) sheet.clear();
  }

  /// L'élève ouvert suit le temps de la page : la cible par défaut n'est
  /// connue qu'à la réponse.
  void _followCible(BuildContext context, PalmaresProclamationState state) {
    final sheet = context.read<PalmaresSheetCubit>();
    final question = sheet.state.question;
    final cible = state.proclamation?.entete.base.cibleKey;
    if (question == null || cible == null || question.cibleKey == cible) return;
    unawaited(
      sheet.open((
        classroomId: question.classroomId,
        studentId: question.studentId,
        cibleKey: cible,
      )),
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
    unawaited(PalmaresLocation.ask(context, PalmaresLocation.opening(context)));
  }

  /// Rafraîchir relit le bandeau et l'onglet ouvert ; les autres onglets se
  /// reliront à leur ouverture.
  Future<void> _refresh() async {
    final tab = context.read<PalmaresViewCubit>().state.tab;
    final grid = context.read<PalmaresGridCubit>();
    final leaders = context.read<PalmaresLeadersCubit>();
    final branches = context.read<PalmaresBranchesCubit>();
    final reads = <Future<void>>[
      context.read<PalmaresProclamationCubit>().retry(),
    ];
    void read(PalmaresTab of, PalmaresFetchCubit<Object?, Object?> cubit) =>
        tab == of ? reads.add(cubit.retry()) : cubit.forget();
    read(PalmaresTab.grid, grid);
    read(PalmaresTab.prizes, leaders);
    read(PalmaresTab.prizes, branches);
    await Future.wait(reads);
  }

  /// Une pièce reçue s'ouvre une fois ; un refus se dit sans quitter la page.
  Future<void> _onPrinted(BuildContext context, PalmaresPrintState s) async {
    final l10n = AppLocalizations.of(context)!;
    final failure = s.failure;
    if (failure != null) {
      AppSnackBar.showError(context, switch (failure) {
        NetworkFailure() => l10n.rclDocumentOffline,
        TooManyRequestsFailure() => l10n.rclDocumentBusy,
        UnauthorizedFailure() => l10n.rclDocumentForbidden,
        _ => l10n.rclDocumentFailed,
      });
      return;
    }
    final document = s.document;
    if (document == null) return;
    await showEteeloDocumentViewer(
      context,
      title: s.title ?? l10n.palmaresTitle,
      document: document,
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
        BlocListener<PalmaresProclamationCubit, PalmaresProclamationState>(
          listenWhen: (p, c) => c.status == PalmaresLoadStatus.success,
          listener: _followCible,
        ),
        BlocListener<PalmaresSheetCubit, PalmaresSheetState>(
          listenWhen: (p, c) => p.question == null && c.question != null,
          listener: (_, _) => unawaited(_openSheet()),
        ),
        BlocListener<PalmaresPrintCubit, PalmaresPrintState>(
          listenWhen: (p, c) => p.ticket != c.ticket,
          listener: (context, s) => unawaited(_onPrinted(context, s)),
        ),
      ],
      child: PalmaresLocation(
        child: PageRefreshScope(
          onRefresh: _refresh,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PalmaresHomeBody(onContactAdmin: _contactAdmin),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
