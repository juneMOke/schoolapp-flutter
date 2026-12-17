import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte de pièce : pastille, titre, mention, gestes à droite, puis ce
/// qu'elle contient.
class AssistantDocCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final List<Widget> children;

  const AssistantDocCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: AppRadius.brSm,
                  ),
                  child: Icon(
                    icon,
                    size: AppDimensions.asstStepGlyph,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Une carte étroite (section du dossier, texte ×1,3) passe
                // le texte à la ligne plutôt que de déborder.
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ?trailing,
          ],
        ),
        ...children,
      ],
    ),
  );
}

/// « Photographier » et « Fichier » / « Choisir un fichier ».
class AssistantDocButtons extends StatelessWidget {
  final bool busy;
  final String fileLabel;
  final ValueChanged<bool> onAdd;

  const AssistantDocButtons({
    super.key,
    required this.busy,
    required this.fileLabel,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget button(String label, IconData icon, bool camera) =>
        OutlinedButton.icon(
          onPressed: busy ? null : () => onAdd(camera),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.bleuProfond,
            side: const BorderSide(color: AppColors.border),
            shape: const StadiumBorder(),
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
          ),
          icon: Icon(icon, size: AppDimensions.asstStepGlyphCompact),
          label: Text(label),
        );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        button(l10n.attachmentsTakePhoto, Icons.photo_camera_outlined, true),
        button(fileLabel, Icons.upload_outlined, false),
      ],
    );
  }
}

/// « 0 sur 2 » : classes dont un bulletin est arrivé.
class AssistantDocCount extends StatelessWidget {
  final String text;
  final bool done;

  const AssistantDocCount({super.key, required this.text, required this.done});

  @override
  Widget build(BuildContext context) {
    final ink = done ? AppColors.success : AppColors.asstStepTarget;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        text,
        style: AppTypography.labelMedium.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Une classe passée : nom, année, « À apporter » ou ses fichiers, gestes.
class AssistantReportCardRow extends StatelessWidget {
  final ReportCardLevel level;
  final String? year;
  final List<StudentDocument> documents;
  final bool last;
  final Widget? buttons;
  final Widget Function(StudentDocument) tileOf;

  const AssistantReportCardRow({
    super.key,
    required this.level,
    required this.year,
    required this.documents,
    required this.last,
    required this.buttons,
    required this.tileOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    level.levelName,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (year != null) Text(year!, style: meta),
                ],
              ),
              Text(
                documents.isEmpty
                    ? l10n.asstDocsToBring
                    : l10n.attachmentsFileCount(documents.length),
                style: AppTypography.bodyMedium.copyWith(
                  color: documents.isEmpty
                      ? AppColors.asstStepTarget
                      : AppColors.success,
                ),
              ),
              ?buttons,
            ],
          ),
          for (final d in documents) tileOf(d),
        ],
      ),
    );
  }
}
