import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/keyboard/search_shortcuts.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le filtre à gauche, la recherche à droite ; l'un sous l'autre quand la page
/// est étroite, et les filtres effaçables dessous.
class PayrollFilterBar<T> extends StatelessWidget {
  final List<HrSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String filterLabel;
  final String text;
  final ValueChanged<String> onText;
  final List<Widget> chips;

  const PayrollFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.filterLabel,
    required this.text,
    required this.onText,
    this.chips = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final segments = HrSegments<T>(
      options: options,
      selected: selected,
      onSelected: onSelected,
      semanticsLabel: filterLabel,
    );
    final search = DebouncedSearchField(
      query: text,
      label: l10n.payrollSearchHint,
      hint: l10n.payrollSearchHint,
      onChanged: onText,
      hideLabel: true,
      clearLabel: l10n.selectSearchClear,
    );
    return SearchFocusShortcut(
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            if (box.maxWidth >= AppBreakpoints.payrollListFullMin)
              Row(
                spacing: AppSpacing.lg,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: segments,
                    ),
                  ),
                  SizedBox(width: AppDimensions.hrFileSearchMin, child: search),
                ],
              )
            else ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: segments,
              ),
              search,
            ],
            if (chips.isNotEmpty)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: chips,
              ),
          ],
        ),
      ),
    );
  }
}
