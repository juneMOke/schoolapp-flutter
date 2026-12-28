import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/secondary_button.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_picker_rows.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_search_field.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le choix de la classe : la recherche, puis Cycle · Niveau · Classe. Dans
/// une fenêtre de moins de 480 dp de haut, la classe choisie se résume en une
/// ligne avec « Changer ».
class ClassPickerCard extends StatefulWidget {
  final List<TimetableClassOption> options;
  final List<TimetableCycle> cycles;
  final String? selectedId;
  final bool canWrite;
  final ValueChanged<String?> onSelected;

  const ClassPickerCard({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    this.cycles = const [],
    this.canWrite = false,
  });

  @override
  State<ClassPickerCard> createState() => _ClassPickerCardState();
}

class _ClassPickerCardState extends State<ClassPickerCard> {
  final _search = FocusNode();
  bool _changing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(String? id) {
    setState(() => _changing = false);
    widget.onSelected(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final selected = widget.options
        .where((o) => o.classroomId == widget.selectedId)
        .firstOrNull;
    final low = size.height < AppBreakpoints.timetablePickerCollapseMaxHeight;
    if (low && selected != null && !_changing) {
      return TimetableCard(
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.classTimetablePickerSummary(
                  selected.name,
                  selected.cycleName,
                  selected.levelName,
                ),
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SecondaryButton(
              label: l10n.classTimetableChange,
              fullWidth: false,
              onPressed: () => setState(() => _changing = true),
            ),
          ],
        ),
      );
    }
    final title = Text(
      l10n.classTimetableClass,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w700,
      ),
    );
    final search = TimetableClassSearch(
      options: widget.options,
      canWrite: widget.canWrite,
      onSelected: _pick,
      focusNode: _search,
    );
    return PageActionShortcut(
      action: PageAction.find,
      onInvoke: _search.requestFocus,
      child: TimetableCard(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow =
                constraints.maxWidth < AppBreakpoints.formGridTwoColMin;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (narrow) ...[
                  title,
                  const SizedBox(height: AppSpacing.sm),
                  search,
                ] else
                  Row(
                    children: [
                      Expanded(child: title),
                      SizedBox(
                        width: AppDimensions.agdTtSearchWidth,
                        child: search,
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.xs),
                ClassPickerRows(
                  options: widget.options,
                  cycles: widget.cycles,
                  selectedId: widget.selectedId,
                  canWrite: widget.canWrite,
                  onSelected: _pick,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
