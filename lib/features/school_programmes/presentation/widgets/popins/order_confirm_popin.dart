import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/services/chapter_order.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Relire les changements d'ordre, et dire un mot aux enseignants.
class OrderConfirmPopin extends StatefulWidget {
  final ChapterOrder order;
  final Future<GestureResult> Function(String? message) save;

  const OrderConfirmPopin({super.key, required this.order, required this.save});

  @override
  State<OrderConfirmPopin> createState() => _OrderConfirmPopinState();
}

class _OrderConfirmPopinState extends State<OrderConfirmPopin> {
  final _message = TextEditingController();
  bool _saving = false;
  GestureResult? _result;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _result is GestureDone) return;
    setState(() => _saving = true);
    final text = _message.text.trim();
    final result = await widget.save(text.isEmpty ? null : text);
    if (!mounted) return;
    if (result is GestureOutdated) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _saving = false;
      _result = result;
    });
  }

  /// Chaque enseignant du niveau, et ses classes.
  List<(ProgrammeTeacher, List<ProgrammeClass>)> get _teachers {
    final programme = widget.order.programme;
    final byId = <String, (ProgrammeTeacher, List<ProgrammeClass>)>{};
    for (final c in programme.classes) {
      for (final t
          in programme.summary.of(c.id)?.teachers ??
              const <ProgrammeTeacher>[]) {
        byId.putIfAbsent(t.id, () => (t, [])).$2.add(c);
      }
    }
    return [...byId.values];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programme = widget.order.programme;
    final teachers = _teachers;
    final result = _result;
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      overtitle: '${programme.summary.subject}, ${programme.levelName}',
      title: l10n.opgOrderAsk,
      locked: _saving || result is GestureDone,
      onSubmit: _save,
      overlay: result is GestureDone
          ? EtConfirmOverlay(
              label: l10n.opgOrderSaved,
              onDone: () => Navigator.of(context).pop(result),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (result is GestureFailed)
            EteeloNotice.error(ProgrammeLabels.failure(l10n, result.failure)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, move) in widget.order.moves.indexed) ...[
                  if (i > 0) const Divider(height: AppSpacing.xl),
                  _move(l10n, move),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.opgTeachersSee(teachers.length),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              for (final (teacher, classes) in teachers)
                _teacher(l10n, teacher, classes),
            ],
          ),
          EteeloTextInput(
            controller: _message,
            inputFormatters: [
              LengthLimitingTextInputFormatter(ProgrammeLimits.message),
            ],
            label: l10n.opgWord,
            placeholder: l10n.opgWordHint,
            minLines: 2,
            maxLines: 4,
            enabled: !_saving,
            capitalization: EteeloTextCapitalization.sentence,
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.opgSave,
          icon: Icons.check_rounded,
          busy: _saving,
          onPressed: _save,
        ),
      ],
    );
  }

  Widget _move(AppLocalizations l10n, ChapterMove move) {
    final programme = widget.order.programme;
    final samePlace = move.from == move.to;
    final from = samePlace
        ? ProgrammeLabels.period(l10n, programme.period(move.fromPeriodId))
        : l10n.opgChapterFrom(move.from);
    final to = samePlace
        ? ProgrammeLabels.period(l10n, programme.period(move.toPeriodId))
        : l10n.opgChapterTo(move.to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(move.chapter.title, style: AppTypography.titleSmall),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              from,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: AppDimensions.crsMetaIcon,
              color: AppColors.textMutedAa,
            ),
            Text(
              to,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.warningInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (!samePlace && move.fromPeriodId != move.toPeriodId)
          Text(
            ProgrammeLabels.period(l10n, programme.period(move.toPeriodId)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
      ],
    );
  }

  Widget _teacher(
    AppLocalizations l10n,
    ProgrammeTeacher teacher,
    List<ProgrammeClass> classes,
  ) {
    final initials = [
      for (final word in teacher.name.split(RegExp(r'\s+')).take(2))
        if (word.isNotEmpty) word.characters.first.toUpperCase(),
    ].join();
    return Row(
      spacing: AppSpacing.md,
      children: [
        ExcludeSemantics(
          child: Container(
            width: AppDimensions.crsAvatar,
            height: AppDimensions.crsAvatar,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.bleuArdoise,
              borderRadius: AppRadius.brPill,
            ),
            child: FittedBox(
              child: Text(
                initials,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(teacher.name, style: AppTypography.labelLarge),
              Text(
                ProgrammeLabels.classes(l10n, classes),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
