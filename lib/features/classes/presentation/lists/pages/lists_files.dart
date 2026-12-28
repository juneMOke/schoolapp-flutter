import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/lists_download.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les documents de l'écran : le bouton rapide d'une carte et la fenêtre de
/// téléchargement.
mixin ListsFiles<T extends StatefulWidget> on State<T> {
  ClassesBoard get board;
  ListsEnv get env;

  /// L'accueil est montré, pas une classe.
  bool get atHome;

  /// Le document rapide d'une carte, en préparation.
  bool _preparing = false;

  /// Un seul document rapide à la fois : le serveur les compose un par un.
  Future<void> quick(
    BuildContext context,
    BoardClass classroom,
    ClassListFormat format, {
    required VoidCallback onRetry,
  }) async {
    if (_preparing) {
      AppSnackBar.showInfo(
        context,
        AppLocalizations.of(context)!.clsListOneAtATime,
      );
      return;
    }
    _preparing = true;
    try {
      await ListsDownload.quick(
        context,
        env,
        classroom,
        format,
        onRetry: onRetry,
        isHere: () => mounted && atHome && _onTop(context),
      );
    } finally {
      _preparing = false;
    }
  }

  /// Rien par-dessus la page, dans son navigateur ni dans ceux qui la portent.
  static bool _onTop(BuildContext context) {
    BuildContext? place = context;
    while (place != null) {
      final route = ModalRoute.of(place);
      if (route == null) return true;
      if (!route.isCurrent) return false;
      place = route.navigator?.context;
    }
    return true;
  }

  Future<void> exportScope(
    BuildContext context,
    BoardCycle cycle,
    BoardLevel? level,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final levels = level == null ? cycle.levels : [level];
    return export(context, [
      ExportScope(level?.name ?? ListsText.cycle(l10n, cycle), [
        for (final l in levels)
          for (final c in l.classes) c.id,
      ]),
      ExportScope(l10n.clsListWholeSchool, [
        for (final c in board.classes) c.id,
      ]),
    ]);
  }

  Future<void> export(BuildContext context, List<ExportScope> scopes) async {
    final identity = context.read<SchoolIdentityCubit?>()?.state;
    final result = await ExportPopin.open(
      context,
      env: env,
      scopes: scopes,
      school: ExportSchool(school: identity?.school, logo: identity?.logo),
    );
    if (result == null || !context.mounted) return;
    await ListsDownload.show(
      context,
      env,
      result.document,
      result.name,
      result.format,
      changed: result.changed,
    );
  }
}
