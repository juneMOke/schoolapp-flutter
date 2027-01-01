import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/remise_devoir.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_limits.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/eval/eval_chapters_field.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/remise_devoir_fields.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_editor.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_programme_editor.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 2 : les chapitres, ce qu'il faut réviser, les consignes — et la
/// remise d'un devoir.
class ProgrammeStep extends StatelessWidget {
  final EvaluationPlan plan;

  const ProgrammeStep({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sujet = plan.sujet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              CreationCardTitle(
                l10n.crsNwProgrammeAsk,
                hint: l10n.crsNwProgrammeHint,
              ),
              EvalChaptersField(
                options: plan.course.detail.chapitresDisponibles,
                selectedIds: plan.chapters,
                onChanged: plan.setChapters,
              ),
              if (plan.chosen.length > 1 && plan.chapters.isNotEmpty)
                Text(
                  l10n.crsNwChaptersShared,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              SujetProgrammeEditor(
                lines: sujet.programme,
                onChanged: sujet.setProgramme,
                onReprendreChapitres: plan.chapters.isEmpty
                    ? null
                    : () => sujet.setProgramme(plan.chapterTitles),
              ),
              EteeloTextInput(
                controller: sujet.consignes,
                label: l10n.sujetConsignesLabel,
                placeholder: l10n.sujetConsignesHint,
                keyboardType: EteeloTextInputType.multiline,
                minLines: 2,
                maxLines: 4,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    SujetLimits.consignesMaxLength,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (plan.isDevoir)
          KubaPopinCard(
            child: RemiseDevoirFields(
              remise: sujet.remise ?? RemiseDevoir.parDefaut,
              onChanged: sujet.setRemise,
            ),
          ),
      ],
    );
  }
}

/// Étape 3 : les questions, facultatives.
class SubjectStep extends StatelessWidget {
  final EvaluationPlan plan;

  const SubjectStep({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CreationCardTitle(l10n.crsNwSubjectAsk, hint: l10n.crsNwSubjectHint),
          SujetQuestionsEditor(draft: plan.sujet, maxLocked: false),
        ],
      ),
    );
  }
}
