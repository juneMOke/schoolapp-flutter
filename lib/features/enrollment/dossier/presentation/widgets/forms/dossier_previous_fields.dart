import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les champs de l'an dernier, ceux de l'étape de l'assistant : école,
/// année, cycle, classe (listes de l'école), moyenne, place, année réussie.
class DossierPreviousFields extends StatelessWidget {
  final AssistantPreviousYear value;
  final List<SchoolLevelGroupBundle> structure;

  /// « 2026-2027 » : les dix années d'avant sont proposées.
  final String? yearName;
  final TextEditingController school;
  final TextEditingController rate;
  final TextEditingController rank;
  final String? rateError;
  final ValueChanged<AssistantPreviousYear> onChanged;

  const DossierPreviousFields({
    super.key,
    required this.value,
    required this.structure,
    required this.yearName,
    required this.school,
    required this.rate,
    required this.rank,
    required this.rateError,
    required this.onChanged,
  });

  /// Le cycle relu porte son nom seul (le dossier ne garde pas son id).
  SchoolLevelGroupBundle? get _group {
    final p = value;
    return structure.where((g) => g.group.id == p.levelGroupId).firstOrNull ??
        structure
            .where(
              (g) =>
                  (p.levelGroupName ?? '').isNotEmpty &&
                  g.group.name == p.levelGroupName,
            )
            .firstOrNull;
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
    return WizardFieldsGridScope(
      threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
      child: WizardFieldsGrid(
        maxColumns: 2,
        fields: [
          WizardGridField(
            EteeloTextInput(
              label: l10n.asstPreviousSchoolName,
              controller: school,
              onChanged: (v) => onChanged(p.copyWith(schoolName: v)),
            ),
            fullWidth: true,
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
                final l = group?.levels.where((x) => x.id == id).firstOrNull;
                onChanged(
                  p.copyWith(levelId: () => id, levelName: () => l?.name),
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
          ),
        ],
      ),
    );
  }
}
