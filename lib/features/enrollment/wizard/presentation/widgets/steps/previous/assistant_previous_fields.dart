import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Dans une autre école » : école, année, cycle, classe, moyenne, place,
/// année réussie (R8). Chez nous ([ourSchool]) : les mêmes, sans l'école.
/// Communs à l'assistant et à la modification du dossier.
class AssistantPreviousFields extends StatelessWidget {
  final AssistantPreviousYear value;
  final List<LevelGroupOption> structure;

  /// « 2026-2027 » : les dix années d'avant sont proposées.
  final String? yearName;
  final String? rateError;
  final ValueChanged<AssistantPreviousYear> onChanged;
  final TextEditingController school;
  final TextEditingController rate;
  final TextEditingController rank;
  final bool ourSchool;

  const AssistantPreviousFields({
    super.key,
    required this.value,
    required this.structure,
    required this.yearName,
    required this.onChanged,
    this.rateError,
    required this.school,
    required this.rate,
    required this.rank,
    this.ourSchool = false,
  });

  /// Un dossier relu ne garde pas l'id du cycle : il se déduit de la classe,
  /// sinon de son nom.
  LevelGroupOption? get _group {
    final p = value;
    LevelGroupOption? where(bool Function(LevelGroupOption g) test) =>
        structure.where(test).firstOrNull;
    if (p.levelGroupId != null) {
      return where((g) => g.group.id == p.levelGroupId);
    }
    final byLevel = p.levelId == null
        ? null
        : where((g) => g.levels.any((l) => l.id == p.levelId));
    final name = (p.levelGroupName ?? '').trim();
    return byLevel ??
        (name.isEmpty ? null : where((g) => g.group.name == name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = value;
    final group = _group;
    final level =
        group?.levels.where((l) => l.id == p.levelId).firstOrNull ??
        group?.levels.where((l) => l.name == p.levelName).firstOrNull;
    final years = AssistantPreviousStep.pastYears(yearName);
    return WizardFieldsGrid(
      fields: [
        if (!ourSchool)
          WizardGridField(
            EteeloTextInput(
              label: l10n.asstPreviousSchoolName,
              controller: school,
              onChanged: (v) => onChanged(p.copyWith(schoolName: v)),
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
            onChanged: (v) => onChanged(p.copyWith(academicYear: () => v)),
          ),
        ),
        WizardGridField(
          EteeloSelectInput<String>(
            label: l10n.asstPreviousCycle,
            value: group?.group.id,
            items: [
              for (final g in structure)
                EteeloSelectItem(value: g.group.id, label: g.group.name),
            ],
            onChanged: (id) {
              final g = structure.where((x) => x.group.id == id).firstOrNull;
              onChanged(
                p.copyWith(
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
            value: level?.id,
            items: [
              for (final l in group?.levels ?? const [])
                EteeloSelectItem(value: l.id, label: l.name),
            ],
            onChanged: (id) {
              final level = group?.levels.where((l) => l.id == id).firstOrNull;
              onChanged(
                p.copyWith(levelId: () => id, levelName: () => level?.name),
              );
            },
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousRate,
            controller: rate,
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            errorText: rateError,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (v) => onChanged(
              p.copyWith(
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
                onChanged(p.copyWith(rank: () => int.tryParse(v.trim()))),
          ),
        ),
        WizardGridField(
          AssistantTwoWayChoice(
            label: l10n.asstPreviousPassed,
            yes: l10n.asstPreviousPassedYes,
            no: l10n.asstPreviousPassedNo,
            value: p.validated,
            onChanged: (v) => onChanged(p.copyWith(validated: () => v)),
          ),
          span: 2,
        ),
      ],
    );
  }
}
