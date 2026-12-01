import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape « Pièces » de l'assistant (R10) : une rubrique par type. Chaque
/// ajout ou retrait s'écrit aussitôt sur l'appareil et part après le dossier ;
/// l'étape est facultative et n'a rien à enregistrer.
class AttachmentsStep extends StatefulWidget {
  final String studentId;
  final String? academicYearId;
  final bool editable;

  /// Pour les tests : le Cubit à utiliser au lieu de celui de l'injection.
  final StudentDocumentsCubit? cubit;

  const AttachmentsStep({
    super.key,
    required this.studentId,
    required this.academicYearId,
    required this.editable,
    this.cubit,
  });

  @override
  State<AttachmentsStep> createState() => _AttachmentsStepState();
}

class _AttachmentsStepState extends State<AttachmentsStep> {
  late final StudentDocumentsCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit = widget.cubit ?? getIt<StudentDocumentsCubit>();
    if (widget.studentId.isNotEmpty) _cubit.load(widget.studentId);
  }

  @override
  void dispose() {
    if (_ownsCubit) _cubit.close();
    super.dispose();
  }

  Future<void> _add(StudentDocumentKind kind, {required bool camera}) async {
    final l10n = AppLocalizations.of(context)!;
    final captured = await getIt<DocumentCaptureFlow>().run(
      context,
      title: l10n.attachmentsCaptureTitle(
        AttachmentSection.titleOf(l10n, kind),
      ),
      policy: DocumentCapturePolicy.studentDocument,
      directMode: camera ? DocumentCaptureMode.scan : null,
    );
    if (captured == null || !mounted) return;
    final ok = await _cubit.add(
      studentId: widget.studentId,
      academicYearId: widget.academicYearId,
      kind: kind,
      document: captured,
    );
    if (!mounted) return;
    if (!ok) AppSnackBar.showError(context, l10n.attachmentsAddFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StudentDocumentsCubit, StudentDocumentsState>(
      bloc: _cubit,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in StudentDocumentKind.values)
            AttachmentSection(
              kind: kind,
              documents: state.of(kind),
              editable: widget.editable && widget.studentId.isNotEmpty,
              busy: state.busy,
              onTakePhoto: () => _add(kind, camera: true),
              onPickFile: () => _add(kind, camera: false),
              onRemove: _cubit.remove,
            ),
          if (widget.editable) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.attachmentsTabletHint,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
