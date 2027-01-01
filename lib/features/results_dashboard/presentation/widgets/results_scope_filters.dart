import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres Cycle · Niveau · Classe d'un onglet (I4), et ce qui les suit à
/// droite (« Saisie des notes »).
class ResultsScopeFilters extends StatelessWidget {
  final ResultsScopeCatalog catalog;
  final ResultsQuestion question;
  final ValueChanged<ResultsQuestion> onAsk;
  final Widget? trailing;

  /// Le filtre Classe n'apparaît qu'une fois le niveau choisi.
  final bool classOnceLevel;

  const ResultsScopeFilters({
    super.key,
    required this.catalog,
    required this.question,
    required this.onAsk,
    this.trailing,
    this.classOnceLevel = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final path = catalog.pathOf(question);
    final cycle = _Select(
      label: l10n.rtbPickerCycle,
      all: l10n.rtbAllCycles,
      value: path.cycleId,
      items: catalog.cycles,
      onChanged: (id) => onAsk(
        id == null
            ? question.withScope(ResultsScope.school, null)
            : question.withScope(ResultsScope.cycle, id),
      ),
    );
    final level = _Select(
      label: l10n.rtbPickerLevel,
      all: l10n.rtbAllLevels,
      value: path.levelId,
      // Sans cycle choisi, tous les niveaux : le niveau suffit à situer.
      items: path.cycleId == null
          ? catalog.levels
          : catalog.levelsOf(path.cycleId),
      onChanged: (id) => onAsk(
        id != null
            ? question.withScope(ResultsScope.level, id)
            : path.cycleId == null
            ? question.withScope(ResultsScope.school, null)
            : question.withScope(ResultsScope.cycle, path.cycleId),
      ),
    );
    final room = _Select(
      label: l10n.rtbPickerClassroom,
      all: l10n.rtbAllClassrooms,
      value: path.classroomId,
      items: path.levelId != null
          ? catalog.classroomsOf(path.levelId)
          : [
              for (final l
                  in path.cycleId == null
                      ? catalog.levels
                      : catalog.levelsOf(path.cycleId))
                ...catalog.classroomsOf(l.id),
            ],
      selectedLabel: l10n.rdClassLabel,
      onChanged: (id) => onAsk(
        id != null
            ? question.withScope(ResultsScope.classroom, id)
            : path.levelId == null
            ? question.withScope(ResultsScope.school, null)
            : question.withScope(ResultsScope.level, path.levelId),
      ),
    );
    final showRoom = !classOnceLevel || path.levelId != null;
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.filter_alt_outlined,
          size: AppSpacing.lg,
          color: AppColors.terreCuite,
        ),
        const SizedBox(width: AppSpacing.tight),
        Text(
          l10n.rdFilter,
          style: AppTypography.resultsBannerControl.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
    const gap = SizedBox(width: AppDimensions.rdFilterPad);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            constraints.maxWidth < AppBreakpoints.resultsFiltersRowMin;
        final oneLine =
            constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin;
        return ResultsBoardCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdTilePad,
            vertical: AppDimensions.rdFilterPad,
          ),
          child: narrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(child: cycle),
                        gap,
                        Expanded(child: level),
                      ],
                    ),
                    if (showRoom) ...[
                      const SizedBox(height: AppDimensions.rdFilterPad),
                      room,
                    ],
                    if (trailing != null) ...[
                      const SizedBox(height: AppDimensions.rdFilterPad),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: trailing,
                      ),
                    ],
                  ],
                )
              : Row(
                  children: [
                    if (oneLine) ...[title, gap],
                    _sized(oneLine, AppDimensions.rdFilterCycle, cycle),
                    gap,
                    _sized(oneLine, AppDimensions.rdFilterLevel, level),
                    if (showRoom) ...[
                      gap,
                      _sized(oneLine, AppDimensions.rdFilterCycle, room),
                    ],
                    if (trailing != null) ...[
                      gap,
                      if (oneLine)
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: trailing,
                          ),
                        )
                      else
                        trailing!,
                    ],
                  ],
                ),
        );
      },
    );
  }

  static Widget _sized(bool fixed, double width, Widget child) =>
      fixed ? SizedBox(width: width, child: child) : Expanded(child: child);
}

class _Select extends StatelessWidget {
  final String label;
  final String all;
  final String? value;
  final List<ResultsScopeItem> items;
  final String Function(String name)? selectedLabel;
  final ValueChanged<String?> onChanged;

  const _Select({
    required this.label,
    required this.all,
    required this.value,
    required this.items,
    required this.onChanged,
    this.selectedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final current = items.where((i) => i.id == value).firstOrNull?.label;
    final shown = current == null
        ? all
        : selectedLabel?.call(current) ?? current;
    Widget item(String? id, String text) => MenuItemButton(
      onPressed: () => onChanged(id),
      trailingIcon: id == value
          ? const Icon(
              Icons.check_rounded,
              size: AppSpacing.lg,
              color: AppColors.terreCuite,
            )
          : null,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(AppDimensions.rdFilterCycle, AppDimensions.minTouchTarget),
        ),
      ),
      child: Text(text),
    );
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.rdFilterRadius),
    );
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColors.surfaceRaised),
        maximumSize: WidgetStatePropertyAll(
          Size(double.infinity, MediaQuery.sizeOf(context).height / 2),
        ),
      ),
      menuChildren: [
        item(null, all),
        for (final i in items) item(i.id, i.label),
      ],
      builder: (context, menu, _) => Semantics(
        button: true,
        label: label,
        value: shown,
        excludeSemantics: true,
        onTap: menu.open,
        child: Material(
          color: AppColors.surfaceRaised,
          shape: const RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: AppColors.rdSelectBorder),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () => menu.isOpen ? menu.close() : menu.open(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: pointerTarget(context, AppDimensions.rdFilterHeight),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        shown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.bleuProfond,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.expand_more_rounded,
                      size: AppDimensions.rdTabIcon,
                      color: AppColors.textSecondary,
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
}
