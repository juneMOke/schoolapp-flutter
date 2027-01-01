import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ouvre Documents, sur [choice] s'il est donné.
void openDocumentsPage(
  BuildContext context, {
  ResultDocumentChoice choice = const ResultDocumentChoice(),
}) {
  final params = {
    for (final entry in DocumentsAddress(choice: choice).toParams().entries)
      entry.key: ?entry.value,
  };
  context.go(
    Uri(
      path: AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsDocumentsId),
      queryParameters: params.isEmpty ? null : params,
    ).toString(),
  );
}
