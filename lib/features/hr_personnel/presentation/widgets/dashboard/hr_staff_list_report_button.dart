import 'dart:async';

import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/error/report_line_cap.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_list_report_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Télécharger la liste affichée — pièce LP, composée par le serveur sur **la
/// question qui a produit la liste** : même recherche, même catégorie, même
/// ordre, toutes pages.
///
/// Le geste de la boutique : le bouton dit qu'il prépare, reste désarmé le
/// temps d'un 429, et le document s'ouvre dans la visionneuse partagée.
class HrStaffListReportButton extends StatefulWidget {
  /// `null` : rien à imprimer (liste vide, pas encore lue, en échec).
  final HrRosterQuery? query;

  /// Les agents de la liste imprimée, toutes pages.
  final int count;

  const HrStaffListReportButton({
    super.key,
    required this.query,
    required this.count,
  });

  /// Nos mots et les chiffres du serveur quand on les reconnaît ; sa phrase à
  /// défaut, plutôt qu'une phrase à trous.
  @visibleForTesting
  static String message(
    Failure failure,
    HrStaffListReportState state,
    AppLocalizations l10n,
  ) {
    if (failure is TooManyRequestsFailure) {
      final wait =
          state.retryAfter ?? AppConstants.hrStaffListReportRetryFallback;
      return l10n.hrStaffReportBusy(wait.inSeconds);
    }
    if (failure is UnauthorizedFailure) return l10n.hrStaffReportForbidden;
    if (failure is InvalidCredentialsFailure || failure is AuthFailure) {
      return l10n.hrStaffReportSessionExpired;
    }
    // La seule 404 de la route : l'école n'a pas d'année en cours, dont la
    // pièce tire son numéro.
    if (failure is NotFoundFailure) return l10n.hrStaffReportNoYear;
    final cap = ReportLineCap.of(failure);
    if (cap != null) return l10n.hrStaffReportTooLarge(cap.lines, cap.cap);

    final sentence = switch (failure) {
      ApiErrorDetails(:final serverMessage?) => serverMessage.trim(),
      _ => null,
    };
    return sentence == null || sentence.isEmpty
        ? l10n.hrStaffReportFailed
        : sentence;
  }

  @override
  State<HrStaffListReportButton> createState() =>
      _HrStaffListReportButtonState();
}

class _HrStaffListReportButtonState extends State<HrStaffListReportButton> {
  /// Le nombre d'agents au moment de l'appui : la liste a pu être filtrée
  /// autrement pendant la préparation.
  int _asked = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HrStaffListReportCubit, HrStaffListReportState>(
      listenWhen: (prev, curr) => curr.hasDelivery,
      listener: _deliver,
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        final asked = widget.query;
        // Un 429 est un tour de file : le bouton reste désarmé, et le dit.
        final waiting = state.status == HrStaffListReportStatus.cooldown;
        final cubit = context.read<HrStaffListReportCubit>();
        return EteeloExportStatusButton.pdf(
          label: waiting ? l10n.hrStaffReportWaiting : l10n.hrRosterPdf,
          busyLabel: l10n.hrStaffReportPreparing,
          doneLabel: l10n.hrDashPdfReady,
          onPressed: waiting || asked == null
              ? null
              : () async {
                  _asked = widget.count;
                  await cubit.download(asked);
                  return !cubit.isClosed && cubit.state.report != null;
                },
        );
      },
    );
  }

  Future<void> _deliver(
    BuildContext context,
    HrStaffListReportState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrStaffListReportCubit>();
    final report = state.report;

    if (report != null) {
      // Le message se pose sur la page, sous la visionneuse : elle garde ses
      // boutons dégagés. Voilé par elle, il s'annonce à part.
      final ready = l10n.hrDashPdfReadyNotice(l10n.hrAgentsCount(_asked));
      AppSnackBar.showSuccess(context, ready);
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          ready,
          Directionality.of(context),
        ),
      );
      await showEteeloDocumentViewer(
        context,
        title: l10n.hrStaffReportTitle,
        // Le nom vient du serveur et n'est jamais réécrit.
        document: PrintableDocument(
          bytes: report.bytes,
          fileName: report.fileName,
        ),
      );
    } else if (state.failure case final failure?) {
      AppSnackBar.showError(
        context,
        HrStaffListReportButton.message(failure, state, l10n),
      );
    }

    // Dans tous les cas : un document laissé là serait re-remis à la
    // reconstruction suivante, un message rejoué à chaque retour.
    if (!cubit.isClosed) cubit.acknowledge();
  }
}
