import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte de pièce : pastille, titre, mention, gestes à droite, puis ce
/// qu'elle contient. Étroite, les gestes passent sous le titre.
class AssistantDocCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? Function(bool inline)? trailing;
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
      color: AppColors.asstDocFill,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.asstDocBorder),
    ),
    child: LayoutBuilder(
      builder: (context, c) {
        final inline = c.maxWidth >= AppBreakpoints.asstDocInlineMin;
        final end = trailing?.call(inline);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                    color: AppColors.asstStepAttachments,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.bleuProfond,
                          fontWeight: FontWeight.w600,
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
                if (inline && end != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  end,
                ],
              ],
            ),
            if (!inline && end != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(alignment: Alignment.centerLeft, child: end),
            ],
            ...children,
          ],
        );
      },
    ),
  );
}

/// « Photographier » et « Fichier » / « Choisir un fichier » : pilules basses,
/// cible portée à 48.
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
            foregroundColor: AppColors.bleuArdoise,
            backgroundColor: AppColors.surfaceRaised,
            side: const BorderSide(color: AppColors.asstDocButtonBorder),
            shape: const StadiumBorder(),
            minimumSize: const Size(0, AppDimensions.asstDocButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            tapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.standard,
            textStyle: AppTypography.labelLarge.copyWith(
              fontSize: AppTypography.bodySmall.fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: Icon(icon, size: AppDimensions.asstStepGlyphCompact),
          label: Text(label),
        );
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        button(l10n.attachmentsTakePhoto, Icons.photo_camera_outlined, true),
        button(fileLabel, Icons.file_upload_outlined, false),
      ],
    );
  }
}

/// « 0 sur 5 » : classes dont un bulletin est arrivé.
class AssistantDocCount extends StatelessWidget {
  final String text;
  final bool done;

  const AssistantDocCount({super.key, required this.text, required this.done});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: done ? AppColors.gestureOkSoft : AppColors.gestureWarnSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      text,
      style: AppTypography.labelMedium.copyWith(
        color: done ? AppColors.success : AppColors.warningInk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Une classe passée : point, nom et année, « À apporter » (colonne alignée
/// d'une ligne à l'autre) ou ses fichiers, gestes à droite.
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
    final name = Row(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bleuArdoise,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(dimension: AppDimensions.asstDocDot),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                level.levelName,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (year != null)
                Text(
                  year!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    final status = Text(
      documents.isEmpty
          ? l10n.asstDocsToBring
          : l10n.attachmentsFileCount(documents.length),
      style: AppTypography.bodySmall.copyWith(
        fontWeight: FontWeight.w600,
        color: documents.isEmpty ? AppColors.warningInk : AppColors.success,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.asstDocBorder)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final inline = c.maxWidth >= AppBreakpoints.asstDocInlineMin;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(flex: 1, child: name),
                    const SizedBox(width: AppSpacing.md),
                    if (inline) Expanded(flex: 1, child: status) else status,
                    if (inline) ?buttons,
                  ],
                ),
                if (!inline && buttons != null)
                  Align(alignment: Alignment.centerLeft, child: buttons),
                if (documents.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [for (final d in documents) tileOf(d)],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// La note du bas : ce que fait « Photographier », et qu'on peut revenir.
class AssistantDocNote extends StatelessWidget {
  final String text;

  const AssistantDocNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.info_outline_rounded,
        size: AppDimensions.asstStepGlyphCompact,
        color: AppColors.textSecondary,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}
