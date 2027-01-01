import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_content_editor.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_reading.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Contenu du cours » : lu, rédigé, ou à commencer.
class LessonContentPanel extends StatefulWidget {
  final List<LessonBlock> blocks;
  final String Function() newId;

  /// Nul : le compte lit seulement.
  final Future<Failure?> Function(List<LessonBlock> blocks)? save;

  const LessonContentPanel({
    super.key,
    required this.blocks,
    required this.newId,
    required this.save,
  });

  @override
  State<LessonContentPanel> createState() => _LessonContentPanelState();
}

class _LessonContentPanelState extends State<LessonContentPanel> {
  final _editor = GlobalKey<LessonContentEditorState>();

  /// Nul : lecture ; vrai : un plan type à remplir.
  bool? _plan;

  Future<void> _finish() async {
    final done = await _editor.currentState?.finish() ?? true;
    if (done && mounted) setState(() => _plan = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = widget.blocks;
    final save = widget.save;
    final editing = _plan != null && save != null;
    final sections = lessonSections(
      blocks,
    ).where((s) => s.title != null).length;
    return Container(
      decoration: ResultsPanel.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Container(
                  width: AppDimensions.crsTile,
                  height: AppDimensions.crsTile,
                  decoration: const BoxDecoration(
                    color: AppColors.crsJnSoft,
                    borderRadius: AppRadius.brMd,
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.bleuArdoise,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.chapitreSectionContenu,
                          style: AppTypography.titleSmall,
                        ),
                      ),
                      Text(
                        blocks.isEmpty
                            ? l10n.crsChNotWritten
                            : sections == 0
                            ? l10n.crsChNoSection
                            : l10n.crsChSections(sections),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (editing)
                  KubaButton(
                    label: l10n.contenuDone,
                    icon: Icons.check_rounded,
                    squared: true,
                    onPressed: () => unawaited(_finish()),
                  )
                else if (save != null && blocks.isNotEmpty)
                  KubaButton(
                    label: l10n.contenuWrite,
                    icon: Icons.edit_outlined,
                    tone: KubaButtonTone.outline,
                    squared: true,
                    onPressed: () => setState(() => _plan = false),
                  ),
              ],
            ),
          ),
          if (editing || blocks.isNotEmpty)
            const Divider(height: 1, color: AppColors.border),
          if (editing)
            LessonContentEditor(
              key: _editor,
              initial: blocks,
              fromPlan: _plan!,
              newId: widget.newId,
              save: save,
            )
          else if (blocks.isNotEmpty)
            LessonReading(blocks)
          else
            _empty(l10n, save != null),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l10n, bool writes) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Text(
          writes ? l10n.crsChNotWrittenHint : l10n.mcrLessonNotWritten,
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (writes)
          LayoutBuilder(
            builder: (context, box) {
              final plan = _StartCard(
                icon: Icons.dashboard_customize_outlined,
                title: l10n.crsChFromPlan,
                hint: l10n.crsChFromPlanHint,
                gold: true,
                onTap: () => setState(() => _plan = true),
              );
              final blank = _StartCard(
                icon: Icons.edit_outlined,
                title: l10n.crsChFromBlank,
                hint: l10n.crsChFromBlankHint,
                gold: false,
                onTap: () => setState(() => _plan = false),
              );
              return box.maxWidth <
                      AppBreakpoints.dialogCompactMax *
                          MediaQuery.textScalerOf(context).scale(1)
                  ? Column(spacing: AppSpacing.md, children: [plan, blank])
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.md,
                        children: [
                          Expanded(child: plan),
                          Expanded(child: blank),
                        ],
                      ),
                    );
            },
          ),
      ],
    ),
  );
}

class _StartCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool gold;
  final VoidCallback onTap;

  const _StartCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.gold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: gold ? AppColors.crsNoticeTo : AppColors.surfaceRaised,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.crsChoiceRadius),
      side: BorderSide(
        color: gold ? AppColors.crsNoticeBorder : AppColors.border,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Container(
              width: AppDimensions.crsTile,
              height: AppDimensions.crsTile,
              decoration: BoxDecoration(
                color: gold ? AppColors.orDoux : AppColors.crsJnSoft,
                borderRadius: AppRadius.brMd,
              ),
              child: Icon(
                icon,
                color: gold ? AppColors.bleuProfond : AppColors.bleuArdoise,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.titleSmall),
                  Text(
                    hint,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.bleuArdoise,
            ),
          ],
        ),
      ),
    ),
  );
}
