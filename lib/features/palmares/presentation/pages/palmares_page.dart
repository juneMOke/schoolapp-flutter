import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/classes/presentation/helpers/classes_list_page_helpers.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/selection/cote_selection_card.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_scope_bar.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_zone.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/periodes_scolaires_bloc.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/periodes_scolaires_event.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/periodes_scolaires_state.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Palmarès : une classe, une portée (année, période, étape), le
/// classement calculé par le serveur, et son PDF sur la même question. La
/// question vit dans l'adresse ([PalmaresAddress]).
class PalmaresPage extends StatefulWidget {
  const PalmaresPage({super.key});

  @override
  State<PalmaresPage> createState() => _PalmaresPageState();
}

class _PalmaresPageState extends State<PalmaresPage> {
  GoRouter? _router;
  bool _started = false;
  String? _addressClassroomId;
  int _openCount = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router = LocationQuery.ownedBy(context);
    if (_started) return;
    _started = true;
    final query = PalmaresAddress.queryOf(_router);
    if (query == null) return;
    _addressClassroomId = query.classroomId;
    // L'adresse porte déjà la question : rien à y réécrire pendant la mise en
    // place.
    _ask(query, fromAddress: true);
  }

  void _ask(PalmaresQuery query, {bool fromAddress = false}) {
    // Chaque question replie la carte de sélection sur son résumé.
    _openCount++;
    if (!fromAddress) setState(() {});
    final periodes = context.read<PeriodesScolairesBloc>();
    if (context.read<PalmaresCubit>().state.query?.classroomId !=
        query.classroomId) {
      periodes.add(PeriodesScolairesRequested(classroomId: query.classroomId));
    }
    unawaited(context.read<PalmaresCubit>().load(query));
    if (!fromAddress) _write(PalmaresAddress.of(query));
  }

  void _open(OfflineClassroom classroom) =>
      _ask(PalmaresQuery(classroomId: classroom.id));

  void _changeScope(PalmaresPortee portee, String? id) {
    final current = context.read<PalmaresCubit>().state.query;
    if (current == null) return;
    _ask(
      PalmaresQuery(classroomId: current.classroomId, portee: portee, id: id),
    );
  }

  /// Une classe par étape n'a pas de palmarès de période (le serveur le
  /// refuse) : une adresse qui en demande un retombe sur l'année.
  void _leavePeriodeIfByStep(
    BuildContext context,
    PeriodesScolairesState periodes,
  ) {
    final query = context.read<PalmaresCubit>().state.query;
    if (query?.portee != PalmaresPortee.periode) return;
    if (!periodes.periodes.any((p) => p.unite.parEtape)) return;
    _changeScope(PalmaresPortee.annee, null);
  }

  void _close() {
    context.read<PalmaresCubit>().reset();
    _write(PalmaresAddress.of(null));
  }

  /// Sans entrée d'historique : Précédent quitte l'écran.
  void _write(Map<String, String?> values) {
    final router = _router;
    if (router == null) return;
    Router.neglect(context, () => LocationQuery.write(router, values));
  }

  Future<void> _showDocument(BuildContext context, PalmaresState state) async {
    final document = state.document;
    if (document == null) return;
    final l10n = AppLocalizations.of(context)!;
    await showEteeloDocumentViewer(
      context,
      title: l10n.palmaresTitle,
      document: document,
    );
  }

  /// Un PDF reçu s'ouvre une fois ; un refus se dit sans quitter le tableau.
  void _onDocumentChanged(BuildContext context, PalmaresState state) {
    if (state.documentError != null) {
      final l10n = AppLocalizations.of(context)!;
      AppSnackBar.showError(context, switch (state.documentError) {
        ResultatsErrorType.forbidden => l10n.resultatsDocumentForbidden,
        ResultatsErrorType.busy => l10n.resultatsDocumentBusy,
        _ => l10n.palmaresPrintFailed,
      });
      return;
    }
    unawaited(_showDocument(context, state));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == AcademicYearContextLoadStatus.success,
      listener: (context, state) => context.read<ClassroomOfflineBloc>().add(
        OfflineClassroomsRequested(
          academicYearId: state.context!.academicYear.id,
        ),
      ),
      child: BlocListener<PalmaresCubit, PalmaresState>(
        listenWhen: (previous, current) =>
            previous.documentSerial != current.documentSerial ||
            (current.documentError != null &&
                previous.documentError != current.documentError),
        listener: _onDocumentChanged,
        child: BlocListener<PeriodesScolairesBloc, PeriodesScolairesState>(
          listenWhen: (previous, current) =>
              previous.periodes != current.periodes,
          listener: _leavePeriodeIfByStep,
          child: Builder(builder: _content),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final yearContext = context.watch<AcademicYearContextBloc>().state.context;
    final classrooms = context.watch<ClassroomOfflineBloc>().state;
    final cycleOptions = yearContext == null
        ? const <ClassesListCycleOption>[]
        : ClassesListPageHelpers.buildCycleOptions(
            yearContext.schoolLevelGroups,
            classrooms.classrooms,
          );
    final cubit = context.read<PalmaresCubit>();
    return AppPageBackground(
      width: PageContentWidth.wide,
      scrollable: true,
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: cubit.retry,
        child: PageActionShortcut(
          action: PageAction.print,
          onInvoke: cubit.requestPdf,
          child: BlocBuilder<PalmaresCubit, PalmaresState>(
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.query != current.query,
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _selection(context, state, cycleOptions, classrooms),
                const SizedBox(height: AppSpacing.md),
                PalmaresZone(onChangeClass: _close),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selection(
    BuildContext context,
    PalmaresState state,
    List<ClassesListCycleOption> cycleOptions,
    ClassroomOfflineState classrooms,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final query = state.query;
    return BlocBuilder<PeriodesScolairesBloc, PeriodesScolairesState>(
      builder: (context, periodes) {
        final opened = query != null && state.status != PalmaresStatus.idle;
        // Les périodes absentes (en route, en échec) : le nom que le serveur
        // donne à la portée, plutôt qu'« Année » par défaut.
        final scope = query == null
            ? ''
            : PalmaresScopeBar.label(
                    l10n,
                    periodes.periodes,
                    query.portee,
                    query.id,
                  ) ??
                  state.palmares?.entete.porteeLibelle ??
                  '';
        final name =
            classrooms.classrooms
                .where((c) => c.id == query?.classroomId)
                .firstOrNull
                ?.name ??
            '';
        return CoteSelectionCard(
          cycleOptions: cycleOptions,
          initialClassroomId: _addressClassroomId,
          isOpening: state.status == PalmaresStatus.loading,
          onOpen: _open,
          openCount: _openCount,
          eyebrow: l10n.palmaresEyebrow,
          title: l10n.palmaresTitle,
          openLabel: l10n.palmaresOpen,
          openIcon: Icons.emoji_events_outlined,
          summary: !opened
              ? null
              : name.isEmpty
              ? scope
              : l10n.palmaresSelectionSummary(name, scope),
          scopeBar: !opened
              ? null
              : PalmaresScopeBar(
                  periodes: periodes.periodes,
                  portee: query.portee,
                  cibleId: query.id,
                  onChanged: _changeScope,
                ),
        );
      },
    );
  }
}
