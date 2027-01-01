import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ne pas traiter cette leçon » : pour quelles classes, et pourquoi. Rend
/// les classes concernées.
class SkipLessonPopin extends StatefulWidget {
  final OpenChapter open;
  final ProgrammeLesson lesson;
  final Future<Failure?> Function(Set<String> classroomIds, String reason) save;

  const SkipLessonPopin({
    super.key,
    required this.open,
    required this.lesson,
    required this.save,
  });

  /// La borne du serveur.
  static const int reasonMax = 200;

  @override
  State<SkipLessonPopin> createState() => _SkipLessonPopinState();
}

class _SkipLessonPopinState extends State<SkipLessonPopin> {
  /// Une classe qui l'a faite n'a rien à laisser de côté.
  late final List<ProgrammeClass> _choices = [
    for (final c in widget.open.classes)
      if (widget.lesson.of(c.id).progress
          case LessonProgress.coming || LessonProgress.ongoing)
        c,
  ];
  late final Set<String> _classes = {
    if (_choices.length == 1) _choices.single.id,
  };
  final _own = TextEditingController();
  String? _reason;
  bool _tried = false;
  bool _busy = false;
  bool _failed = false;
  bool _done = false;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  String get _motive =>
      _own.text.trim().isEmpty ? _reason ?? '' : _own.text.trim();

  List<ProgrammeClass> get _picked => [
    for (final c in _choices)
      if (_classes.contains(c.id)) c,
  ];

  Future<void> _save() async {
    if (_busy || _done) return;
    setState(() {
      _tried = true;
      _failed = false;
    });
    if (_classes.isEmpty || _motive.isEmpty) return;
    setState(() => _busy = true);
    final failure = await widget.save({..._classes}, _motive);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = failure != null;
      _done = failure == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      overtitle: widget.lesson.title,
      title: l10n.crsChSkipTitle,
      locked: _busy || _done,
      onSubmit: () => unawaited(_save()),
      overlay: !_done
          ? null
          : EtConfirmOverlay(
              label: l10n.crsChSkipped(ProgrammeLabels.classes(l10n, _picked)),
              onDone: () => Navigator.of(context).pop(_picked),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failed) EteeloNotice.error(l10n.crsChSaveFailed),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                CreationCardTitle(l10n.crsChSkipClasses),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final c in _choices)
                      _chip(
                        ClassroomIdentity.inText(c.name),
                        selected: _classes.contains(c.id),
                        onTap: () => setState(
                          () => _classes.contains(c.id)
                              ? _classes.remove(c.id)
                              : _classes.add(c.id),
                        ),
                      ),
                  ],
                ),
                if (_tried && _classes.isEmpty)
                  CreationIssue(l10n.crsChSkipNoClass),
              ],
            ),
          ),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                CreationCardTitle(l10n.crsChSkipReason),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final r in [
                      l10n.crsChSkipNoTime,
                      l10n.crsChSkipSeen,
                      l10n.crsChSkipNoMaterial,
                      l10n.crsChSkipNextYear,
                    ])
                      _chip(
                        r,
                        selected: _own.text.trim().isEmpty && _reason == r,
                        onTap: () => setState(() {
                          _reason = r;
                          _own.clear();
                        }),
                      ),
                  ],
                ),
                EteeloTextInput(
                  controller: _own,
                  label: l10n.crsChSkipOwn,
                  placeholder: l10n.crsChSkipOwnHint,
                  enabled: !_busy,
                  capitalization: EteeloTextCapitalization.sentence,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(SkipLessonPopin.reasonMax),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                if (_tried && _motive.isEmpty)
                  CreationIssue(l10n.crsChSkipNoReason),
              ],
            ),
          ),
          Text(
            l10n.crsChSkipNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
        ),
        KubaButton(
          label: l10n.crsChConfirm,
          icon: Icons.check_rounded,
          busy: _busy,
          onPressed: () => unawaited(_save()),
        ),
      ],
    );
  }

  Widget _chip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) => Semantics(
    selected: selected,
    child: EteeloFilterChip(
      label: label,
      selected: selected,
      color: AppColors.bleuArdoise,
      soft: AppColors.bleuArdoiseSoft,
      ink: AppColors.bleuArdoise,
      icon: selected ? Icons.check_rounded : null,
      padTapTarget: true,
      onTap: _busy ? null : onTap,
    ),
  );
}
