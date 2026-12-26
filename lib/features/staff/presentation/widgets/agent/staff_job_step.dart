import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_field_error_semantics.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_job_catalog.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_field_messages.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_seniority_text.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_branches_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_day_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_read_value.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 3 · Poste : catégorie, fonction (liste dépendante), date d'entrée,
/// grade (lu par la paie) et, pour un enseignant, les matières qu'il déclare
/// pouvoir tenir.
class StaffJobStep extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final ValueChanged<StaffMemberDraft Function(StaffMemberDraft)> onChanged;

  const StaffJobStep({
    super.key,
    required this.state,
    required this.today,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editable = state.isProfileEditable;
    return StaffFormBlock(
      title: l10n.staffBlockJob,
      subtitle: editable ? l10n.staffBlockJobHint : null,
      icon: Icons.work_outline,
      style: StaffStepStyle.of(2),
      children: [
        StaffFieldGrid(
          columns: 3,
          children: editable ? _inputs(l10n) : _read(l10n),
        ),
      ],
    );
  }

  List<Widget> _read(AppLocalizations l10n) {
    final draft = state.draft;
    final entry = draft.entryDate;
    return [
      StaffReadValue(
        label: l10n.staffFieldCategory,
        value: draft.category == null
            ? null
            : StaffLabels.category(l10n, draft.category!),
      ),
      StaffReadValue(label: l10n.staffFieldJob, value: draft.jobTitle),
      StaffReadValue(
        label: l10n.staffFieldEntryDate,
        value: entry == null ? null : formatIsoDay(entry),
      ),
      if (draft.isTeacher)
        StaffFieldSpan(
          span: 2,
          child: StaffReadValue(
            label: l10n.hrAgentBranches,
            value: draft.branches.join(', '),
          ),
        ),
      StaffReadValue(
        label: l10n.hrAgentSeniorityLabel,
        value: staffSeniorityText(l10n, entry, today),
      ),
      StaffReadValue(label: l10n.staffFieldGrade, value: draft.grade),
    ];
  }

  List<Widget> _inputs(AppLocalizations l10n) {
    final draft = state.draft;
    String? error(StaffField field) =>
        StaffFieldMessages.forField(l10n, state.visibleErrors, field);
    final jobs = StaffJobCatalog.jobsFor(
      draft.category,
      current: draft.jobTitle,
    );
    return [
      StaffFieldErrorSemantics(
        errorText: error(StaffField.category),
        child: EteeloSelectInput<String>(
          label: l10n.staffFieldCategory,
          required: true,
          placeholder: l10n.hrAgentPickCategory,
          value: draft.category?.wire,
          errorText: error(StaffField.category),
          items: [
            for (final category in StaffCategory.values)
              EteeloSelectItem(
                value: category.wire,
                label: StaffLabels.category(l10n, category),
              ),
          ],
          // Changer de catégorie vide la fonction : l'ancienne n'est plus dans
          // la liste proposée. Retoucher la même ne perd rien.
          onChanged: (wire) => onChanged(
            (d) => wire == d.category?.wire
                ? d
                : d.copyWith(
                    category: () => StaffCategory.fromWire(wire),
                    jobTitle: '',
                  ),
          ),
        ),
      ),
      StaffFieldErrorSemantics(
        errorText: error(StaffField.jobTitle),
        child: EteeloSelectInput<String>(
          label: l10n.staffFieldJob,
          required: true,
          enabled: draft.category != null,
          placeholder: draft.category == null
              ? l10n.staffPickCategoryFirst
              : null,
          value: draft.jobTitle.isEmpty ? null : draft.jobTitle,
          errorText: error(StaffField.jobTitle),
          items: [
            for (final job in jobs) EteeloSelectItem(value: job, label: job),
          ],
          onChanged: (v) => onChanged((d) => d.copyWith(jobTitle: v ?? '')),
        ),
      ),
      StaffDayField(
        label: l10n.staffFieldEntryDate,
        value: draft.entryDate,
        required: true,
        errorText: error(StaffField.entryDate),
        onChanged: (v) => onChanged((d) => d.copyWith(entryDate: () => v)),
      ),
      if (draft.isTeacher)
        StaffFieldSpan(
          span: 2,
          child: StaffBranchesField(
            branches: draft.branches,
            onChanged: (v) => onChanged((d) => d.copyWith(branches: v)),
          ),
        ),
      // Un code (`L2`, `A1`) : la saisie part telle quelle.
      StaffSyncedTextInput(
        value: draft.grade,
        label: l10n.staffFieldGrade,
        placeholder: l10n.staffFieldGradeHint,
        capitalization: EteeloTextCapitalization.none,
        onChanged: (v) => onChanged((d) => d.copyWith(grade: v)),
      ),
    ];
  }
}
