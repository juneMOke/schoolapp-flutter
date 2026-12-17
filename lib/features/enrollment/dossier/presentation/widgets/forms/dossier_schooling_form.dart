import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_previous_fields.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_schooling_boxes.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_choice_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 3 en modification : l'an dernier, comme à l'étape de
/// l'assistant (« Il était dans une autre école » / « C'est sa première
/// école », puis ses champs). La classe demandée reste en lecture : elle se
/// change par « Changer de classe » (Q7), qui recalcule le barème.
class DossierSchoolingForm extends StatefulWidget {
  final DossierFacts facts;

  const DossierSchoolingForm({super.key, required this.facts});

  @override
  State<DossierSchoolingForm> createState() => _DossierSchoolingFormState();
}

class _DossierSchoolingFormState extends State<DossierSchoolingForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final AssistantPreviousYear _initial = _cubit.state.previousYear;
  late final _school = TextEditingController(text: _initial.schoolName);
  late final _rate = TextEditingController(text: _fmtRate(_initial.rate));
  late final _rank = TextEditingController(
    text: _initial.rank?.toString() ?? '',
  );

  static String _fmtRate(double? r) => r == null
      ? ''
      : (r == r.roundToDouble() ? r.toInt().toString() : r.toString());

  @override
  void initState() {
    super.initState();
    // Les champs naissent avec la section : la fermer ne relit plus rien.
    for (final c in [_school, _rate, _rank]) {
      c.text;
    }
  }

  @override
  void dispose() {
    for (final c in [_school, _rate, _rank]) {
      c.dispose();
    }
    super.dispose();
  }

  AssistantPreviousYear get _p => _cubit.state.previousYear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final year = context.watch<AcademicYearContextBloc>().state.context;
    return BlocBuilder<DossierEditCubit, DossierEditState>(
      buildWhen: (a, b) =>
          a.previousYear != b.previousYear || a.error != b.error,
      builder: (context, state) {
        final p = state.previousYear;
        final rateError = state.error?.kind == DossierEditErrorKind.rate
            ? l10n.asstErrorRate
            : null;
        final previous = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WizardFieldsGridScope(
              threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
              child: WizardFieldsGrid(
                maxColumns: 2,
                fields: [
                  WizardGridField(
                    AssistantChoiceCard(
                      icon: Icons.menu_book_outlined,
                      title: l10n.asstPreviousSchoolElsewhere,
                      hint: l10n.asstPreviousSchoolElsewhereHint,
                      selected: p.schooling == PreviousSchooling.elsewhere,
                      onTap: () => _cubit.updatePreviousYear(
                        _p.copyWith(schooling: PreviousSchooling.elsewhere),
                      ),
                    ),
                  ),
                  WizardGridField(
                    AssistantChoiceCard(
                      icon: Icons.auto_awesome_outlined,
                      title: l10n.asstPreviousFirstSchool,
                      hint: l10n.asstPreviousFirstSchoolHint,
                      selected: p.schooling == PreviousSchooling.firstSchool,
                      onTap: () => _cubit.updatePreviousYear(
                        _p.copyWith(schooling: PreviousSchooling.firstSchool),
                      ),
                    ),
                  ),
                ],
              ),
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
              DossierPreviousFields(
                value: p,
                structure: year?.schoolLevelGroups ?? const [],
                yearName: year?.academicYear.name,
                school: _school,
                rate: _rate,
                rank: _rank,
                rateError: rateError,
                onChanged: _cubit.updatePreviousYear,
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            previous,
            const SizedBox(height: AppSpacing.lg),
            DossierTargetBox(facts: widget.facts),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.pdTargetLocked,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      },
    );
  }
}
