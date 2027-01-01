import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/list/cote_student_query.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _radius = BorderRadius.all(
  Radius.circular(AppDimensions.coteListControlRadius),
);

/// « Rechercher un élève » : le champ sable de la liste, sans cadre au repos.
class CoteStudentSearch extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const CoteStudentSearch({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hint = AppLocalizations.of(context)!.coteListSearchHint;
    final target = pointerTarget(context, AppDimensions.coteListControl);
    return Semantics(
      label: hint,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.noirChaud,
          letterSpacing: 0,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.papier,
          hintText: hint,
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: AppColors.textMutedAa,
            letterSpacing: 0,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: (target - AppDimensions.coteListSearchLine) / 2,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: AppDimensions.coteListSearchIcon,
            color: AppColors.textMutedAa,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: AppDimensions.coteListSearchIconSlot,
          ),
          constraints: BoxConstraints(minHeight: target),
          border: const OutlineInputBorder(
            borderRadius: _radius,
            borderSide: BorderSide.none,
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: _radius,
            borderSide: BorderSide.none,
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: _radius,
            borderSide: BorderSide(
              color: AppColors.bleuArdoise,
              width: AppDimensions.coteCellStrongBorder,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tous · À compléter · Complets : trois parts égales, le choix en blanc.
class CoteStudentFilterBar extends StatelessWidget {
  final CoteStudentFilter selected;
  final ValueChanged<CoteStudentFilter> onSelected;
  final Map<CoteStudentFilter, int> counts;

  const CoteStudentFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.coteListFilterSemantics,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.papier,
          borderRadius: _radius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.coteListFilterInset),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final filter in CoteStudentFilter.values)
                  Expanded(
                    child: _Part(
                      label: switch (filter) {
                        CoteStudentFilter.all => l10n.coteListFilterAll,
                        CoteStudentFilter.todo => l10n.coteListFilterTodo,
                        CoteStudentFilter.done => l10n.coteListFilterDone,
                      },
                      count: counts[filter] ?? 0,
                      selected: filter == selected,
                      onTap: () => onSelected(filter),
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

class _Part extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _Part({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  static const _partRadius = BorderRadius.all(
    Radius.circular(AppDimensions.coteListFilterRadius),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        constraints: BoxConstraints(
          minHeight:
              pointerTarget(context, AppDimensions.coteListFilter) -
              2 * AppDimensions.coteListFilterInset,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceRaised : Colors.transparent,
          borderRadius: _partRadius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: _partRadius,
            child: Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label),
                    TextSpan(
                      text: ' $count',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppTypography.coteGridScale.copyWith(
                  color: selected
                      ? AppColors.bleuProfond
                      : AppColors.textMutedAa,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
