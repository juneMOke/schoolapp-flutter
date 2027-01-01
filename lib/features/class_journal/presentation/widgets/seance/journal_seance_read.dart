import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';

/// Une séance à lire : son objectif, son chapitre, puis ses rubriques.
class JournalSeanceRead extends StatelessWidget {
  final JournalLine line;

  /// Ouvre la saisie ; `null` : le journal se lit seulement.
  final VoidCallback? onWrite;

  const JournalSeanceRead({super.key, required this.line, this.onWrite});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = line.entry?.fields ?? JournalFields.empty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (fields.objectif.trim().isNotEmpty)
          PopinNotice(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                const _Dot(
                  Icons.flag_outlined,
                  AppColors.orDoux,
                  square: true,
                  ink: AppColors.bleuProfond,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.crsJnGoal,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.warningInk,
                        ),
                      ),
                      Text(
                        _decapitalized(fields.objectif.trim()),
                        style: AppTypography.serifTitle.copyWith(
                          fontSize: AppDimensions.crsJnGoalText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (line.chapter case final tag?)
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                PopinCardTitle(
                  icon: Icons.book_outlined,
                  title: JournalTexts.chapter(l10n, tag),
                  detail: tag.title,
                ),
                if (tag.lesson case final lesson?)
                  ResultsGauge(
                    percent: 100 * lesson.rank / lesson.count,
                    color: AppColors.terreCuite,
                    height: AppDimensions.crsGauge,
                    roundEnd: true,
                  ),
                if (tag.lesson?.done ?? false) const JournalLessonDonePill(),
              ],
            ),
          )
        else if (line.isBlank)
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(l10n.crsJnNothing, style: AppTypography.titleSmall),
                Text(
                  switch (line.planned) {
                    final c? =>
                      '${l10n.crsJnPlanned} · '
                          '${l10n.crsJnChapterTitle(c.number, c.title)}',
                    null => l10n.crsJnNoPlanned,
                  },
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        if (!line.isBlank) KubaPopinCard(child: _fields(l10n, fields)),
      ],
    );
  }

  /// La phrase commence au-dessus : « l'élève doit » … « être capable de ».
  static String _decapitalized(String text) =>
      text.startsWith('Être') ? 'ê${text.substring(1)}' : text;

  Widget _fields(AppLocalizations l10n, JournalFields f) {
    // La première ligne du contenu est déjà le titre de la fenêtre.
    final contenu = f.contenu.trim();
    final rows = [
      if (contenu.contains('\n'))
        (
          Icons.subject_rounded,
          AppColors.bleuProfond,
          l10n.crsJnContent,
          _text(contenu),
        ),
      (
        Icons.workspace_premium_outlined,
        AppColors.bleuProfond,
        l10n.crsJnCb,
        _text(f.cb),
      ),
      (
        Icons.groups_outlined,
        AppColors.terreCuite,
        l10n.crsJnStrategy,
        _pills(
          f.strategie.split(RegExp('[,;]')),
          Icons.done_rounded,
          AppColors.terreCuiteDark,
          AppColors.terreCuiteSoft,
        ),
      ),
      (
        Icons.attach_file_rounded,
        AppColors.info,
        l10n.crsJnResources,
        _pills(
          f.ressources.split(';'),
          Icons.description_outlined,
          AppColors.bleuArdoise,
          AppColors.crsJnSoft,
        ),
      ),
      (
        Icons.assignment_outlined,
        AppColors.warningInk,
        l10n.crsJnEvaluation,
        _text(f.evaluation),
      ),
      (
        Icons.chat_bubble_outline_rounded,
        AppColors.bleuArdoise,
        l10n.crsJnObservation,
        f.observation.trim().isEmpty && onWrite != null
            ? KubaButton(
                label: l10n.crsJnNote,
                icon: Icons.add_rounded,
                tone: KubaButtonTone.outline,
                squared: true,
                dense: true,
                onPressed: onWrite,
              )
            : _text(f.observation),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (icon, color, label, child)) in rows.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Column(
                  children: [
                    _Dot(icon, color),
                    if (i < rows.length - 1)
                      const Expanded(
                        child: VerticalDivider(
                          width: AppSpacing.sm,
                          color: AppColors.border,
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < rows.length - 1 ? AppSpacing.lg : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          label,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        child,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static Widget _text(String value) => Builder(
    builder: (context) => Text(
      value.trim().isEmpty
          ? AppLocalizations.of(context)!.journalEmptyCell
          : value.trim(),
      style: AppTypography.bodyMedium,
    ),
  );

  static Widget _pills(
    List<String> values,
    IconData icon,
    Color ink,
    Color soft,
  ) {
    final named = [
      for (final v in values)
        if (v.trim().isNotEmpty) v.trim(),
    ];
    // Une phrase se lit mieux entière que coupée en pastilles.
    if (named.isEmpty || named.any((v) => v.length > _pillMax)) {
      return _text(values.join(', '));
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final v in named)
          EteeloTonePill(icon: icon, label: v, ink: ink, soft: soft),
      ],
    );
  }

  static const _pillMax = 40;
}

class _Dot extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color ink;
  final bool square;

  const _Dot(
    this.icon,
    this.color, {
    this.ink = AppColors.surfaceRaised,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.crsStepDot,
    height: AppDimensions.crsStepDot,
    decoration: BoxDecoration(
      color: color,
      borderRadius: square ? AppRadius.brMd : null,
      shape: square ? BoxShape.rectangle : BoxShape.circle,
    ),
    child: Icon(icon, size: AppDimensions.agendaActionIcon, color: ink),
  );
}
