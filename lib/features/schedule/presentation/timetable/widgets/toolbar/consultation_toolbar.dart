import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_card.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/bar_button.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_segmented.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre d'outils de la consultation : Semaine | Jour, la semaine datée
/// ([week]), puis Imprimer, Copier… et Modifier. Au téléphone, une ligne
/// chacun, Imprimer en bouton rond. Sans le droit de construire : ni Copier ni
/// Modifier.
class ConsultationToolbar extends StatelessWidget {
  final ClassTimetableMode mode;
  final ValueChanged<ClassTimetableMode> onMode;
  final Widget week;
  final bool narrow;
  final bool online;

  /// Seule une classe publiée s'imprime.
  final bool published;
  final VoidCallback? onPrint;

  /// `null` : le bouton n'est pas montré.
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;

  const ConsultationToolbar({
    super.key,
    required this.mode,
    required this.onMode,
    required this.week,
    required this.narrow,
    required this.online,
    required this.published,
    required this.onPrint,
    this.onCopy,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final printTip = online
        ? l10n.classTimetablePrintIcon
        : l10n.classTimetablePrintOffline;
    final switcher = AgendaSegmented<ClassTimetableMode>(
      value: mode,
      onChanged: onMode,
      accent: AppColors.terreCuite,
      semanticLabel: l10n.agdTtViewLabel,
      segments: [
        AgendaSegment(
          ClassTimetableMode.week,
          l10n.classTimetableWeek,
          icon: Icons.grid_view_outlined,
        ),
        AgendaSegment(
          ClassTimetableMode.day,
          l10n.classTimetableDay,
          icon: Icons.format_list_bulleted_rounded,
        ),
      ],
    );
    final copy = onCopy;
    final edit = onEdit;
    final copyButton = copy == null
        ? null
        : BarButton(
            label: l10n.classTimetableCopy,
            icon: Icons.copy_outlined,
            tone: BarButtonTone.outlined,
            onPressed: copy,
          );
    final editButton = edit == null
        ? null
        : BarButton(
            label: l10n.classTimetableEdit,
            icon: Icons.edit_outlined,
            tone: BarButtonTone.filled,
            onPressed: edit,
          );
    // En grand texte, « Modifier » prend sa propre ligne : aucun libellé ne se
    // coupe.
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        AppDimensions.agdTtTextScaleStacked;
    if (narrow) {
      return TimetableCard(
        padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Align(alignment: Alignment.centerLeft, child: switcher),
            week,
            if (published || copyButton != null || editButton != null)
              Row(
                spacing: AppSpacing.sm,
                children: [
                  if (published)
                    BarButton(
                      label: l10n.classTimetablePrint,
                      icon: Icons.print_outlined,
                      iconOnly: true,
                      tooltip: printTip,
                      onPressed: onPrint,
                    ),
                  if (copyButton != null) Expanded(child: copyButton),
                  if (editButton != null && !stacked)
                    Expanded(child: editButton),
                ],
              ),
            if (stacked) ?editButton,
          ],
        ),
      );
    }
    return TimetableCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gridGap,
        vertical: AppSpacing.sm,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [switcher, week],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (published)
                BarButton(
                  label: l10n.classTimetablePrint,
                  icon: Icons.print_outlined,
                  tooltip: printTip,
                  onPressed: onPrint,
                ),
              ?copyButton,
              ?editButton,
            ],
          ),
        ],
      ),
    );
  }
}
