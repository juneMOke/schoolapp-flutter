import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_picker_layout.dart';
import 'package:school_app_flutter/core/components/results/results_status_picker.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_choices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les listes Trimestre / Période d'une classe — les mêmes sur la page et
/// sur la fiche (C19). Choisir un trimestre montre le trimestre entier.
class ClassResultsTimePickers extends StatelessWidget {
  final ClassResultsHeader header;
  final ResultsFrise frise;
  final ValueChanged<String> onCible;

  const ClassResultsTimePickers({
    super.key,
    required this.header,
    required this.frise,
    required this.onCible,
  });

  static List<Widget> of(
    BuildContext context, {
    required ClassResultsHeader header,
    required ResultsFrise frise,
    required ValueChanged<String> onCible,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final time = ResultsTimeChoices.from(
      current: header.cibleKey,
      offered: header.ciblesOffertes,
      frises: [frise],
    );
    ResultsFriseGroup? wholeGroup(String key) {
      for (final g in frise.groupes) {
        if (g.cibleKey == key) return g;
      }
      return null;
    }

    ResultsPickerOption<String> opt(
      ResultsTimeOption o, {
      bool group = false,
    }) => ResultsPickerOption(
      value: o.cibleKey,
      // En tête de la seconde liste : « Tout le 2ème trimestre », avec ses
      // périodes dessous (spec §4.2).
      label: o.whole && !group && wholeGroup(o.cibleKey) != null
          ? l10n.rclWholeOf(o.libelle)
          : o.libelle,
      detail:
          o.covers ??
          (o.whole && !group
              ? wholeGroup(o.cibleKey)?.cases.map((c) => c.code).join(' + ')
              : null),
      status: ResultsFormat.look(l10n, o.statut, group: group || o.whole),
      enabled: o.selectable,
    );
    final firstLabel = switch (time.kind) {
      ResultsTimeKind.trimester => l10n.rtbPickerTrimester,
      ResultsTimeKind.semester => l10n.rtbPickerSemester,
      ResultsTimeKind.etape => l10n.rtbPickerStep,
      ResultsTimeKind.year => l10n.rtbPickerPeriod,
    };
    return [
      ResultsStatusPicker<String>(
        label: firstLabel,
        options: [
          for (final o in time.first)
            opt(o, group: time.kind != ResultsTimeKind.etape),
        ],
        value: time.firstSelected?.cibleKey,
        onChanged: onCible,
      ),
      if (!time.single)
        ResultsStatusPicker<String>(
          label: l10n.rtbPickerPeriod,
          options: [for (final o in time.second) opt(o)],
          value: time.secondSelected?.cibleKey,
          onChanged: onCible,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => ClassResultsPickerRow(
    pickers: of(context, header: header, frise: frise, onCible: onCible),
    compactPerRow: 1,
  );
}

/// Cycle › Niveau › Classe, lus sur l'appareil. Changer de cycle ou de
/// niveau ouvre sa première classe : la page montre toujours une classe.
/// La liste Classe se tait quand le niveau n'en a qu'une.
abstract final class ClassResultsScopePickers {
  static List<Widget> of(
    BuildContext context, {
    required ResultsScopeCatalog catalog,
    required String? classroomId,
    required ValueChanged<String> onClassroom,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final path = catalog.pathOfClassroom(classroomId);
    String? firstRoomOfLevel(String? levelId) {
      final rooms = catalog.classroomsOf(levelId);
      return rooms.isEmpty ? null : rooms.first.id;
    }

    String? firstRoomOfCycle(String cycleId) {
      for (final level in catalog.levelsOf(cycleId)) {
        final room = firstRoomOfLevel(level.id);
        if (room != null) return room;
      }
      return null;
    }

    final rooms = catalog.classroomsOf(path.levelId);
    return [
      ResultsStatusPicker<String>(
        label: l10n.rtbPickerCycle,
        options: [
          for (final c in catalog.cycles)
            ResultsPickerOption(value: c.id, label: c.label),
        ],
        value: path.cycleId,
        placeholder: l10n.rclPickCycle,
        onChanged: (id) {
          final room = firstRoomOfCycle(id);
          if (room != null) onClassroom(room);
        },
      ),
      ResultsStatusPicker<String>(
        label: l10n.rtbPickerLevel,
        enabled: path.cycleId != null,
        options: [
          for (final level in catalog.levelsOf(path.cycleId))
            ResultsPickerOption(
              value: level.id,
              label: level.label,
              enabled: catalog.classroomsOf(level.id).isNotEmpty,
            ),
        ],
        value: path.levelId,
        placeholder: l10n.rclPickLevel,
        onChanged: (id) {
          final room = firstRoomOfLevel(id);
          if (room != null) onClassroom(room);
        },
      ),
      if (rooms.length != 1)
        ResultsStatusPicker<String>(
          label: l10n.rtbPickerClassroom,
          enabled: path.levelId != null,
          options: [
            for (final room in rooms)
              ResultsPickerOption(value: room.id, label: room.label),
          ],
          value: path.classroomId,
          placeholder: l10n.rclPickClass,
          onChanged: onClassroom,
        ),
    ];
  }
}
