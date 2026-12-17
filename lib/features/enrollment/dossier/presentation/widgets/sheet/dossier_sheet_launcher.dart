import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/list_cached_documents_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_dialog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_sheet_action.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// G4 : la fiche d'un dossier, comme en v1. En ligne, `POST
/// /enrollments/{id}/sheet` (le serveur re-sert la fiche en vigueur ou la
/// rescelle) ; hors ligne, la dernière fiche gardée par la tablette, sinon un
/// avertissement. Un second appui pendant l'ouverture ne fait rien.
abstract final class DossierSheetLauncher {
  /// Les dossiers dont la fiche est en train de s'ouvrir.
  static final Set<String> _opening = {};

  /// Vrai tant que la fiche de [enrollmentId] s'ouvre (tests).
  @visibleForTesting
  static bool isOpening(String enrollmentId) => _opening.contains(enrollmentId);

  /// Oublie les ouvertures en cours (un test démonte la page fenêtre
  /// ouverte).
  @visibleForTesting
  static void reset() => _opening.clear();

  /// L'aperçu imposé (bancs de test) quand l'appelant n'en donne pas.
  @visibleForTesting
  static DossierSheetPreview? debugPreview;

  static Future<void> open(
    BuildContext context, {
    required String enrollmentId,
    required String studentId,
    required String academicYearId,
    required String studentName,
    required bool hasPhoto,
    VoidCallback? onAddPhoto,
    DossierSheetPreview? preview,
  }) async {
    if (!_opening.add(enrollmentId)) return;
    try {
      final request = await _request(
        enrollmentId: enrollmentId,
        studentId: studentId,
        academicYearId: academicYearId,
      );
      if (!context.mounted) return;
      if (request == null) {
        AppSnackBar.showWarning(
          context,
          AppLocalizations.of(context)!.enrollmentSheetOfflineNone,
        );
        return;
      }
      await showDossierSheetDialog(
        context,
        request: request,
        studentName: studentName,
        hasPhoto: hasPhoto,
        onAddPhoto: onAddPhoto,
        preview: preview ?? debugPreview,
      );
    } finally {
      _opening.remove(enrollmentId);
    }
  }

  /// La demande à poser ; `null` hors ligne sans fiche gardée.
  static Future<EditiqueDocumentEvent?> _request({
    required String enrollmentId,
    required String studentId,
    required String academicYearId,
  }) async {
    if (await getIt<ConnectivityService>().isOnline()) {
      return EditiqueEnrollmentSheetRequested(
        enrollmentId: enrollmentId,
        studentId: studentId,
        academicYearId: academicYearId,
      );
    }
    final kept = EnrollmentSheetAction.latestKeptSheet(
      await getIt<ListCachedDocumentsUseCase>()(
        studentId: studentId,
        academicYearId: academicYearId,
      ),
    );
    if (kept == null) return null;
    return EditiqueDocumentRestitutionRequested(
      type: EditiqueDocumentType.enrollmentSheet,
      documentId: kept.documentId,
      documentNumber: kept.documentNumber,
      studentId: studentId,
      academicYearId: academicYearId,
    );
  }
}
