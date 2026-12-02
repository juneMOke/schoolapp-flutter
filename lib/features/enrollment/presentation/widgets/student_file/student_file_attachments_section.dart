import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_document_opener.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_identity_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// 5 · Pièces jointes, par type : les fichiers déposés, ou « non fournie ».
/// « Ajouter » ouvre l'étape des pièces (V8).
class StudentFileAttachmentsSection extends StatefulWidget {
  final String studentId;
  final StudentFileEditStep onEdit;

  const StudentFileAttachmentsSection({
    super.key,
    required this.studentId,
    required this.onEdit,
  });

  @override
  State<StudentFileAttachmentsSection> createState() =>
      _StudentFileAttachmentsSectionState();
}

class _StudentFileAttachmentsSectionState
    extends State<StudentFileAttachmentsSection> {
  List<StudentDocument> _documents = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant StudentFileAttachmentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) _load();
  }

  Future<void> _load() async {
    if (widget.studentId.isEmpty ||
        !getIt.isRegistered<LoadStudentDocumentsUseCase>()) {
      return;
    }
    final result = await getIt<LoadStudentDocumentsUseCase>()(widget.studentId);
    if (!mounted) return;
    // Illisible : la section garde « non fournie » plutôt qu'une erreur —
    // l'étape des pièces, elle, dira ce qui ne va pas.
    result.fold((_) {}, (documents) => setState(() => _documents = documents));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = l10n.studentFileSectionAttachments;
    final label = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    );
    final missing = AppTypography.bodyMedium.copyWith(
      color: AppColors.textMuted,
      fontStyle: FontStyle.italic,
    );
    return StudentFileSection(
      number: 5,
      title: title,
      action: studentFileEditAction(
        l10n,
        section: title,
        step: EnrollmentWizardStep.attachments,
        onEdit: widget.onEdit,
        label: l10n.studentFileAdd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final kind in StudentDocumentKind.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${AttachmentSection.titleOf(l10n, kind)} :',
                    style: label,
                  ),
                  ..._files(context, kind, missing, l10n),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Un lien par fichier, qui l'ouvre (I9) ; « non fournie » sans fichier.
  List<Widget> _files(
    BuildContext context,
    StudentDocumentKind kind,
    TextStyle missing,
    AppLocalizations l10n,
  ) {
    final files = [
      for (final d in _documents)
        if (d.kind == kind) d,
    ];
    if (files.isEmpty) {
      return [Text(l10n.studentFileNotProvided, style: missing)];
    }
    final title = AttachmentSection.titleOf(l10n, kind);
    return [
      for (final (i, file) in files.indexed)
        _FileLink(
          name: (file.fileName?.trim().isNotEmpty ?? false)
              ? file.fileName!
              : files.length == 1
              ? title
              : '$title ${i + 1}',
          onTap: () => openStudentDocument(context, file, title: title),
        ),
    ];
  }
}

class _FileLink extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _FileLink({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.studentFileAttachmentOpen(name),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.attach_file_rounded,
                size: AppDimensions.dossierEditIcon,
                color: AppColors.bleuArdoise,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                name,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.bleuArdoise,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
