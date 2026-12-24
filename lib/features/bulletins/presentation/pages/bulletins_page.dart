import 'dart:async';

import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/preview/bulletins_preview_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_address.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_feedback.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/dialogs/bulletins_seal_dialog.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Résultats ▸ Bulletins (spec Bulletins v1) : une classe, les étapes de
/// l'année et leur scellement, ce qui manque avant de sceller, la remise des
/// bulletins scellés, la liste et la page d'un bulletin. La classe, l'étape
/// et le bulletin ouvert vivent dans l'adresse ([BulletinsAddress]).
class BulletinsPage extends StatefulWidget {
  const BulletinsPage({super.key});

  @override
  State<BulletinsPage> createState() => _BulletinsPageState();
}

class _BulletinsPageState extends State<BulletinsPage>
    implements BulletinsGestures {
  GoRouter? _router;
  bool _started = false;

  /// Le bulletin ouvert : l'id du bulletin scellé, ou celui de l'élève.
  String? _rowKey;

  /// L'aperçu demandé par l'adresse, tant que ses lignes ne sont pas là.
  String? _pendingPreview;
  bool _previewOpen = false;

  /// Les lignes de la case affichée (toutes, avant filtre).
  List<BulletinRow> _rows = const [];

  @override
  String? get openRowKey => _rowKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router = LocationQuery.ownedBy(context);
    if (_started) return;
    _started = true;
    final address = BulletinsAddress.of(_router);
    if (address == null) return;
    _rowKey = address.rowKey;
    _pendingPreview = address.previewKey;
    unawaited(
      context.read<BulletinsCubit>().open(
        address.classroomId,
        selectedId: address.uniteId,
      ),
    );
  }

  // ── L'adresse ───────────────────────────────────────────────────────────

  /// Sans entrée d'historique : Précédent quitte l'écran.
  void _write() {
    final router = _router;
    if (router == null) return;
    final state = context.read<BulletinsCubit>().state;
    Router.neglect(
      context,
      () => LocationQuery.write(
        router,
        BulletinsAddress.values(
          state.classroomId,
          state.selectedId,
          rowKey: _rowKey,
          previewKey:
              _pendingPreview ?? context.read<BulletinPreviewCubit>().state.key,
        ),
      ),
    );
  }

  // ── Les gestes ──────────────────────────────────────────────────────────

  @override
  void classroom(String id) {
    if (id == context.read<BulletinsCubit>().state.classroomId) return;
    context.read<ClotureCubit>().dismiss();
    context.read<BulletinsViewCubit>().reset();
    context.read<BulletinsCibleCubit>().reset();
    setState(() => _rowKey = null);
    unawaited(context.read<BulletinsCubit>().open(id));
  }

  @override
  void select(String unitId) {
    context.read<BulletinsViewCubit>().reset();
    setState(() => _rowKey = null);
    unawaited(context.read<BulletinsCubit>().select(unitId));
  }

  @override
  Future<void> seal() async {
    final state = context.read<BulletinsCubit>().state;
    final unite = state.selected;
    final classroomId = state.classroomId;
    if (unite == null || classroomId == null) return;
    final l10n = AppLocalizations.of(context)!;
    final cible = context.read<BulletinsCibleCubit>().state;
    final confirmed = await BulletinsSealDialog.show(
      context,
      BulletinsSealDialog(
        classe: BulletinsBody.classLabel(context, classroomId),
        etape: BulletinsFormat.unite(l10n, unite),
        total: cible.preparation?.total ?? cible.results?.eleves.length ?? 0,
        preparation: cible.preparation,
      ),
    );
    if (confirmed != true || !mounted) return;
    unawaited(
      context.read<ClotureCubit>().cloturer(unite.cibleDe(classroomId)),
    );
  }

  @override
  void openEntry() => context.go(
    AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
  );

  @override
  void openDashboard() => context.go(
    AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsTableauId),
  );

  BulletinPrintRequest? _classRequest({List<String>? studentIds}) {
    final state = context.read<BulletinsCubit>().state;
    final unite = state.selected;
    final classroomId = state.classroomId;
    if (unite == null || classroomId == null) return null;
    return BulletinPrintRequest.classe(
      unite.cibleDe(classroomId),
      studentIds: studentIds,
      provisoire: unite.etat != BulletinUniteEtat.scellee,
    );
  }

  @override
  void printClass() {
    final request = _classRequest();
    if (request != null) {
      unawaited(context.read<BulletinPrintCubit>().request(request));
    }
  }

  /// Ctrl+P : le bulletin ouvert, sinon la classe, sous les mêmes conditions
  /// que les boutons. Rien sous une fenêtre.
  void _printShortcut() {
    if (_previewOpen ||
        _rows.isEmpty ||
        context.read<BulletinPrintCubit>().state.busy != null) {
      return;
    }
    final open = BulletinsRows.find(_rows, _rowKey);
    if (open != null) {
      printRow(open);
    } else if (!context.read<ClotureCubit>().state.busy) {
      printClass();
    }
  }

  @override
  void printSelection(List<BulletinRow> rows) {
    final ids = [for (final r in rows) ?r.studentId];
    // Toute la classe cochée : le PDF de classe, sans liste — le serveur
    // borne `studentIds` à 100 (contrat §3.1).
    final all = ids.length >= _rows.length;
    if (!all && ids.length > AppConstants.bulletinsBatchMax) {
      AppSnackBar.showWarning(
        context,
        AppLocalizations.of(
          context,
        )!.bulletinsPrintTooMany(AppConstants.bulletinsBatchMax),
      );
      return;
    }
    final request = _classRequest(studentIds: all ? null : ids);
    if (request != null && ids.isNotEmpty) {
      unawaited(context.read<BulletinPrintCubit>().request(request));
    }
  }

  @override
  void printRow(BulletinRow row) {
    final state = context.read<BulletinsCubit>().state;
    final unite = state.selected;
    final classroomId = state.classroomId;
    final bulletin = row.bulletin;
    final studentId = row.studentId;
    final BulletinPrintRequest? request = bulletin != null
        ? BulletinPrintRequest.eleve(bulletin)
        : unite == null || classroomId == null || studentId == null
        ? null
        : BulletinPrintRequest.provisoire(
            cible: unite.cibleDe(classroomId),
            cibleKey: unite.cibleKey,
            studentId: studentId,
          );
    if (request != null) {
      unawaited(context.read<BulletinPrintCubit>().request(request));
    }
  }

  @override
  void deliver(List<String> bulletinIds) =>
      unawaited(context.read<BulletinsRemiseCubit>().remettre(bulletinIds));

  @override
  void cancelDelivery(List<String> bulletinIds) =>
      unawaited(context.read<BulletinsRemiseCubit>().annuler(bulletinIds));

  @override
  void previewRow(BulletinRow row) {
    _pendingPreview = null;
    final state = context.read<BulletinsCubit>().state;
    final unite = state.selected;
    final classroomId = state.classroomId;
    if (unite == null || classroomId == null) return;
    unawaited(
      context.read<BulletinPreviewCubit>().open(
        row,
        classroomId: classroomId,
        cibleKey: unite.cibleKey,
      ),
    );
    _write();
    if (!_previewOpen) unawaited(_showPreview(classroomId));
  }

  Future<void> _showPreview(String classroomId) async {
    _previewOpen = true;
    final open = await BulletinsPreviewDialog.show(
      context,
      classe: BulletinsBody.classLabel(context, classroomId),
      gestures: this,
      rights: BulletinsBody.rightsOf(context),
    );
    _previewOpen = false;
    if (!mounted) return;
    context.read<BulletinPreviewCubit>().clear();
    if (open != null) {
      openRow(open);
    } else {
      _write();
    }
  }

  @override
  void openRow(BulletinRow row) {
    setState(() => _rowKey = row.key);
    _write();
    _loadDocument(row);
  }

  @override
  void closeRow() {
    setState(() => _rowKey = null);
    _write();
  }

  @override
  void retryDocument(BulletinRow row) {
    context.read<BulletinDocumentCubit>().forget();
    _loadDocument(row);
  }

  void _loadDocument(BulletinRow row) {
    final state = context.read<BulletinsCubit>().state;
    final unite = state.selected;
    final classroomId = state.classroomId;
    if (unite == null || classroomId == null) return;
    unawaited(
      context.read<BulletinDocumentCubit>().open(
        row,
        cible: unite.cibleDe(classroomId),
        cibleKey: unite.cibleKey,
      ),
    );
  }

  /// Un bulletin pris à l'adresse s'ouvre quand ses lignes sont là.
  void _syncDocument(List<BulletinRow> rows) {
    _rows = rows;
    if (!mounted) return;
    // Au scellement, la clé d'une ligne passe de l'élève au bulletin ; et une
    // ligne peut disparaître de la liste relue.
    final previewed = context.read<BulletinPreviewCubit>().state.key;
    if (_previewOpen && previewed != null && rows.isNotEmpty) {
      final row = BulletinsRows.find(rows, previewed);
      if (row == null) {
        context.read<BulletinPreviewCubit>().clear();
      } else if (row.key != previewed) {
        previewRow(row);
      }
    }
    if (_pendingPreview case final pending? when rows.isNotEmpty) {
      _pendingPreview = null;
      final row = BulletinsRows.find(rows, pending);
      row == null ? _write() : previewRow(row);
    }
    final key = _rowKey;
    if (key == null) return;
    final row = BulletinsRows.find(rows, key);
    final unite = context.read<BulletinsCubit>().state.selected;
    if (row == null || unite == null) return;
    if (row.key != key) {
      _rowKey = row.key;
      _write();
    }
    if (context.read<BulletinDocumentCubit>().covers(row, unite.cibleKey)) {
      return;
    }
    _loadDocument(row);
  }

  // ── Les écoutes ─────────────────────────────────────────────────────────

  void _askCible(BulletinsState state) {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    final unite = state.selected;
    final classroomId = state.classroomId;
    if (year == null || unite == null || classroomId == null) return;
    unawaited(
      context.read<BulletinsCibleCubit>().load((
        academicYearId: year,
        classroomId: classroomId,
        unite: unite,
      )),
    );
  }

  void _attach(BulletinsState state) {
    final classroomId = state.classroomId;
    final unite = state.unites.enCours;
    final enCours = unite?.clotureEnCours;
    if (classroomId == null || unite == null || enCours == null) return;
    context.read<ClotureCubit>().suivre(unite.cibleDe(classroomId), enCours);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (p, c) =>
              p.status != c.status &&
              c.status == AcademicYearContextLoadStatus.success,
          listener: (context, state) {
            context.read<ClassroomOfflineBloc>().add(
              OfflineClassroomsRequested(
                academicYearId: state.context!.academicYear.id,
              ),
            );
            _askCible(context.read<BulletinsCubit>().state);
          },
        ),
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (p, c) =>
              c.classroomId != null &&
              (p.selectedId != c.selectedId || p.classroomId != c.classroomId),
          listener: (context, _) => _write(),
        ),
        // La case choisie, ou son état, change : ses résultats et ce qui
        // lui manque se relisent.
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (p, c) =>
              c.status == BulletinsStatus.ready && p.selected != c.selected,
          listener: (context, state) => _askCible(state),
        ),
        // Une autre classe ou une autre étape : le bulletin gardé en mémoire
        // (clé = l'élève, la même d'une étape à l'autre) ne vaut plus.
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (p, c) =>
              p.classroomId != c.classroomId || p.selectedId != c.selectedId,
          listener: (context, _) {
            context.read<BulletinDocumentCubit>().forget();
            context.read<BulletinPreviewCubit>().clear();
          },
        ),
        BlocListener<BulletinsCubit, BulletinsState>(
          listenWhen: (p, c) => p.unites != c.unites,
          listener: (context, state) => _attach(state),
        ),
        // Quelle que soit l'issue d'une clôture, l'état se relit : une
        // clôture coupée a pu sceller une partie de la classe.
        BlocListener<ClotureCubit, ClotureState>(
          listenWhen: (p, c) => p.busy && !c.busy,
          listener: (context, state) {
            if (state.status == ClotureStatus.idle) return;
            unawaited(context.read<BulletinsCubit>().reload());
          },
        ),
        BlocListener<BulletinPrintCubit, BulletinPrintState>(
          listenWhen: (p, c) =>
              p.serial != c.serial ||
              ((c.error != null || c.refus != null) && p.busy != c.busy),
          listener: BulletinsFeedback.onPrint,
        ),
        BlocListener<BulletinsRemiseCubit, BulletinsRemiseState>(
          listenWhen: (p, c) => p.serial != c.serial,
          listener: (context, state) {
            BulletinsFeedback.onRemise(context, state);
            // Un échec garde la sélection : on la relance sans tout recocher.
            if (state.error == null) {
              context.read<BulletinsViewCubit>().clearSelection();
            }
            unawaited(context.read<BulletinsCubit>().reloadList());
          },
        ),
      ],
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: () {
          // Un provisoire ouvert se recalcule ; une pièce scellée revient de
          // la tablette.
          context.read<BulletinDocumentCubit>().forget();
          unawaited(context.read<BulletinsCubit>().reload());
          unawaited(context.read<BulletinsCibleCubit>().reload());
        },
        child: PageActionShortcut(
          action: PageAction.print,
          onInvoke: _printShortcut,
          child: BulletinsBody(gestures: this, onRows: _syncDocument),
        ),
      ),
    );
  }
}
