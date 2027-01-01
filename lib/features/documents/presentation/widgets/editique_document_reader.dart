import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_error_type.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_body.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/states/editique_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pièce scellée dans le lecteur commun des Finances : même contrat que
/// `EditiqueDocumentDialogView`, dans la fenêtre du ticket de paiement.
class EditiqueDocumentReader extends StatelessWidget {
  final String title;
  final void Function(BuildContext blocContext) onRetry;
  final VoidCallback? onReconnect;

  const EditiqueDocumentReader({
    super.key,
    required this.title,
    required this.onRetry,
    this.onReconnect,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EditiqueDocumentBloc, EditiqueDocumentState>(
        builder: (context, state) {
          final piece = state.document;
          return DocumentReader(
            title: title,
            subtitle: editiqueDocumentSubtitle(
              AppLocalizations.of(context)!,
              piece,
            ),
            document: piece == null
                ? null
                : PrintableDocument(
                    bytes: piece.bytes,
                    fileName: piece.fileName,
                  ),
            placeholder: EditiqueDocumentBody(
              state: state,
              onRetry: onRetry,
              onReconnect: onReconnect,
            ),
            // La pièce est arrivée : un incident d'affichage ne propose
            // jamais de la redemander (`EditiqueDocumentPreview`).
            errorBuilder: (_) => const Padding(
              padding: EdgeInsets.all(AppDimensions.spacingM),
              child: EditiqueResultsErrorState(
                type: EditiqueErrorType.server,
                canRetry: false,
              ),
            ),
          );
        },
      );
}
