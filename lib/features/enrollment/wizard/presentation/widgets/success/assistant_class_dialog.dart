import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_list_item.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// I13 « Voir sa classe » (R16, M13) : l'effectif du niveau, filles et
/// garçons, la recherche ; l'élève qui vient d'être inscrit en tête, sur
/// fond or. Les places libres attendent les capacités par niveau : masquées.
class AssistantClassDialog extends StatefulWidget {
  final String title;
  final String newStudentId;
  final String newStudentName;
  final Future<List<LocalEnrollmentListItem>> Function() load;

  const AssistantClassDialog({
    super.key,
    required this.title,
    required this.newStudentId,
    required this.newStudentName,
    required this.load,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String newStudentId,
    required String newStudentName,
    required Future<List<LocalEnrollmentListItem>> Function() load,
  }) => EteeloCardDialog.show<void>(
    context,
    AssistantClassDialog(
      title: title,
      newStudentId: newStudentId,
      newStudentName: newStudentName,
      load: load,
    ),
  );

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

  static String _name(LocalEnrollmentListItem e) => [
    e.lastName,
    e.surname ?? '',
    e.firstName,
  ].where((p) => p.trim().isNotEmpty).join(' ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final all = _all ?? const <LocalEnrollmentListItem>[];
    // Le nouvel élève en tête (il peut ne pas encore être relu).
    final others = [
      for (final e in all)
        if (e.studentId != widget.newStudentId) e,
    ]..sort((a, b) => FirstEnrollmentText.compare(_name(a), _name(b)));
    final shown = [
      for (final e in others)
        if (FirstEnrollmentText.startsWords(_name(e), _query)) e,
    ];
    final girls = all.where((e) => e.gender == OfflineGender.female).length;
    final boys = all.where((e) => e.gender == OfflineGender.male).length;
    final count = all.any((e) => e.studentId == widget.newStudentId)
        ? all.length
        : all.length + 1;
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return EteeloCardDialog(
      eyebrow: l10n.asstDoneSeeClass,
      uppercaseEyebrow: false,
      title: widget.title,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.asstClassHeadcount(count, girls, boys), style: meta),
          const SizedBox(height: AppSpacing.md),
          EteeloTextInput(
            label: l10n.asstClassSearch,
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
              builder: (_, glow, _) => _Row(
                name: widget.newStudentName,
                tag: l10n.asstClassNew,
                highlighted: true,
                glow: glow,
              ),
            ),
          if (_all != null && shown.isEmpty && _query.trim().isNotEmpty)
            Text(l10n.asstClassNone, style: meta),
          for (final (i, e) in shown.take(60).indexed)
            AssistantRise(
              key: ValueKey(e.enrollmentId),
              delay:
                  AppMotion.rowStagger *
                  (i < AppMotion.rowCascadeCap
                      ? i + 1
                      : AppMotion.rowCascadeCap),
              child: _Row(name: _name(e), tag: e.matriculationNumber),
            ),
        ],
      ),
      actions: [
        EteeloButton.secondary(
          label: l10n.asstClassClose,
          fullWidth: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String name;
  final String? tag;
  final bool highlighted;

  /// 1 = or plein (0,35), 0 = teinte posée.
  final double glow;

  const _Row({
    required this.name,
    this.tag,
    this.highlighted = false,
    this.glow = 0,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: AppSpacing.xs),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: highlighted
          ? AppColors.orDoux.withValues(alpha: 0.12 + 0.23 * glow)
          : AppColors.surfaceRaised,
      borderRadius: AppRadius.brMd,
      border: Border.all(
        color: highlighted ? AppColors.orDoux : AppColors.border,
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (tag != null)
          Text(
            tag!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    ),
  );
}
