import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_outbox_handlers.dart';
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
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/report_cards_block.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de l'étape, pour une présentation propre ([AttachmentsStep.layout]).
class AttachmentsActions {
  final bool canWrite;
  final void Function(
    StudentDocumentKind kind, {
    required bool camera,
    ReportCardLevel? level,
  })
  add;
  final ValueChanged<StudentDocument> remove;

  const AttachmentsActions({
    required this.canWrite,
    required this.add,
    required this.remove,
  });
}

typedef AttachmentsLayout =
    Widget Function(
      BuildContext context,
      StudentDocumentsState state,
      AttachmentsActions actions,
    );

/// Étape « Pièces » de l'assistant (R10) : une rubrique par type. Chaque
/// ajout ou retrait s'écrit aussitôt sur l'appareil et part après le dossier ;
/// l'étape est facultative et n'a rien à enregistrer.
class AttachmentsStep extends StatefulWidget {
  final String studentId;
  final String? academicYearId;

  /// Le niveau visé : ses classes précédentes du cycle demandent un bulletin.
  final String? targetLevelId;
  final bool editable;

  /// Pour les tests : le Cubit à utiliser au lieu de celui de l'injection.
  final StudentDocumentsCubit? cubit;

  /// Présentation propre (opt-in, assistant v2) ; sinon les rubriques v1.
  final AttachmentsLayout? layout;

  const AttachmentsStep({
    super.key,
    required this.studentId,
    required this.academicYearId,
    this.targetLevelId,
    required this.editable,
    this.cubit,
    this.layout,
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
    _cubit.loadLevels(widget.targetLevelId);
  }

  @override
  void dispose() {
    if (_ownsCubit) _cubit.close();
    super.dispose();
  }

  Future<void> _add(
    StudentDocumentKind kind, {
    required bool camera,
    ReportCardLevel? level,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final captured = await getIt<DocumentCaptureFlow>().run(
      context,
      title: l10n.attachmentsCaptureTitle(
        level == null
            ? AttachmentSection.titleOf(l10n, kind)
            : l10n.attachmentsReportCardOf(level.levelName),
      ),
      policy: DocumentCapturePolicy.studentDocument,
      directMode: camera ? DocumentCaptureMode.scan : null,
    );
    if (captured == null || !mounted) return;
    final ok = await _cubit.add(
      studentId: widget.studentId,
      academicYearId: widget.academicYearId,
      kind: kind,
      level: level,
      document: captured,
    );
    if (!mounted) return;
    if (!ok) AppSnackBar.showError(context, l10n.attachmentsAddFailed);
  }

  Widget _section(
    StudentDocumentKind kind,
    StudentDocumentsState state,
    bool canWrite,
  ) => AttachmentSection(
    kind: kind,
    documents: state.of(kind),
    editable: canWrite,
    busy: state.busy,
    academicYearId: widget.academicYearId,
    onTakePhoto: () => _add(kind, camera: true),
    onPickFile: () => _add(kind, camera: false),
    onRemove: _cubit.remove,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Ajouter ou retirer une pièce exige `student.document.write`, hors
    // session gelée : sans lui, le geste mourrait en 403 dans la file.
    final canWrite =
        widget.editable &&
        widget.studentId.isNotEmpty &&
        PermissionGate.allowsAccess(context, kStudentDocumentWriteAccess) &&
        !SessionWriteGate.blocksWritesOf(context);
    final layout = widget.layout;
    if (layout != null) {
      return BlocBuilder<StudentDocumentsCubit, StudentDocumentsState>(
        bloc: _cubit,
        builder: (context, state) => layout(
          context,
          state,
          AttachmentsActions(
            canWrite: canWrite,
            add: (kind, {required camera, level}) =>
                _add(kind, camera: camera, level: level),
            remove: (d) => _cubit.remove(d),
          ),
        ),
      );
    }
    return BlocBuilder<StudentDocumentsCubit, StudentDocumentsState>(
      bloc: _cubit,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(StudentDocumentKind.birthCertificate, state, canWrite),
          ReportCardsBlock(
            state: state,
            editable: canWrite,
            academicYearId: widget.academicYearId,
            onAdd: (level, {required camera}) => _add(
              StudentDocumentKind.reportCard,
              camera: camera,
              level: level,
            ),
            onRemove: _cubit.remove,
          ),
          _section(StudentDocumentKind.other, state, canWrite),
          if (canWrite) ...[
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
