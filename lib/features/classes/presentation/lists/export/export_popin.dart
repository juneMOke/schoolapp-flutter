import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_options.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/lists_download.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'on peut mettre dans le document.
class ExportScope {
  /// « Primaire », « 1ère primaire A », « Toute l'école ».
  final String name;

  /// Dans l'ordre affiché : celui des pages et des onglets.
  final List<BoardClass> classes;

  const ExportScope(this.name, this.classes);
}

typedef ExportResult = ({
  PrintableDocument document,
  String name,
  ClassListFormat format,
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
    ExportPopin(env: env, scopes: scopes, school: school),
  );

  @override
  State<ExportPopin> createState() => _ExportPopinState();
}

class _ExportPopinState extends State<ExportPopin> {
  late var _options = ClassListOptions.initial(personal: widget.env.personal);
  var _scope = 0;
  var _previewing = false;
  var _busy = false;
  String? _problem;

  /// Un autre document occupe le serveur : le bouton propose de réessayer.
  var _serverBusy = false;

  ExportScope get _chosen => widget.scopes[_scope];
  List<BoardClass> get _classes => _options.printable(_chosen.classes);

  void _change(VoidCallback change) => setState(() {
    change();
    _problem = null;
    _serverBusy = false;
  });

  Future<void> _download() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final classes = _classes;
    final blocked = ListsDownload.obstacle(context, l10n, classes.length);
    if (blocked != null) {
      setState(() => _problem = blocked);
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
      _serverBusy = false;
    });
    final result = await getIt<ClassListsRepository>().download(
      ClassListRequest(
        academicYearId: widget.env.academicYearId,
        classroomIds: [for (final c in classes) c.id],
        options: _options,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _busy = false;
        _problem = ListsDownload.message(l10n, failure);
        _serverBusy = failure is TooManyRequestsFailure;
      }),
      (document) {
        // Libérée avant de se fermer : verrouillée, elle refuserait.
        setState(() => _busy = false);
        Navigator.of(context).pop((
          document: document,
          name: _chosen.name,
          format: _options.format,
        ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = _classes;
    final students = classes.fold(
      0,
      (sum, c) => sum + _options.rowsOf(c).length,
    );
    final options = ExportOptionsForm(
      env: widget.env,
      scopes: widget.scopes,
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
      overtitle: l10n.clsListExportFor(_chosen.name, students).toUpperCase(),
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
            _Problem(problem),
        ],
      ),
      actions: [
        if (narrow && _previewing)
          KubaButton(
            label: l10n.clsListPreviousStep,
            icon: Icons.arrow_back,
            tone: KubaButtonTone.outline,
            onPressed: _busy ? null : () => setState(() => _previewing = false),
          )
        else
          KubaButton(
            label: l10n.clsListCancel,
            tone: KubaButtonTone.outline,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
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

/// Pourquoi le document n'est pas parti ; dit aussi au lecteur d'écran.
class _Problem extends StatelessWidget {
  final String text;

  const _Problem(this.text);

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.clsListWaitingFill,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          const Icon(
            Icons.info_outline,
            size: AppDimensions.hrInsightIconSize,
            color: AppColors.clsListWaitingInk,
          ),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.financeInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
