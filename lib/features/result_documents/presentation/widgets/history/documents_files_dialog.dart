import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un fichier par classe : lequel ouvrir ?
class DocumentsFilesDialog extends StatelessWidget {
  final ResultDocument document;

  const DocumentsFilesDialog({super.key, required this.document});

  static Future<ResultDocumentFile?> show(
    BuildContext context,
    ResultDocument document,
  ) => ResultsBoardDialog.show(
    context,
    (_) => DocumentsFilesDialog(document: document),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsBoardDialog(
      width: AppDimensions.docDetailWidth,
      eyebrow: DocumentsLook.title(l10n, document),
      title: l10n.docFilesTitle,
      subtitle: document.scopeLabel,
      child: ResultsBoardListCard(
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: document.files.length,
          separatorBuilder: (_, _) => const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.rdRowLine,
          ),
          itemBuilder: (context, i) {
            final file = document.files[i];
            return ListTile(
              onTap: () => Navigator.of(context).pop(file),
              title: Text(
                file.name,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                l10n.docFilesPages(file.pages),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              trailing: const Icon(
                Icons.visibility_outlined,
                size: AppDimensions.rdMedallionIcon,
                color: AppColors.bleuArdoise,
              ),
            );
          },
        ),
      ),
    );
  }
}
