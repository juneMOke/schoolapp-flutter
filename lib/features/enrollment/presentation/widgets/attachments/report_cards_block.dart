import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef ReportCardAdd =
    void Function(ReportCardLevel level, {required bool camera});

/// Les bulletins, une rubrique par classe précédente du cycle (pièces jointes
/// v2) : inscrit en 4ème, 1ère, 2ème et 3ème, jusqu'à cinq fichiers chacune.
/// Un bulletin déjà au serveur se range dans la classe de même `levelKey`,
/// d'une année à l'autre ; sans classe reconnue, il va dans « Autres
/// bulletins », en lecture.
class ReportCardsBlock extends StatelessWidget {
  final StudentDocumentsState state;
  final bool editable;
  final String? academicYearId;
  final ReportCardAdd onAdd;
  final ValueChanged<StudentDocument> onRemove;

  const ReportCardsBlock({
    super.key,
    required this.state,
    required this.editable,
    required this.academicYearId,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final others = state.otherReportCards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.attachmentsReportCardsTitle, style: AppTypography.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          state.reportCardLevels.isEmpty
              ? l10n.attachmentsReportCardsNone
              : l10n.attachmentsReportCardsHint(ReportCardLevel.maxReportCards),
          style: meta,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final level in state.reportCardLevels)
          AttachmentSection(
            kind: StudentDocumentKind.reportCard,
            title: l10n.attachmentsReportCardOf(level.levelName),
            maxFiles: ReportCardLevel.maxReportCards,
            documents: state.reportCardsOf(level),
            editable: editable,
            busy: state.busy,
            academicYearId: academicYearId,
            onTakePhoto: () => onAdd(level, camera: true),
            onPickFile: () => onAdd(level, camera: false),
            onRemove: onRemove,
          ),
        if (others.isNotEmpty)
          AttachmentSection(
            kind: StudentDocumentKind.reportCard,
            title: l10n.attachmentsReportCardsOther,
            acceptsNew: false,
            documents: others,
            editable: editable,
            busy: state.busy,
            academicYearId: academicYearId,
            onTakePhoto: () {},
            onPickFile: () {},
            onRemove: onRemove,
          ),
      ],
    );
  }
}
