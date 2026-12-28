import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/board_lookup.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_options.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_problem.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/lists_download.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'on peut mettre dans le document.
class ExportScope {
  /// « Primaire », « 1ère primaire A », « Toute l'école ».
  final String name;

  /// Dans l'ordre affiché : celui des pages et des onglets. Des identifiants
  /// seulement : la fenêtre lit les classes telles qu'elles sont, pas telles
  /// qu'elles étaient à l'ouverture.
  final List<String> classroomIds;

  const ExportScope(this.name, this.classroomIds);
}

typedef ExportResult = ({
  PrintableDocument document,
  String name,
  ClassListFormat format,
  bool changed,
});

/// « Télécharger la liste » : les options et l'aperçu côte à côte ; en
/// étroit, l'un après l'autre. Rend le document, ou rien.
class ExportPopin extends StatefulWidget {
  final ListsEnv env;

  /// Le premier est choisi à l'ouverture.
  final List<ExportScope> scopes;
  final ExportSchool school;

  const ExportPopin({
    super.key,
    required this.env,
    required this.scopes,
    required this.school,
  });

  static Future<ExportResult?> open(
    BuildContext context, {
    required ListsEnv env,
    required List<ExportScope> scopes,
    required ExportSchool school,
  }) => showKubaPopin<ExportResult>(
    context,
    BlocProvider.value(
      value: context.read<ClassesBoardCubit>(),
      child: ExportPopin(env: env, scopes: scopes, school: school),
    ),
  );

  @override
  State<ExportPopin> createState() => _ExportPopinState();
}

class _ExportPopinState extends State<ExportPopin> {
  late var _options = ClassListOptions.initial(personal: widget.env.personal);
  var _scope = 0;
  var _previewing = false;
  String? _problem;

  /// Le téléchargement en cours, et de quoi l'abandonner.
  ClassListCancel? _running;

  /// Un autre document occupe le serveur : le bouton propose de réessayer.
  var _serverBusy = false;

  bool get _busy => _running != null;

  @override
  void dispose() {
    _running?.ask();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _problem = null;
    _serverBusy = false;
  });

  /// Rend la main tout de suite ; ce qui est déjà parti du serveur se perd.
  void _stopWaiting() {
    _running?.ask();
    setState(() => _running = null);
  }

  List<BoardClass> _printable(ClassesBoard? board) => _options.printable(
    board?.classesOf(widget.scopes[_scope].classroomIds) ?? const [],
  );

  Future<void> _download() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final boards = context.read<ClassesBoardCubit>();
    final classes = _printable(boards.state.board);
    final blocked = ListsDownload.obstacle(context, l10n, classes.length);
    if (blocked != null) {
      setState(() => _problem = blocked);
      return;
    }
    final running = ClassListCancel();
    setState(() {
      _running = running;
      _problem = null;
      _serverBusy = false;
    });
    final (:result, :changed) = await ListsDownload.fetch(
      boards,
      widget.env,
      [for (final c in classes) c.id],
      _options,
      cancel: running,
    );
    // Déjà en train de se fermer : un second `pop` emporterait la page.
    if (!mounted ||
        running.isAsked ||
        ModalRoute.of(context)?.isActive == false) {
      return;
    }
    result.fold(
      (failure) => setState(() {
        _running = null;
        _problem = ListsDownload.message(l10n, failure, boards.state.board);
        _serverBusy = failure is TooManyRequestsFailure;
      }),
      (document) {
        // Libérée avant de se fermer : verrouillée, elle refuserait.
        setState(() => _running = null);
        Navigator.of(context).pop((
          document: document,
          name: widget.scopes[_scope].name,
          format: _options.format,
          changed: changed,
        ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final board = context.watch<ClassesBoardCubit>().state.board;
    final classes = _printable(board);
    final students = classes.fold(
      0,
      (sum, c) => sum + _options.rowsOf(c).length,
    );
    final options = ExportOptionsForm(
      env: widget.env,
      scopes: [
        for (final s in widget.scopes)
          (
            name: s.name,
            classes: board?.classesOf(s.classroomIds) ?? const <BoardClass>[],
          ),
      ],
      scope: _scope,
      options: _options,
      pages: classes.length,
      onScope: (i) => _change(() => _scope = i),
      onOptions: (options) => _change(() => _options = options),
    );
    final preview = ExportPreview(
      options: _options,
      classes: classes,
      env: widget.env,
      school: widget.school,
    );
    final narrow = ListsEnv.isNarrow(context);
    return KubaPopin(
      overtitle: l10n
          .clsListExportFor(widget.scopes[_scope].name, students)
          .toUpperCase(),
      title: l10n.clsListExportTitle,
      width: AppDimensions.clsListPopinExport,
      locked: _busy,
      onSubmit: narrow && !_previewing ? null : () => unawaited(_download()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (narrow)
            EtStepSwitcher(
              stepKey: _previewing,
              forward: _previewing,
              child: _previewing ? preview : options,
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xl,
              children: [
                Expanded(child: options),
                Expanded(child: preview),
              ],
            ),
          if (_problem ??
                  (ListsEnv.watchOffline(context)
                      ? l10n.clsListOfflineDownload
                      : null)
              case final problem?)
            ExportProblem(problem),
        ],
      ),
      actions: [
        if (_busy)
          KubaButton(
            label: l10n.clsListCancelWait,
            tone: KubaButtonTone.outline,
            onPressed: _stopWaiting,
          )
        else if (narrow && _previewing)
          KubaButton(
            label: l10n.clsListPreviousStep,
            icon: Icons.arrow_back,
            tone: KubaButtonTone.outline,
            onPressed: () => setState(() => _previewing = false),
          )
        else
          KubaButton(
            label: l10n.clsListCancel,
            tone: KubaButtonTone.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        if (narrow && !_previewing)
          KubaButton(
            label: l10n.clsListSeePreview,
            icon: Icons.visibility_outlined,
            onPressed: () => setState(() => _previewing = true),
          )
        else
          KubaButton(
            label: _busy
                ? l10n.clsListPreparing
                : _serverBusy
                ? l10n.clsListRetry
                : _options.format == ClassListFormat.pdf
                ? l10n.clsListDownloadPdf
                : l10n.clsListDownloadXlsx,
            icon: _serverBusy ? Icons.refresh : Icons.file_download_outlined,
            busy: _busy,
            onPressed: _busy ? null : _download,
          ),
      ],
    );
  }
}
