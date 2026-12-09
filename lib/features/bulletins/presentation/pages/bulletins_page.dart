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
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_download_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_address.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_list_section.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_selection.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_zone.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Bulletins : une classe, ses étapes (ou périodes) et leur
/// scellement ; la clôture de la prochaine (direction) ; les bulletins
/// scellés d'une étape, à ouvrir ou imprimer — gardés sur la tablette une fois
/// ouverts. La clôture tourne sur le serveur ; l'écran suit sa progression.
/// La classe et l'étape vivent dans l'adresse ([BulletinsAddress]).
class BulletinsPage extends StatefulWidget {
  const BulletinsPage({super.key});

  @override
  State<BulletinsPage> createState() => _BulletinsPageState();
}

class _BulletinsPageState extends State<BulletinsPage> {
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
    final address = BulletinsAddress.of(_router);
    if (address == null) return;
    _addressClassroomId = address.classroomId;
    _openCount++;
    unawaited(
      context.read<BulletinsCubit>().open(
        address.classroomId,
        selectedId: address.uniteId,
      ),
    );
  }

  void _open(OfflineClassroom classroom) {
    setState(() => _openCount++);
    context.read<ClotureCubit>().dismiss();
    unawaited(context.read<BulletinsCubit>().open(classroom.id));
    _write(BulletinsAddress.values(classroom.id, null));
  }

  void _close() {
    context.read<ClotureCubit>().dismiss();
    context.read<BulletinsCubit>().reset();
    _write(BulletinsAddress.values(null, null));
  }

  /// Sans entrée d'historique : Précédent quitte l'écran.
  void _write(Map<String, String?> values) {
    final router = _router;
    if (router == null) return;
    Router.neglect(context, () => LocationQuery.write(router, values));
  }

  void _attach(BuildContext context, BulletinsState state) {
    final classroomId = state.classroomId;
    final unite = state.unites.enCours;
    final enCours = unite?.clotureEnCours;
    if (classroomId == null || unite == null || enCours == null) return;
    context.read<ClotureCubit>().suivre(unite.cibleDe(classroomId), enCours);
  }

  void _onDownloadIssue(BuildContext context, BulletinsDownloadState state) {
    final l10n = AppLocalizations.of(context)!;
    AppSnackBar.showError(context, switch (state.issue) {
      BulletinsDownloadIssue.offline => l10n.bulletinsDownloadOffline(
        state.held,
        state.total,
      ),
      BulletinsDownloadIssue.busy => l10n.resultatsDocumentBusy,
      _ => l10n.bulletinsDownloadFailed,
    });
  }

  void _onPrint(BuildContext context, BulletinPrintState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.error != null) {
      AppSnackBar.showError(
        context,
        state.nothingSealed
            ? l10n.bulletinsNothingSealed
            : switch (state.error) {
                ResultatsErrorType.forbidden => l10n.resultatsDocumentForbidden,
                ResultatsErrorType.busy => l10n.resultatsDocumentBusy,
                _ => l10n.bulletinsPrintFailed,
              },
      );
      return;
    }
    final document = state.document;
    if (document == null) return;
    unawaited(
      showEteeloDocumentViewer(
        context,
        title: l10n.bulletinsViewerTitle,
        document: document,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == AcademicYearContextLoadStatus.success,
          listener: (context, state) =>
              context.read<ClassroomOfflineBloc>().add(
                OfflineClassroomsRequested(
                  academicYearId: state.context!.academicYear.id,
                ),
              ),
        ),
        // L'étape choisie suit dans l'adresse.
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (previous, current) =>
              current.classroomId != null &&
              previous.selectedId != current.selectedId,
          listener: (context, state) => _write(
            BulletinsAddress.values(state.classroomId, state.selectedId),
          ),
        ),
        // Une clôture que le serveur dit en cours (lancée avant, ou d'un
        // autre poste) : l'écran s'y rattache.
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (previous, current) => previous.unites != current.unites,
          listener: _attach,
        ),
        // La liste affichée change : recompter ce qui est sur la tablette.
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (previous, current) =>
              previous.bulletins != current.bulletins,
          listener: (context, state) =>
              context.read<BulletinsDownloadCubit>().inspect(state.bulletins),
        ),
        // Quelle que soit l'issue d'une clôture, l'état se relit : une
        // clôture coupée a pu sceller une partie de la classe, un lancement
        // sans réponse a pu démarrer une tâche.
        BlocListener<ClotureCubit, ClotureState>(
          listenWhen: (previous, current) => previous.busy && !current.busy,
          listener: (context, state) {
            if (state.status == ClotureStatus.idle) return;
            context.read<BulletinsCubit>().reload();
          },
        ),
        BlocListener<BulletinsDownloadCubit, BulletinsDownloadState>(
          listenWhen: (previous, current) =>
              current.issue != null && previous.issue != current.issue,
          listener: _onDownloadIssue,
        ),
        BlocListener<BulletinPrintCubit, BulletinPrintState>(
          listenWhen: (previous, current) =>
              previous.serial != current.serial ||
              (current.error != null && previous.busy != current.busy),
          listener: _onPrint,
        ),
      ],
      child: Builder(builder: _content),
    );
  }

  Widget _content(BuildContext context) {
    // Seul le lancement bloque l'écran : la génération, elle, tourne sur le
    // serveur et l'écran reste utilisable.
    final starting = context.select<ClotureCubit, bool>(
      (cubit) => cubit.state.status == ClotureStatus.starting,
    );
    return AppPageBackground(
      width: PageContentWidth.wide,
      scrollable: true,
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: context.read<BulletinsCubit>().reload,
        child: PageActionShortcut(
          action: PageAction.print,
          onInvoke: () => printWholeClass(context),
          child: AbsorbPointer(
            absorbing: starting,
            child: BulletinsSelection(
              initialClassroomId: _addressClassroomId,
              openCount: _openCount,
              onOpen: _open,
              builder: (classe, effectif) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  BulletinsZone(
                    classe: classe,
                    effectif: effectif,
                    onChangeClass: _close,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
