import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Définitif, provisoire, à régénérer — ou l'état d'une génération qui n'a
/// pas abouti.
class DocumentsValuePill extends StatelessWidget {
  final ResultDocument document;

  /// Au téléphone, le mot seul.
  final bool showIcon;

  const DocumentsValuePill({
    super.key,
    required this.document,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, label, ink, soft) = switch (document) {
      ResultDocument(status: ResultDocumentStatus.running) => (
        Icons.sync_rounded,
        l10n.docInProgress,
        AppColors.rdNeutralInk,
        AppColors.rdNeutralSoft,
      ),
      ResultDocument(status: ResultDocumentStatus.failed) => (
        Icons.error_outline_rounded,
        l10n.docFailed,
        AppColors.rdLateInk,
        AppColors.rdLateSoft,
      ),
      ResultDocument(value: ResultDocumentValue.definitive) => (
        Icons.lock_outline_rounded,
        l10n.docFinal,
        AppColors.rdReadyInk,
        AppColors.rdReadySoft,
      ),
      ResultDocument(value: ResultDocumentValue.outdated) => (
        Icons.replay_rounded,
        l10n.docOutdated,
        AppColors.rdAlmostInk,
        AppColors.rdAlmostSoft,
      ),
      _ => (
        Icons.schedule_rounded,
        l10n.docProvisional,
        AppColors.rdAlmostInk,
        AppColors.rdAlmostSoft,
      ),
    };
    return BulletinsPill(
      icon: showIcon ? icon : null,
      label: label,
      ink: ink,
      soft: soft,
    );
  }
}
