import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_document_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_scan_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_tile.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_document_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pièce justificative (facultatif) » : Numériser ou Importer, puis la pièce
/// jointe avec « Retirer ». Rien n'est écrit avant « Enregistrer ».
class StaffAttachmentField extends StatelessWidget {
  final StaffAttachmentDraft draft;
  final String agentName;

  const StaffAttachmentField({
    super.key,
    required this.draft,
    required this.agentName,
  });

  Future<void> _take(Future<CapturedDocument?> taking) async {
    final document = await taking;
    if (document != null) draft.pick(document);
  }

  void _scan(BuildContext context, AppLocalizations l10n) =>
      _take(StaffScanPage.open(context, l10n.staffAttachmentTitle));

  void _import(BuildContext context, AppLocalizations l10n) => _take(
    getIt<DocumentCaptureFlow>().run(
      context,
      title: l10n.staffAttachmentTitle,
      policy: DocumentCapturePolicy.staffDocument,
      directMode: DocumentCaptureMode.importPdf,
    ),
  );

  Future<void> _view(BuildContext context, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = draft.picked;
    final kept = draft.kept;
    final content = picked != null
        ? StaffDocumentContent(
            bytes: picked.bytes,
            mimeType: picked.mimeType.value,
            fileName: name,
          )
        : kept == null
        ? null
        : (await getIt<OpenStaffAttendanceDocumentUseCase>()(
            kept,
          )).fold((_) => null, (value) => value);
    if (!context.mounted) return;
    if (content == null) {
      return AppSnackBar.showError(context, l10n.staffAttachmentOpenFailed);
    }
    await showStaffDocumentViewer(
      context,
      title: l10n.staffAttachmentTitle,
      eyebrow: agentName,
      state: kept?.syncState ?? RecordSyncState.pending,
      content: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.staffAttachmentLabel, style: AppTypography.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        ListenableBuilder(
          listenable: draft,
          builder: (context, _) {
            if (draft.isEmpty) return _choices(context, l10n);
            final name =
                draft.picked?.fileName ??
                draft.kept?.fileName ??
                l10n.staffAttachmentScanned;
            return StaffAttachmentTile(
              name: name,
              sizeBytes: draft.picked?.sizeBytes ?? draft.kept!.sizeBytes,
              isPdf:
                  (draft.picked?.mimeType.value ?? draft.kept!.mimeType) ==
                  DocumentMimeType.pdf.value,
              state: draft.kept?.syncState,
              isWithdrawn: draft.kept?.isWithdrawn ?? false,
              onView: () => _view(context, name),
              onRemove: draft.remove,
            );
          },
        ),
      ],
    );
  }

  Widget _choices(BuildContext context, AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: _DashedChoice(
          icon: Icons.document_scanner_outlined,
          label: l10n.staffAttachmentScan,
          onTap: () => _scan(context, l10n),
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: _DashedChoice(
          icon: Icons.upload_rounded,
          label: l10n.staffAttachmentImport,
          onTap: () => _import(context, l10n),
        ),
      ),
    ],
  );
}

/// Un geste au contour pointillé : la place d'une pièce qui n'est pas là.
class _DashedChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashedChoice({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: CustomPaint(
      foregroundPainter: const DashedRRectPainter(
        color: AppColors.outlineQuiet,
        borderRadius: AppRadius.brPill,
        strokeWidth: 1,
        dash: 4,
        gap: 3,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brPill,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(label, style: AppTypography.labelMedium),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
