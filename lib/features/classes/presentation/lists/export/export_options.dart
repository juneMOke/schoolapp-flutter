import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_rail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un contenu possible et ses classes, telles que la tablette les connaît.
typedef ExportChoice = ({String name, List<BoardClass> classes});

/// Contenu, format, modèle, colonnes, ordre et désactivés.
class ExportOptionsForm extends StatelessWidget {
  final ListsEnv env;
  final List<ExportChoice> scopes;
  final int scope;
  final ClassListOptions options;
  final int pages;
  final ValueChanged<int> onScope;
  final ValueChanged<ClassListOptions> onOptions;

  const ExportOptionsForm({
    super.key,
    required this.env,
    required this.scopes,
    required this.scope,
    required this.options,
    required this.pages,
    required this.onScope,
    required this.onOptions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pdf = options.format == ClassListFormat.pdf;
    final suspended = scopes[scope].classes.any((c) => c.suspended.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        if (scopes.length > 1)
          _Field(
            l10n.clsListExportScope,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.tight,
              children: [
                ListsRail<int>(
                  semanticsLabel: l10n.clsListExportScope,
                  selected: scope,
                  onSelected: onScope,
                  options: [
                    for (final (i, s) in scopes.indexed)
                      RailOption(
                        i,
                        s.name,
                        count: options.printable(s.classes).length,
                      ),
                  ],
                ),
                Text(
                  pdf
                      ? l10n.clsListExportPages(pages)
                      : l10n.clsListExportSheets(pages),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        _Field(
          l10n.clsListExportFormat,
          ListsRail<ClassListFormat>(
            semanticsLabel: l10n.clsListExportFormat,
            accent: pdf ? AppColors.terreCuite : AppColors.clsListXlsxInk,
            selected: options.format,
            onSelected: (f) => onOptions(options.copyWith(format: f)),
            options: [
              RailOption(
                ClassListFormat.pdf,
                l10n.clsListPdf,
                icon: Icons.description_outlined,
              ),
              RailOption(
                ClassListFormat.xlsx,
                l10n.clsListExcel,
                icon: Icons.grid_view_outlined,
              ),
            ],
          ),
        ),
        _Field(
          l10n.clsListExportModel,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.tight,
            children: [
              for (final model in ClassListModel.values)
                _ModelCard(
                  model: model,
                  selected: model == options.model,
                  onTap: () => onOptions(options.copyWith(model: model)),
                ),
            ],
          ),
        ),
        _Field(
          l10n.clsListExportColumns,
          Wrap(
            spacing: AppSpacing.tight,
            children: [
              for (final column in ClassListColumn.allowed(
                personal: env.personal,
              ))
                _Choice(
                  label: switch (column) {
                    ClassListColumn.matricule => l10n.clsListFieldMatricule,
                    ClassListColumn.gender => l10n.clsListColGender,
                    ClassListColumn.birthDate => l10n.clsListFieldBirth,
                    ClassListColumn.guardian => l10n.clsListColGuardian,
                    ClassListColumn.phone => l10n.clsListFieldPhone,
                  },
                  selected: options.columns.contains(column),
                  onTap: () => onOptions(options.toggle(column)),
                ),
            ],
          ),
        ),
        _Field(
          l10n.clsListExportOrder,
          ListsRail<ClassListOrder>(
            semanticsLabel: l10n.clsListExportOrder,
            selected: options.order,
            onSelected: (o) => onOptions(options.copyWith(order: o)),
            options: [
              RailOption(ClassListOrder.alphabetical, l10n.clsListOrderAlpha),
              RailOption(ClassListOrder.girlsFirst, l10n.clsListOrderGirls),
            ],
          ),
        ),
        // Gardé tant qu'il est coché : il doit pouvoir se décocher.
        if (suspended || options.includeSuspended)
          _Choice(
            label: l10n.clsListIncludeSuspended,
            selected: options.includeSuspended,
            onTap: () => onOptions(
              options.copyWith(includeSuspended: !options.includeSuspended),
            ),
          ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final Widget child;

  const _Field(this.label, this.child);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.tight,
    children: [
      Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      child,
    ],
  );
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    labelStyle: AppTypography.labelMedium.copyWith(
      color: selected ? AppColors.bleuArdoise : AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    ),
    selected: selected,
    showCheckmark: selected,
    checkmarkColor: AppColors.bleuArdoise,
    backgroundColor: AppColors.surfaceRaised,
    selectedColor: AppColors.bleuArdoiseSoft,
    shape: const StadiumBorder(),
    side: BorderSide(
      color: selected ? AppColors.bleuArdoise : AppColors.border,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    onSelected: (_) => onTap(),
  );
}

class _ModelCard extends StatelessWidget {
  final ClassListModel model;
  final bool selected;
  final VoidCallback onTap;

  const _ModelCard({
    required this.model,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = etReduceMotion(context);
    final (icon, title, hint) = switch (model) {
      ClassListModel.simple => (
        Icons.checklist_rounded,
        l10n.clsListModelSimple,
        l10n.clsListModelSimpleHint,
      ),
      ClassListModel.rollCall => (
        Icons.calendar_today_outlined,
        l10n.clsListModelRollCall,
        l10n.clsListModelRollCallHint,
      ),
      ClassListModel.signature => (
        Icons.draw_outlined,
        l10n.clsListModelSignature,
        l10n.clsListModelSignatureHint,
      ),
    };
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label: '$title, $hint',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.clsListGirlsSoft : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: selected ? AppColors.terreCuite : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.clsListModelIcon,
                  height: AppDimensions.clsListModelIcon,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.terreCuite
                        : AppColors.clsListTrack,
                    borderRadius: AppRadius.brSm,
                  ),
                  child: Icon(
                    icon,
                    size: AppDimensions.detailMiniIconSize,
                    color: selected
                        ? AppColors.textOnDark
                        : AppColors.bleuArdoise,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        hint,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: still ? Duration.zero : AppMotion.emphasis,
                  curve: AppMotion.spring,
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: AppDimensions.hrInsightIconSize,
                    color: AppColors.terreCuite,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
