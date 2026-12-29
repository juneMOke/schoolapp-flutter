import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/components/buttons/secondary_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Aucune classe ouverte pour l'année.
class NoClassState extends StatelessWidget {
  const NoClassState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.classTimetableNoClassTitle,
      description: l10n.classTimetableNoClassBody,
      medallionIcon: Icons.school_outlined,
      fullWidthCard: true,
    );
  }
}

/// La classe n'a pas d'heures de cours : c'est l'équipe ETEELO qui les règle,
/// il n'y a donc rien à toucher ici.
class NoSlotState extends StatelessWidget {
  final String name;

  const NoSlotState({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.agdTtNoSlotTitle,
      description: l10n.agdTtNoSlotBody(name),
      medallionIcon: Icons.schedule_outlined,
      fullWidthCard: true,
    );
  }
}

/// Aucun cours au programme de la classe.
class NoProgrammeState extends StatelessWidget {
  final String name;

  /// « Ouvrir le programme », si l'utilisateur y a accès.
  final VoidCallback? onOpenProgramme;

  const NoProgrammeState({super.key, required this.name, this.onOpenProgramme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = onOpenProgramme;
    return EteeloEmptyResult(
      label: l10n.classTimetableNoProgrammeTitle,
      description: l10n.classTimetableNoProgrammeBody(name),
      medallionIcon: Icons.import_contacts_rounded,
      fullWidthCard: true,
      primaryAction: open == null
          ? null
          : PrimaryButton(
              label: l10n.agdTtOpenProgramme,
              icon: Icons.import_contacts_rounded,
              fullWidth: false,
              onPressed: open,
            ),
    );
  }
}

/// Pas encore d'emploi du temps : ce qu'il y a à placer, et par où commencer.
class NoTimetableState extends StatelessWidget {
  final ClassTimetableView view;

  /// `null` : l'utilisateur ne fait que consulter.
  final VoidCallback? onCreate;
  final VoidCallback? onCopy;

  const NoTimetableState({
    super.key,
    required this.view,
    this.onCreate,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final create = onCreate;
    final copy = onCopy;
    final volumes = PlacedHours.volumes(
      plannedByCours: {
        for (final c in view.programme) c.coursId: c.weeklyHours,
      },
      placedCoursIds: const [],
    );
    final planned = PlacedHours.totals(volumes).$2;
    return EteeloEmptyResult(
      label: l10n.classTimetableEmptyTitle(view.classroom.name),
      description: create == null
          ? l10n.classTimetableEmptyBody
          : planned == null || planned == 0
          ? l10n.agdTtProgrammeCount(volumes.length)
          : l10n.agdTtProgrammeCounts(volumes.length, planned),
      medallionIcon: Icons.calendar_view_week_outlined,
      fullWidthCard: true,
      primaryAction: create == null
          ? null
          : PrimaryButton(
              label: l10n.classTimetableCreate,
              icon: Icons.add_rounded,
              fullWidth: false,
              onPressed: create,
            ),
      secondaryAction: copy == null
          ? null
          : SecondaryButton(
              label: l10n.classTimetableCopyFrom,
              icon: Icons.copy_outlined,
              fullWidth: false,
              onPressed: copy,
            ),
    );
  }
}
