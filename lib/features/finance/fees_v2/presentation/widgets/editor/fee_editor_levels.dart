import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_section.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_level_picker.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pour quels niveaux ? » (création) : Cycle, Classes à choix multiple,
/// les classes choisies en puces (tous cycles confondus) et l'aide.
class FeeEditorLevels extends StatelessWidget {
  final FeeScheduleData data;
  final String? cycleId;
  final Set<String> selected;
  final ValueChanged<String> onCycle;
  final ValueChanged<String> onToggle;

  const FeeEditorLevels({
    super.key,
    required this.data,
    required this.cycleId,
    required this.selected,
    required this.onCycle,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cycle = data.cycles.where((c) => c.group.id == cycleId).firstOrNull;
    final cycleField = EteeloSelectInput<String>(
      label: l10n.finFeesCycle,
      minWidth: 0,
      items: [
        for (final c in data.cycles)
          EteeloSelectItem(value: c.group.id, label: c.group.name),
      ],
      value: cycle?.group.id,
      onChanged: (v) {
        if (v != null) onCycle(v);
      },
    );
    final classes = FeeLevelPicker(
      label: l10n.finFeesEditorClasses,
      hint: l10n.finFeesEditorClassesHint,
      levels: cycle?.levels ?? const [],
      selected: selected,
      onToggle: onToggle,
    );
    final ordered = [
      for (final c in data.cycles)
        for (final l in c.levels)
          if (selected.contains(l.id)) l,
    ];
    return FeeEditorSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.school_outlined,
                size: AppDimensions.finFeesMarkerIcon,
                color: AppColors.insOcre,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.finFeesEditorLevels,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.finFeesEditorLevelCount(selected.length),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, c) {
              if (c.maxWidth < AppBreakpoints.dialogCompactMax) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cycleField,
                    const SizedBox(height: AppSpacing.md),
                    classes,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cycleField),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: classes),
                ],
              );
            },
          ),
          if (ordered.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final l in ordered)
                  InputChip(
                    label: Text(l.name),
                    avatar: const Icon(
                      Icons.circle,
                      size: AppDimensions.finFeesChipDot,
                      color: AppColors.bleuProfond,
                    ),
                    backgroundColor: AppColors.finFeesIconBlueSoft,
                    side: const BorderSide(
                      color: AppColors.finFeesIconBlueBorder,
                    ),
                    shape: const StadiumBorder(),
                    deleteIcon: const Icon(
                      Icons.close,
                      size: AppDimensions.finFeesChipClose,
                      color: AppColors.textSecondary,
                    ),
                    labelStyle: AppTypography.labelMedium.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                    deleteButtonTooltipMessage: l10n.finFeesEditorRemoveLevel(
                      l.name,
                    ),
                    onDeleted: () => onToggle(l.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.finFeesEditorCycleHint,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
