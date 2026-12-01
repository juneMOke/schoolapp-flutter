import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_field_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_section_card.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_step_constants.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section « Pièces jointes » du résumé (R10) : par type, « Non fournie » ou
/// « n fichiers ». Les pièces ne comptent pas dans la complétude (R3).
class SummaryAttachmentsSection extends StatefulWidget {
  final String studentId;
  final ValueChanged<int> onEditRequested;

  const SummaryAttachmentsSection({
    super.key,
    required this.studentId,
    required this.onEditRequested,
  });

  @override
  State<SummaryAttachmentsSection> createState() =>
      _SummaryAttachmentsSectionState();
}

class _SummaryAttachmentsSectionState extends State<SummaryAttachmentsSection> {
  List<StudentDocument> _documents = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.studentId.isEmpty ||
        !getIt.isRegistered<LoadStudentDocumentsUseCase>()) {
      return;
    }
    final result = await getIt<LoadStudentDocumentsUseCase>()(widget.studentId);
    if (!mounted) return;
    result.fold((_) {}, (documents) => setState(() => _documents = documents));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String countOf(StudentDocumentKind kind) {
      final n = _documents.where((d) => d.kind == kind).length;
      return n == 0
          ? l10n.attachmentsNotProvided
          : l10n.attachmentsFileCount(n);
    }

    return SummarySectionCard(
      title: l10n.attachmentsStepCardTitle,
      icon: Icons.attach_file_rounded,
      onEdit: () => widget.onEditRequested(EnrollmentSummarySteps.attachments),
      child: SummaryFieldGrid(
        items: [
          for (final kind in StudentDocumentKind.values)
            SummaryField(
              label: AttachmentSection.titleOf(l10n, kind),
              value: countOf(kind),
            ),
        ],
      ),
    );
  }
}
