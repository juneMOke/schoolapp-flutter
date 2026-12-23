import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de la page qui ouvrent quelque chose : la fenêtre d'un frais
/// (I3, I4) et la visionneuse des pièces BC / BG (R9).
abstract final class FinFeesGestureRunner {
  /// Ouvre la fenêtre ; rend le résultat d'un succès, après avoir relu le
  /// barème local (le tirage du référentiel est déjà passé).
  static Future<FeeEditorResult?> edit(
    BuildContext context,
    FeeEditorRequest request, {
    required bool canDelete,
  }) async {
    final cubit = context.read<FinFeesCubit>();
    final result = await showFeeEditor(
      context,
      create: () => getIt<FeeEditorCubit>(param1: request),
      canDelete: canDelete,
    );
    if (result == null) return null;
    await cubit.refresh();
    return result;
  }

  static Future<void> print(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FinFeesCubit>();
    final state = cubit.state;
    final data = state.data;
    final pending = cubit.printable();
    if (data == null || pending == null) return;
    final result = await pending;
    if (!context.mounted) return;
    final grid = state.view == FinFeesView.grid;
    final levelName = state.levelId == null
        ? ''
        : data.levelName(state.levelId!) ?? '';
    await result.fold(
      (failure) async => AppSnackBar.showError(context, switch (failure) {
        UnauthorizedFailure() => l10n.finFeesPrintForbidden,
        NetworkFailure() => l10n.finFeesPrintNeedsNetwork,
        // BC et BG passent par le permis des documents longs (avenant
        // B1, A11) : une autre pièce est en cours, il faut attendre.
        TooManyRequestsFailure() => l10n.finFeesPrintBusy,
        _ => l10n.finFeesPrintFailed,
      }),
      (document) => showDocumentReader(
        context,
        title: grid
            ? l10n.finFeesGridSheetTitle
            : l10n.finFeesClassSheetTitle(levelName),
        subtitle: [
          ?document.reference,
          l10n.finFeesDocEyebrow(data.year.name),
        ].join(' · '),
        document: document,
      ),
    );
  }
}
