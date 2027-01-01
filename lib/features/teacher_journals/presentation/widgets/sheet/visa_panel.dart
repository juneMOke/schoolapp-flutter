import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le visa de la journée : à poser, posé, ou trop tôt.
class VisaPanel extends StatefulWidget {
  final SheetDay day;

  /// Nuls : hors connexion, rien ne se pose ni ne se retire.
  final Future<Failure?> Function()? onSign;
  final Future<Failure?> Function()? onUnsign;

  const VisaPanel({
    super.key,
    required this.day,
    required this.onSign,
    required this.onUnsign,
  });

  @override
  State<VisaPanel> createState() => _VisaPanelState();
}

class _VisaPanelState extends State<VisaPanel> {
  bool _busy = false;

  Future<void> _run(Future<Failure?> Function() gesture, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    final failure = await gesture();
    if (!mounted) return;
    setState(() => _busy = false);
    failure == null
        ? AppSnackBar.showSuccess(context, done)
        : AppSnackBar.showError(
            context,
            TeacherJournalLabels.failure(
              AppLocalizations.of(context)!,
              failure,
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final day = widget.day.day;
    final missing = day.expected - day.filled;
    final visa = day.visa;
    final signed = visa != null;
    final (title, hint) = switch (day.state) {
      _ when signed => (
        l10n.tjnVisaDone,
        [
          l10n.tjnVisaBy(
            visa.by ?? '—',
            TeacherJournalLabels.moment(context, visa.at),
          ),
          if (missing > 0) l10n.tjnMissing(missing),
          if (day.changedSinceVisa) l10n.tjnVisaChanged,
        ].join(' · '),
      ),
      JournalDayState.upcoming => (l10n.tjnVisaComing, l10n.tjnVisaComingHint),
      JournalDayState.today => (l10n.tjnVisaComing, l10n.tjnVisaToday),
      _ when missing > 0 => (l10n.tjnVisaToDo, l10n.tjnVisaMissing(missing)),
      _ => (l10n.tjnVisaToDo, l10n.tjnVisaComplete),
    };
    final action = signed
        ? _button(
            l10n.tjnVisaRemove,
            Icons.undo_rounded,
            KubaButtonTone.outline,
            widget.onUnsign,
            l10n.tjnVisaRemoved,
          )
        : switch (day.state) {
            JournalDayState.incomplete ||
            JournalDayState.complete ||
            JournalDayState.none => _button(
              l10n.tjnVisaDo,
              Icons.approval_outlined,
              KubaButtonTone.secondary,
              widget.onSign,
              l10n.tjnVisaSaved,
            ),
            _ => null,
          };
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >=
            MediaQuery.textScalerOf(context).scale(AppDimensions.tjnRowMin);
        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: signed ? AppColors.crsDoneSoft : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
            border: Border.all(
              color: signed
                  ? AppColors.vertSavane.withValues(alpha: 0.3)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                spacing: AppSpacing.lg,
                children: [
                  _stamp(signed),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(title, style: AppTypography.serifDialogTitle),
                        Text(
                          hint,
                          style: AppTypography.bodyMedium.copyWith(
                            color: day.changedSinceVisa
                                ? AppColors.warningInk
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (wide) ?action,
                ],
              ),
              if (!wide) ?action,
            ],
          ),
        );
      },
    );
  }

  Widget _stamp(bool signed) => ExcludeSemantics(
    child: CustomPaint(
      foregroundPainter: signed
          ? null
          : const DashedRRectPainter(
              color: AppColors.textMuted,
              borderRadius: AppRadius.brPill,
            ),
      child: Container(
        width: AppDimensions.crsTileHero,
        height: AppDimensions.crsTileHero,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: signed
              ? Border.all(color: AppColors.vertSavane, width: 2)
              : null,
        ),
        child: Icon(
          Icons.approval_outlined,
          color: signed ? AppColors.vertSavane : AppColors.textSecondary,
        ),
      ),
    ),
  );

  Widget _button(
    String label,
    IconData icon,
    KubaButtonTone tone,
    Future<Failure?> Function()? gesture,
    String done,
  ) => KubaButton(
    label: label,
    icon: icon,
    tone: tone,
    squared: true,
    busy: _busy,
    onPressed: gesture == null ? null : () => unawaited(_run(gesture, done)),
  );
}
