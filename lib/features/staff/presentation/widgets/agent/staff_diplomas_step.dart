import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_diploma.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_field_messages.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_diploma_rows.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 4 · Diplômes — du plus élevé au plus ancien. Facultatifs : un
/// dossier incomplet n'empêche jamais d'enregistrer l'agent.
class StaffDiplomasStep extends StatelessWidget {
  final StaffAgentState state;
  final ValueChanged<StaffMemberDraft Function(StaffMemberDraft)> onChanged;

  const StaffDiplomasStep({
    super.key,
    required this.state,
    required this.onChanged,
  });

  static const StaffDiploma _blank = StaffDiploma(level: '', title: '');

  static List<StaffDiploma> _rowsOf(StaffMemberDraft draft) =>
      draft.diplomas.isEmpty ? const [_blank] : draft.diplomas;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editable = state.isProfileEditable;
    return StaffFormBlock(
      title: l10n.staffBlockDiplomas,
      subtitle: switch ((editable, state.isCreating)) {
        (false, _) => null,
        (_, true) => l10n.staffBlockDiplomasCreateHint,
        _ => l10n.staffBlockDiplomasHint,
      },
      icon: Icons.school_outlined,
      style: StaffStepStyle.of(3),
      children: editable ? _inputs(l10n) : _read(l10n),
    );
  }

  List<Widget> _read(AppLocalizations l10n) {
    final diplomas = state.draft.diplomas;
    if (diplomas.isEmpty) {
      return [
        Text(
          state.rights.profile
              ? l10n.hrAgentDiplomasNone
              : l10n.staffDiplomasNone,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textMutedAa,
          ),
        ),
      ];
    }
    return [
      for (final (index, diploma) in diplomas.indexed)
        StaffDiplomaLine(diploma: diploma, first: index == 0),
    ];
  }

  List<Widget> _inputs(AppLocalizations l10n) {
    final rows = _rowsOf(state.draft);
    final error = StaffFieldMessages.forField(
      l10n,
      state.visibleErrors,
      StaffField.diplomas,
    );
    return [
      if (error != null) EteeloNotice.error(error),
      for (final (index, diploma) in rows.indexed)
        StaffDiplomaFields(
          diploma: diploma,
          canRemove: rows.length > 1,
          onChanged: (value) => onChanged((d) {
            final next = [..._rowsOf(d)];
            next[index] = value;
            return d.copyWith(diplomas: next);
          }),
          onRemove: () => onChanged(
            (d) => d.copyWith(
              diplomas: [
                for (final (i, item) in d.diplomas.indexed)
                  if (i != index) item,
              ],
            ),
          ),
        ),
      const SizedBox(height: AppSpacing.xs),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: EteeloButton.secondary(
          label: l10n.staffDiplomaAdd,
          icon: Icons.add,
          fullWidth: false,
          onPressed: () =>
              onChanged((d) => d.copyWith(diplomas: [..._rowsOf(d), _blank])),
        ),
      ),
    ];
  }
}
