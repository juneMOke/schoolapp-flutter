import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_dark_surface.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_lines.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';

/// Le fond sombre commun à l'aperçu latéral et au bandeau.
/// Le corps de l'aperçu : cases, lignes, synthèse, état du brouillon.
class _PreviewBody extends StatelessWidget {
  final AssistantPreviewTexts texts;
  final bool Function(AssistantStep) canOpen;
  final ValueChanged<AssistantStep> onOpen;
  final Widget? footer;

  const _PreviewBody({
    required this.texts,
    required this.canOpen,
    required this.onOpen,
    this.footer,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      AssistantPreviewTiles(texts: texts),
      const SizedBox(height: AppSpacing.md),
      AssistantPreviewLines(texts: texts, canOpen: canOpen, onOpen: onOpen),
      const SizedBox(height: AppSpacing.md),
      AssistantPreviewVerdict(texts: texts),
      if (footer != null) ...[const SizedBox(height: AppSpacing.md), footer!],
    ],
  );
}

/// Aperçu du dossier à droite (dès 976, Q12) : 330 dp, collé en haut.
class AssistantPreviewPanel extends StatelessWidget {
  final AssistantPreviewTexts texts;
  final bool Function(AssistantStep) canOpen;
  final ValueChanged<AssistantStep> onOpen;
  final Widget saveState;

  const AssistantPreviewPanel({
    super.key,
    required this.texts,
    required this.canOpen,
    required this.onOpen,
    required this.saveState,
  });

  @override
  Widget build(BuildContext context) {
    return AssistantDarkSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texts.l10n.asstPreviewTitle,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.orDoux,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AssistantPreviewAvatar(initials: texts.initials),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      texts.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        fontFamily: 'Lora',
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AssistantPreviewLevelChip(levelName: texts.levelName),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _PreviewBody(
            texts: texts,
            canOpen: canOpen,
            onOpen: onOpen,
            footer: saveState,
          ),
        ],
      ),
    );
  }
}

/// L'aperçu en bandeau repliable (sous 976) : replié, le nom, la classe et
/// « {n} requis » ; déplié, tout l'aperçu.
class AssistantPreviewBanner extends StatefulWidget {
  final AssistantPreviewTexts texts;
  final bool Function(AssistantStep) canOpen;
  final ValueChanged<AssistantStep> onOpen;

  const AssistantPreviewBanner({
    super.key,
    required this.texts,
    required this.canOpen,
    required this.onOpen,
  });

  @override
  State<AssistantPreviewBanner> createState() => _AssistantPreviewBannerState();
}

class _AssistantPreviewBannerState extends State<AssistantPreviewBanner> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final l10n = texts.l10n;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final remaining = texts.preview.remaining;
    final gaps = texts.preview.gaps.length;
    return AssistantDarkSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: _open ? l10n.asstPreviewCollapse : l10n.asstPreviewExpand,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Row(
                  children: [
                    AssistantPreviewAvatar(
                      initials: texts.initials,
                      size: AppDimensions.asstPreviewAvatarCompact,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            texts.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelLarge.copyWith(
                              fontFamily: 'Lora',
                              fontWeight: FontWeight.w700,
                              color: AppColors.textOnDark,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs / 2),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs / 2,
                            children: [
                              AssistantPreviewLevelChip(
                                levelName: texts.levelName,
                              ),
                              if (remaining > 0)
                                _VerdictPill(
                                  text: l10n.asstPreviewRemainingShort(
                                    remaining,
                                  ),
                                  fill: AppColors.asstVerdictRemaining,
                                  ink: AppColors.error,
                                )
                              else if (gaps > 0)
                                _VerdictPill(
                                  text: l10n.asstPreviewGapsShort(gaps),
                                  fill: AppColors.asstVerdictConfirmable,
                                  ink: AppColors.warningInk,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: reduce ? Duration.zero : AppMotion.fast,
                      child: const Icon(
                        Icons.expand_more_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          EtResize(
            duration: AppMotion.fast,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                    ),
                    child: _PreviewBody(
                      texts: texts,
                      canOpen: widget.canOpen,
                      onOpen: (step) {
                        setState(() => _open = false);
                        widget.onOpen(step);
                      },
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// « 2 requis » / « 1 à compléter », à côté de la classe (maquette 360).
class _VerdictPill extends StatelessWidget {
  final String text;
  final Color fill;
  final Color ink;

  const _VerdictPill({
    required this.text,
    required this.fill,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Text(
      text,
      style: AppTypography.labelSmall.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
