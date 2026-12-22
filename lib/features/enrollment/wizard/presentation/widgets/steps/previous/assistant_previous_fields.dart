import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Dans une autre école » : école, année, cycle, classe, moyenne, place,
/// année réussie (R8). Chez nous ([ourSchool]) : les mêmes, sans l'école.
class AssistantPreviousFields extends StatelessWidget {
  final AssistantState state;
  final TextEditingController school;
  final TextEditingController rate;
  final TextEditingController rank;
  final bool ourSchool;

  const AssistantPreviousFields({
    super.key,
    required this.state,
    required this.school,
    required this.rate,
    required this.rank,
    this.ourSchool = false,
  });

  AssistantPreviousYear get _p => state.form.previousYear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = this.state;
    final cubit = context.read<AssistantCubit>();
    void set(AssistantPreviousYear p) => cubit.updatePreviousYear(p);
    final p = state.form.previousYear;
    final group = state.structure
        .where(
          // Un brouillon relu ne garde que la classe : son cycle s'en déduit.
          (g) => p.levelGroupId == null
              ? p.levelId != null && g.levels.any((l) => l.id == p.levelId)
              : g.group.id == p.levelGroupId,
        )
        .firstOrNull;
    final years = AssistantPreviousStep.pastYears(state.academicYearName);
    return WizardFieldsGrid(
      fields: [
        if (!ourSchool)
          WizardGridField(
            EteeloTextInput(
              label: l10n.asstPreviousSchoolName,
              controller: school,
              onChanged: (v) => set(_p.copyWith(schoolName: v)),
            ),
            span: 2,
          ),
        WizardGridField(
          EteeloSelectInput<String>(
            label: l10n.asstPreviousAcademicYear,
            value: years.contains(p.academicYear) ? p.academicYear : null,
            items: [
              for (final y in years) EteeloSelectItem(value: y, label: y),
            ],
            onChanged: (v) => set(_p.copyWith(academicYear: () => v)),
          ),
        ),
        WizardGridField(
          EteeloSelectInput<String>(
            label: l10n.asstPreviousCycle,
            value: group?.group.id,
            items: [
              for (final g in state.structure)
                EteeloSelectItem(value: g.group.id, label: g.group.name),
            ],
            onChanged: (id) {
              final g = state.structure
                  .where((x) => x.group.id == id)
                  .firstOrNull;
              set(
                _p.copyWith(
                  levelGroupId: () => id,
                  levelGroupName: () => g?.group.name,
                  levelId: () => null,
                  levelName: () => null,
                ),
              );
            },
          ),
        ),
        WizardGridField(
          EteeloSelectInput<String>(
            label: l10n.asstPreviousLevel,
            value: group?.levels.any((l) => l.id == p.levelId) == true
                ? p.levelId
                : null,
            items: [
              for (final l in group?.levels ?? const [])
                EteeloSelectItem(value: l.id, label: l.name),
            ],
            onChanged: (id) {
              final level = group?.levels.where((l) => l.id == id).firstOrNull;
              set(_p.copyWith(levelId: () => id, levelName: () => level?.name));
            },
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousRate,
            controller: rate,
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            errorText: state.issues.contains(AssistantIssue.rateOutOfRange)
                ? l10n.asstErrorRate
                : null,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (v) => set(
              _p.copyWith(
                rate: () => double.tryParse(v.replaceAll(',', '.').trim()),
              ),
            ),
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousRank,
            controller: rank,
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) =>
                set(_p.copyWith(rank: () => int.tryParse(v.trim()))),
          ),
        ),
        WizardGridField(
          AssistantTwoWayChoice(
            label: l10n.asstPreviousPassed,
            yes: l10n.asstPreviousPassedYes,
            no: l10n.asstPreviousPassedNo,
            value: p.validated,
            onChanged: (v) => set(_p.copyWith(validated: () => v)),
          ),
          span: 2,
        ),
      ],
    );
  }
}
