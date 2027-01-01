import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les enseignants à proposer, leur recherche et le retrait.
class HomeroomChoices extends StatefulWidget {
  final List<HomeroomCandidate> teachers;

  /// `null` : personne.
  final String? chosen;
  final bool enabled;
  final ValueChanged<String?> onChosen;

  const HomeroomChoices({
    super.key,
    required this.teachers,
    required this.chosen,
    required this.enabled,
    required this.onChosen,
  });

  static String nameOf(HomeroomCandidate t) => PersonNameFormat.full(
    lastName: t.lastName,
    surname: t.surname,
    firstName: t.firstName,
  );

  @override
  State<HomeroomChoices> createState() => _HomeroomChoicesState();
}

class _HomeroomChoicesState extends State<HomeroomChoices> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teachers = widget.teachers;
    final note = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    if (teachers.isEmpty) return Text(l10n.clsListHomeroomNobody, style: note);
    final shown = [
      for (final t in teachers)
        if (StudentSearch.hasAllWords([
          t.lastName,
          t.surname,
          t.firstName,
        ], _search.text))
          t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        EteeloTextInput(
          label: l10n.clsListHomeroomSearch,
          controller: _search,
          capitalization: EteeloTextCapitalization.none,
        ),
        if (shown.isEmpty)
          Text(l10n.clsListHomeroomNone, style: note)
        else
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: AppDimensions.clsListTeacherList,
            ),
            child: Material(
              color: AppColors.surfaceRaised,
              child: ListView(
                shrinkWrap: true,
                children: [for (final t in shown) _teacher(t)],
              ),
            ),
          ),
        if (widget.chosen != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: widget.enabled ? () => widget.onChosen(null) : null,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                minimumSize: const Size.square(AppDimensions.minTouchTarget),
              ),
              icon: const Icon(Icons.person_remove_outlined),
              label: Text(l10n.clsListHomeroomRemove),
            ),
          ),
      ],
    );
  }

  Widget _teacher(HomeroomCandidate t) {
    final chosen = t.id == widget.chosen;
    return ListTile(
      selected: chosen,
      enabled: widget.enabled,
      selectedTileColor: AppColors.bleuArdoiseSoft,
      title: Text(
        HomeroomChoices.nameOf(t),
        style: AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
      ),
      trailing: chosen
          ? const Icon(Icons.check_circle, color: AppColors.bleuArdoise)
          : null,
      onTap: () => widget.onChosen(t.id),
    );
  }
}
