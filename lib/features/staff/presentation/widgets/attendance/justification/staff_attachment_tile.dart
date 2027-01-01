import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_document_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La pièce jointe : son nom, son poids, où elle est ; toucher la montre,
/// « Retirer » l'enlève.
class StaffAttachmentTile extends StatelessWidget {
  final String name;
  final int sizeBytes;
  final bool isPdf;

  /// `null` : prise à l'instant, pas encore enregistrée.
  final RecordSyncState? state;

  /// Retirée par un autre poste : « Enregistrer » la remet.
  final bool isWithdrawn;
  final VoidCallback onView;
  final VoidCallback onRemove;

  const StaffAttachmentTile({
    super.key,
    required this.name,
    required this.sizeBytes,
    required this.isPdf,
    required this.state,
    this.isWithdrawn = false,
    required this.onView,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final where = state == null
        ? l10n.staffAttachmentHeld
        : isWithdrawn
        ? l10n.staffAttachmentWithdrawn
        : RecordSyncPill.label(l10n, state!);
    return Material(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brCard,
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.staffAttachmentOpen(name),
              child: InkWell(
                onTap: onView,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isPdf
                              ? Icons.picture_as_pdf_outlined
                              : Icons.image_outlined,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: _texts(l10n, where)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              textStyle: AppTypography.labelMedium,
            ),
            onPressed: onRemove,
            child: Text(
              l10n.staffAttachmentRemove,
              semanticsLabel: l10n.staffAttachmentRemoveNamed(name),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }

  Widget _texts(AppLocalizations l10n, String where) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        name,
        style: AppTypography.labelMedium.copyWith(color: AppColors.textPrimary),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        '${StaffDocumentTexts.size(l10n, sizeBytes)} · $where',
        style: AppTypography.bodySmall.copyWith(
          color: state == RecordSyncState.failed
              ? AppColors.error
              : AppColors.textMutedAa,
        ),
      ),
    ],
  );
}
