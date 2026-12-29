import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/bar_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Après une publication : « Emploi du temps publié », et le communiqué que
/// l'école peut écrire aux parents — jamais envoyé d'office. Se referme.
class PublishedNotice extends StatelessWidget {
  final String name;

  /// `null` : l'utilisateur n'envoie pas de communiqués.
  final VoidCallback? onWrite;
  final VoidCallback onDismiss;

  const PublishedNotice({
    super.key,
    required this.name,
    required this.onWrite,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final write = onWrite;
    return Semantics(
      liveRegion: true,
      child: EdgedPanel(
        tone: AppColors.vertSavane,
        radius: AppRadius.brLg,
        edge: AppDimensions.agdTtEdge,
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.vertSavane,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.agdTtPublished,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.vertSavane,
                            ),
                          ),
                          if (write != null)
                            Text(
                              l10n.agdTtNotifyHint(name),
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      if (write != null)
                        BarButton(
                          label: l10n.agdTtNotify,
                          icon: Icons.campaign_outlined,
                          tone: BarButtonTone.outlined,
                          onPressed: write,
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onDismiss,
                icon: const Icon(Icons.close_rounded),
                constraints: const BoxConstraints.tightFor(
                  width: AppDimensions.minTouchTarget,
                  height: AppDimensions.minTouchTarget,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
