import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_class_row.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_list_item.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// I13 « Voir sa classe » (R16, M13) : l'effectif du niveau, filles et
/// garçons, la recherche ; l'élève qui vient d'être inscrit en tête, sur
/// fond or. Les places libres attendent les capacités par niveau : masquées.
class AssistantClassDialog extends StatefulWidget {
  final String eyebrow;
  final String title;
  final String newStudentId;
  final String newStudentFamily;
  final String newStudentFirst;
  final String? newStudentMatricule;
  final String? newStudentGender;
  final Future<List<LocalEnrollmentListItem>> Function() load;

  /// « Ouvrir la liste de la classe » : la liste, filtrée sur ce niveau.
  final VoidCallback onOpenList;

  const AssistantClassDialog({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.newStudentId,
    required this.newStudentFamily,
    required this.newStudentFirst,
    required this.load,
    required this.onOpenList,
    this.newStudentMatricule,
    this.newStudentGender,
  });

  static Future<void> show(BuildContext context, AssistantClassDialog dialog) =>
      EteeloCardDialog.show<void>(context, dialog);

  /// Depuis l'écran de fin : la classe choisie et l'élève qui vient d'y
  /// entrer.
  static Future<void> showFor(
    BuildContext context, {
    required AssistantState state,
    required String? levelName,
    required Future<List<LocalEnrollmentListItem>> Function() load,
    required VoidCallback onOpenList,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final id = state.form.identity;
    final groupId = state.form.target.levelGroupId;
    final group = [
      for (final g in state.structure)
        if (g.group.id == groupId) g.group.name,
    ].firstOrNull;
    return show(
      context,
      AssistantClassDialog(
        eyebrow: l10n.asstClassEyebrow(
          [group, state.academicYearName].whereType<String>().join(' · '),
        ),
        title: levelName ?? '',
        newStudentId: state.studentId,
        newStudentFamily: [
          id.lastName,
          id.surname,
        ].where((p) => p.trim().isNotEmpty).join(' '),
        newStudentFirst: id.firstName.trim(),
        newStudentMatricule: state.matricule,
        newStudentGender: id.gender,
        load: load,
        onOpenList: onOpenList,
      ),
    );
  }

  @override
  State<AssistantClassDialog> createState() => _AssistantClassDialogState();
}

class _AssistantClassDialogState extends State<AssistantClassDialog> {
  List<LocalEnrollmentListItem>? _all;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    widget.load().then((list) {
      if (mounted) setState(() => _all = list);
    });
  }

  static String _family(LocalEnrollmentListItem e) =>
      [e.lastName, e.surname ?? ''].where((p) => p.trim().isNotEmpty).join(' ');

  static String _name(LocalEnrollmentListItem e) =>
      '${_family(e)} ${e.firstName}'.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final all = _all ?? const <LocalEnrollmentListItem>[];
    String sex(String? g) => switch (g) {
      'MALE' => l10n.asstDupBoy,
      'FEMALE' => l10n.asstDupGirl,
      _ => '',
    };
    String sub(String? matricule, String? gender) =>
        [?matricule, sex(gender)].where((p) => p.isNotEmpty).join(' · ');
    // Le nouvel élève en tête (il peut ne pas encore être relu).
    final others = [
      for (final e in all)
        if (e.studentId != widget.newStudentId) e,
    ]..sort((a, b) => FirstEnrollmentText.compare(_name(a), _name(b)));
    final shown = [
      for (final e in others)
        if (FirstEnrollmentText.startsWords(_name(e), _query)) e,
    ];
    final newIn = !all.any((e) => e.studentId == widget.newStudentId);
    int countOf(OfflineGender g, String api) =>
        all.where((e) => e.gender == g).length +
        (newIn && widget.newStudentGender == api ? 1 : 0);
    final girls = countOf(OfflineGender.female, 'FEMALE');
    final boys = countOf(OfflineGender.male, 'MALE');
    final count = newIn ? all.length + 1 : all.length;
    return EteeloCardDialog(
      titleStyle: AppTypography.serifDialogTitle,
      eyebrow: widget.eyebrow,
      uppercaseEyebrow: false,
      title: widget.title,
      maxWidth: AppDimensions.asstWideDialogMaxWidth,
      spreadActions: true,
      leading: const AssistantClassBadge(),
      // Les places libres attendent les capacités par niveau : masquées.
      headerBottom: Row(
        children: [
          Expanded(
            child: AssistantClassStat(
              label: l10n.asstClassEnrolled,
              value: '$count',
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AssistantClassStat(
              label: l10n.asstClassGirlsBoys,
              value: '$girls · $boys',
            ),
          ),
        ],
      ),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          EteeloTextInput(
            label: l10n.asstClassSearch,
            hideLabel: true,
            placeholder: l10n.asstClassSearch,
            prefix: const Icon(Icons.search_rounded),
            controller: _search,
            capitalization: EteeloTextCapitalization.none,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_query.trim().isEmpty)
            // M12 : le nouvel élève, sur un or qui s'estompe.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduce ? 0 : 1, end: 0),
              duration: AppMotion.valueFlash,
              curve: AppMotion.gentleOut,
              builder: (_, glow, _) => AssistantClassRow(
                personId: widget.newStudentId,
                family: widget.newStudentFamily,
                first: widget.newStudentFirst,
                subtitle: sub(
                  widget.newStudentMatricule,
                  widget.newStudentGender,
                ),
                newTag: l10n.asstClassNew,
                glow: glow,
              ),
            ),
          if (_all != null && shown.isEmpty && _query.trim().isNotEmpty)
            Text(
              l10n.asstClassNone,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          for (final (i, e) in shown.take(60).indexed)
            AssistantRise(
              key: ValueKey(e.enrollmentId),
              delay:
                  AppMotion.rowStagger *
                  (i < AppMotion.rowCascadeCap
                      ? i + 1
                      : AppMotion.rowCascadeCap),
              child: AssistantClassRow(
                personId: e.studentId,
                family: _family(e),
                first: e.firstName,
                subtitle: sub(e.matriculationNumber, e.gender.apiValue),
                note: e.dossierGaps.isEmpty ? null : l10n.asstClassToComplete,
              ),
            ),
        ],
      ),
      actions: [
        EteeloButton.secondary(
          label: l10n.asstClassClose,
          fullWidth: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
        EteeloButton.navy(
          label: l10n.asstClassOpenList,
          icon: Icons.arrow_forward_rounded,
          iconTrailing: true,
          fullWidth: false,
          onPressed: () {
            Navigator.of(context).pop();
            widget.onOpenList();
          },
        ),
      ],
    );
  }
}
