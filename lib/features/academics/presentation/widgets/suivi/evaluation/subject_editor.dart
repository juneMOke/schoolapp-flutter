import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/sujet_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_bareme_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_cadre_fields.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_editor.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La rédaction du sujet : les questions, et le cadre de l'épreuve à côté
/// quand la place le permet.
class SubjectEditor extends StatelessWidget {
  final SujetDraftController draft;

  /// Titres des chapitres de l'épreuve, à reprendre au programme.
  final List<String> chapters;
  final bool maxLocked;

  const SubjectEditor({
    super.key,
    required this.draft,
    required this.chapters,
    required this.maxLocked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final questions = SujetQuestionsEditor(
            draft: draft,
            maxLocked: maxLocked,
            withBareme: false,
          );
          final cadre = ResultsPanel(
            icon: Icons.assignment_outlined,
            tone: AppColors.bleuArdoise,
            toneSoft: AppColors.bleuArdoiseSoft,
            title: l10n.crsEdFrame,
            child: SujetCadreFields(
              dureeMinutes: draft.dureeMinutes,
              onDureeChanged: draft.setDuree,
              programme: draft.programme,
              onProgrammeChanged: draft.setProgramme,
              onReprendreChapitres: chapters.isEmpty
                  ? null
                  : () => draft.setProgramme(chapters),
              consignes: draft.consignes,
              remise: draft.remise,
              onRemiseChanged: draft.setRemise,
            ),
          );
          if (box.maxWidth < AppDimensions.crsEditorSideMin) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [cadre, questions],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              Expanded(child: questions),
              SizedBox(width: AppDimensions.crsEditorSide, child: cadre),
            ],
          );
        },
      ),
    );
  }
}

/// Le barème en cours, « Fermer » et « Enregistrer le sujet ».
class SubjectEditorBar extends StatelessWidget {
  final SujetDraftController draft;
  final bool maxLocked;
  final bool saving;
  final VoidCallback onClose;
  final VoidCallback? onSave;

  const SubjectEditorBar({
    super.key,
    required this.draft,
    required this.maxLocked,
    required this.saving,
    required this.onClose,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final dirty = draft.isDirty;
        return EvaluationBar(
          lead: SujetBaremeBar(
            bareme: draft.bareme,
            incompleteCount: draft.incompleteCount,
            maxLocked: maxLocked,
            onAdjustMax: draft.adjustMaxToTotal,
          ),
          actions: [
            KubaButton(
              label: dirty ? l10n.sujetCancel : l10n.sujetClose,
              tone: KubaButtonTone.outline,
              onPressed: saving ? null : onClose,
            ),
            KubaButton(
              label: l10n.sujetSave,
              icon: Icons.check_rounded,
              busy: saving,
              onPressed: dirty && !saving ? onSave : null,
            ),
          ],
        );
      },
    );
  }
}

/// La barre posée au bas de l'écran : où l'on en est, puis les gestes.
class EvaluationBar extends StatelessWidget {
  final Widget lead;
  final List<Widget> actions;

  const EvaluationBar({super.key, required this.lead, required this.actions});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final gestures = Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: actions,
        );
        return box.maxWidth < AppDimensions.crsCopySideMin
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [lead, gestures],
              )
            : Row(
                spacing: AppSpacing.lg,
                children: [
                  Expanded(child: lead),
                  gestures,
                ],
              );
      },
    ),
  );
}
