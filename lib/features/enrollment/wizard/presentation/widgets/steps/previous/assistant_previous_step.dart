import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 3 · Année précédente (facultative, R8) : autre école (ou déjà chez
/// nous) ou première école. Le cycle et la classe se choisissent dans la
/// liste de l'école : leur id sert la proposition de classe (R9).
class AssistantPreviousStep extends StatefulWidget {
  const AssistantPreviousStep({super.key});

  /// Les dix années qui précèdent l'année en cours (« 2026-2027 »).
  static List<String> pastYears(String? current) {
    final start = int.tryParse((current ?? '').split('-').first.trim());
    if (start == null) return const [];
    return [for (var k = 1; k <= 10; k++) '${start - k}-${start - k + 1}'];
  }

  @override
  State<AssistantPreviousStep> createState() => _AssistantPreviousStepState();
}

class _AssistantPreviousStepState extends State<AssistantPreviousStep> {
  late final AssistantCubit _cubit;
  late final TextEditingController _school;
  late final TextEditingController _rate;
  late final TextEditingController _rank;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    final initial = _cubit.state.form.previousYear;
    _school = TextEditingController(text: initial.schoolName);
    _rate = TextEditingController(text: _fmtRate(initial.rate));
    _rank = TextEditingController(text: initial.rank?.toString() ?? '');
  }

  static String _fmtRate(double? r) => r == null
      ? ''
      : r == r.roundToDouble()
      ? r.toInt().toString()
      : r.toString();

  AssistantPreviousYear get _p => _cubit.state.form.previousYear;

  void _set(AssistantPreviousYear p) => _cubit.updatePreviousYear(p);

  @override
  void dispose() {
    for (final c in [_school, _rate, _rank]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AssistantCubit, AssistantState>(
      buildWhen: (a, b) =>
          a.form.previousYear != b.form.previousYear || a.issues != b.issues,
      builder: (context, state) {
        final p = state.form.previousYear;
        final cards = [
          AssistantChoiceCard(
            icon: Icons.menu_book_outlined,
            title: l10n.asstPreviousSchoolElsewhere,
            hint: l10n.asstPreviousSchoolElsewhereHint,
            selected: p.schooling == PreviousSchooling.elsewhere,
            onTap: () =>
                _set(_p.copyWith(schooling: PreviousSchooling.elsewhere)),
          ),
          AssistantChoiceCard(
            icon: Icons.auto_awesome_outlined,
            title: l10n.asstPreviousFirstSchool,
            hint: l10n.asstPreviousFirstSchoolHint,
            selected: p.schooling == PreviousSchooling.firstSchool,
            onTap: () =>
                _set(_p.copyWith(schooling: PreviousSchooling.firstSchool)),
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WizardFieldsGrid(
              maxColumns: 2,
              fields: [for (final c in cards) WizardGridField(c)],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (p.schooling == PreviousSchooling.firstSchool)
              Text(
                l10n.asstPreviousFirstSchoolDone,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (p.schooling == PreviousSchooling.elsewhere)
              _fields(l10n, state),
          ],
        );
      },
    );
  }

  Widget _fields(AppLocalizations l10n, AssistantState state) {
    final p = state.form.previousYear;
    final group = state.structure
        .where((g) => g.group.id == p.levelGroupId)
        .firstOrNull;
    final years = AssistantPreviousStep.pastYears(state.academicYearName);
    return WizardFieldsGrid(
      fields: [
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousSchoolName,
            controller: _school,
            onChanged: (v) => _set(_p.copyWith(schoolName: v)),
          ),
          fullWidth: false,
        ),
        WizardGridField(
          EteeloSelectInput<String>(
            label: l10n.asstPreviousAcademicYear,
            value: years.contains(p.academicYear) ? p.academicYear : null,
            items: [
              for (final y in years) EteeloSelectItem(value: y, label: y),
            ],
            onChanged: (v) => _set(_p.copyWith(academicYear: () => v)),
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
              _set(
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
              _set(
                _p.copyWith(levelId: () => id, levelName: () => level?.name),
              );
            },
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousRate,
            controller: _rate,
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            errorText: state.issues.contains(AssistantIssue.rateOutOfRange)
                ? l10n.asstErrorRate
                : null,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (v) => _set(
              _p.copyWith(
                rate: () => double.tryParse(v.replaceAll(',', '.').trim()),
              ),
            ),
          ),
        ),
        WizardGridField(
          EteeloTextInput(
            label: l10n.asstPreviousRank,
            controller: _rank,
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) =>
                _set(_p.copyWith(rank: () => int.tryParse(v.trim()))),
          ),
        ),
        WizardGridField(
          AssistantTwoWayChoice(
            label: l10n.asstPreviousPassed,
            yes: l10n.asstPreviousPassedYes,
            no: l10n.asstPreviousPassedNo,
            value: p.validated,
            onChanged: (v) => _set(_p.copyWith(validated: () => v)),
          ),
        ),
      ],
    );
  }
}
