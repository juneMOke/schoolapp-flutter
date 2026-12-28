import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_card.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/bar_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre d'outils du brouillon : l'aide ambre, puis Annuler, Abandonner,
/// Copier… et Publier. Un geste impossible reste visible, éteint.
class DraftToolbar extends StatelessWidget {
  final String help;
  final VoidCallback? onUndo;
  final VoidCallback? onAbandon;
  final VoidCallback? onCopy;
  final VoidCallback? onPublish;

  /// Pourquoi « Publier » attend, s'il attend.
  final String? publishHint;

  const DraftToolbar({
    super.key,
    required this.help,
    required this.onUndo,
    required this.onAbandon,
    required this.onCopy,
    required this.onPublish,
    this.publishHint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        BarButton(
          label: l10n.classTimetableCancel,
          icon: Icons.undo_rounded,
          muted: true,
          onPressed: onUndo,
        ),
        BarButton(
          label: l10n.classTimetableAbandon,
          icon: Icons.close_rounded,
          onPressed: onAbandon,
        ),
        BarButton(
          label: l10n.classTimetableCopy,
          icon: Icons.copy_outlined,
          tone: BarButtonTone.outlined,
          onPressed: onCopy,
        ),
        BarButton(
          label: l10n.classTimetablePublish,
          icon: Icons.send_outlined,
          tone: BarButtonTone.filled,
          tooltip: publishHint,
          onPressed: onPublish,
        ),
      ],
    );
    return TimetableCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gridGap,
        vertical: AppSpacing.sm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >=
                AppBreakpoints.sideBySideMin - 2 * AppSpacing.gridGap
            ? Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: _Help(help)),
                  actions,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [_Help(help), actions],
              ),
      ),
    );
  }
}

class _Help extends StatelessWidget {
  final String text;

  const _Help(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.timetableHintSurface,
      borderRadius: AppRadius.brSm,
      border: Border.all(color: AppColors.timetableHintBorder),
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        const Icon(
          Icons.pan_tool_outlined,
          size: AppDimensions.agendaTileIcon,
          color: AppColors.timetableHintInk,
        ),
        Expanded(
          child: Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.timetableHintInk,
            ),
          ),
        ),
      ],
    ),
  );
}
