import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_status_picker.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les listes du bandeau : Cycle › Niveau › Classe, puis Trimestre › Étape
/// (spec §4.8, listes à statut du tableau de bord). Choisir une classe la
/// charge (I1) : plus de bouton « Ouvrir la saisie ». Une ligne sur grand
/// écran, deux sur tablette, une colonne au téléphone.
class CoteBandPickers extends StatefulWidget {
  final List<ClassesListCycleOption> cycleOptions;
  final String? classroomId;
  final ValueChanged<OfflineClassroom> onClassroom;

  /// La classe chargée et son tableau des étapes ; `null` avant.
  final CoteClasse? classe;
  final CoteStepBoard? board;
  final String? stepId;
  final ValueChanged<String>? onStep;

  const CoteBandPickers({
    super.key,
    required this.cycleOptions,
    required this.classroomId,
    required this.onClassroom,
    this.classe,
    this.board,
    this.stepId,
    this.onStep,
  });

  @override
  State<CoteBandPickers> createState() => _CoteBandPickersState();
}

class _CoteBandPickersState extends State<CoteBandPickers> {
  String? _cycleId;
  String? _levelKey;

  @override
  void initState() {
    super.initState();
    _place();
  }

  @override
  void didUpdateWidget(covariant CoteBandPickers oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classroomId != widget.classroomId ||
        oldWidget.cycleOptions != widget.cycleOptions) {
      _place();
    }
  }

  /// Le cycle et le niveau suivent la classe ouverte (adresse, F5).
  void _place() {
    final target = widget.classroomId;
    if (target == null) return;
    for (final cycle in widget.cycleOptions) {
      for (final level in cycle.levels) {
        if (level.classrooms.any((c) => c.id == target)) {
          _cycleId = cycle.id;
          _levelKey = level.key;
          return;
        }
      }
    }
  }

  ClassesListCycleOption? get _cycle =>
      widget.cycleOptions.where((c) => c.id == _cycleId).firstOrNull;

  ClassesListLevelOption? get _level =>
      _cycle?.levels.where((l) => l.key == _levelKey).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = _cycle?.levels ?? const <ClassesListLevelOption>[];
    final classrooms = _level?.classrooms ?? const <OfflineClassroom>[];
    final scope = <Widget>[
      ResultsStatusPicker<String>(
        label: l10n.schoolCycle,
        options: [
          for (final c in widget.cycleOptions)
            ResultsPickerOption(value: c.id, label: c.label),
        ],
        value: _cycleId,
        onChanged: (id) => setState(() {
          if (id == _cycleId) return;
          _cycleId = id;
          _levelKey = null;
        }),
      ),
      ResultsStatusPicker<String>(
        label: l10n.schoolLevelLabel,
        enabled: levels.isNotEmpty,
        options: [
          for (final level in levels)
            ResultsPickerOption(value: level.key, label: level.label),
        ],
        value: _levelKey,
        onChanged: (key) {
          setState(() => _levelKey = key);
          final only = levels.where((l) => l.key == key).firstOrNull;
          // Un niveau d'une seule classe l'ouvre aussitôt.
          if (only != null && only.classrooms.length == 1) {
            widget.onClassroom(only.classrooms.single);
          }
        },
      ),
      ResultsStatusPicker<String>(
        label: l10n.resultatsFieldClassroom,
        enabled: classrooms.isNotEmpty,
        options: [
          for (final room in classrooms)
            ResultsPickerOption(value: room.id, label: room.name),
        ],
        value: classrooms.any((c) => c.id == widget.classroomId)
            ? widget.classroomId
            : null,
        onChanged: (id) {
          final room = classrooms.where((c) => c.id == id).firstOrNull;
          if (room != null && id != widget.classroomId) {
            widget.onClassroom(room);
          }
        },
      ),
    ];
    final time = _timePickers(l10n);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < AppBreakpoints.detailCompactMax) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _row(scope.take(2).toList()),
              const SizedBox(height: AppDimensions.spacingS),
              scope.last,
              for (final p in time) ...[
                const SizedBox(height: AppDimensions.spacingS),
                p,
              ],
            ],
          );
        }
        if (time.isEmpty) return _row(scope);
        if (width >= AppBreakpoints.coteBandPickersOneLineMin) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 9, child: _row(scope)),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        AppDimensions.spacingM - AppDimensions.spacingXS,
                  ),
                  child: VerticalDivider(
                    width: AppDimensions.rtbDivider,
                    color: AppColors.rtbPicker,
                  ),
                ),
                Expanded(flex: time.length * 4, child: _row(time)),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row(scope),
            const SizedBox(
              height: AppDimensions.spacingM - AppDimensions.spacingXS,
            ),
            _row(time),
          ],
        );
      },
    );
  }

  /// Trimestre › Étape ; une classe par étape n'a que la liste des étapes.
  List<Widget> _timePickers(AppLocalizations l10n) {
    final classe = widget.classe;
    final board = widget.board;
    final onStep = widget.onStep;
    if (classe == null || board == null || onStep == null) return const [];
    final step = board.stepOf(widget.stepId);
    ResultsPickerOption<String> stepOption(CoteStep s) => ResultsPickerOption(
      value: s.id,
      label: CoteStepLabels.option(l10n, classe, s),
      detail: CoteStepLabels.saisi(l10n, s),
      status: CoteStepLabels.stepLook(l10n, s.status),
      enabled: s.selectable,
    );
    Widget stepPicker(List<CoteStep> steps) => ResultsStatusPicker<String>(
      label: l10n.cotePickerStep,
      detailInMenu: true,
      checkColor: AppColors.terreCuite,
      options: [for (final s in steps) stepOption(s)],
      value: step?.id,
      onChanged: onStep,
    );
    if (classe.unite.parEtape) return [stepPicker(board.steps)];
    final group = step == null ? null : board.groupOf(step);
    return [
      ResultsStatusPicker<String>(
        label: CoteStepLabels.groupPicker(l10n, classe),
        detailInMenu: true,
        checkColor: AppColors.terreCuite,
        options: [
          for (final g in board.groups)
            ResultsPickerOption(
              value: g.periode.id,
              label: CoteLabels.groupLibelle(l10n, g.periode),
              detail: CoteStepLabels.covers(l10n, classe, g),
              status: CoteStepLabels.groupLook(l10n, g.status),
              enabled: g.defaultStep != null,
            ),
        ],
        value: group?.periode.id,
        onChanged: (id) {
          final target = board.groups
              .where((g) => g.periode.id == id)
              .firstOrNull
              ?.defaultStep;
          if (target != null) onStep(target.id);
        },
      ),
      stepPicker(group?.steps ?? const []),
    ];
  }

  Widget _row(List<Widget> items) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, p) in items.indexed) ...[
        if (i > 0)
          const SizedBox(
            width: AppDimensions.spacingM - AppDimensions.spacingXS,
          ),
        Expanded(child: p),
      ],
    ],
  );
}
