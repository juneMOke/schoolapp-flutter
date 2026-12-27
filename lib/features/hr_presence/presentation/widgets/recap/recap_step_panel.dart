import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_decide_list.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_send_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une étape demande de régler, sur place.
class RecapStepPanel extends StatelessWidget {
  final HrPresenceRecapState state;
  final HrRecapClosing closing;
  final HrRecapStep step;

  /// L'état de l'étape, écrit en tête au téléphone ; `null` : il est déjà
  /// sous l'étape.
  final String? heading;
  final bool stacked;
  final VoidCallback onClose;
  final VoidCallback onReopen;

  const RecapStepPanel({
    super.key,
    required this.state,
    required this.closing,
    required this.step,
    required this.heading,
    required this.stacked,
    required this.onClose,
    required this.onReopen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(stacked ? AppSpacing.md : AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.finCollectPopinBody,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (heading case final text?)
            Text(
              text,
              style: AppTypography.labelMedium.copyWith(
                color: closing.isDone(step)
                    ? AppColors.presenceMarkPresentInk
                    : AppColors.warningInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          switch (step) {
            HrRecapStep.scored => _scored(context, l10n),
            HrRecapStep.decided => _decided(l10n),
            HrRecapStep.closed => _closed(l10n),
            HrRecapStep.sent => _sent(l10n),
          },
        ],
      ),
    );
  }

  Widget _scored(BuildContext context, AppLocalizations l10n) {
    final days = closing.recap.unscoredDays;
    if (closing.isDone(HrRecapStep.scored)) {
      return _body(l10n.hrPresRecapStepScoredDone);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        _body(l10n.hrPresRecapScoredBody),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final day in days)
              KubaButton(
                label: l10n.hrPresRecapDayChip(
                  day.staffCount,
                  _short(l10n, day.date),
                ),
                icon: Icons.calendar_today_outlined,
                tone: KubaButtonTone.caution,
                height: AppDimensions.minTouchTarget,
                dense: true,
                onPressed: () => RecapGestures(context).openDay(day.date),
              ),
          ],
        ),
      ],
    );
  }

  static String _short(AppLocalizations l10n, String day) {
    final date = DateTime.parse(day);
    return l10n.hrPresenceWeekdayDay('${date.weekday}', date.day);
  }

  Widget _decided(AppLocalizations l10n) {
    final absences = closing.toDecide;
    if (absences.isNotEmpty) {
      return RecapDecideList(
        recap: closing.recap,
        absences: absences,
        stacked: stacked,
      );
    }
    final total = closing.recap.unjustifiedDays.length;
    return _body(
      total == 0
          ? l10n.hrPresRecapDecidedNoneBody
          : closing.recap.hasPay && !closing.recap.absenceDeductionEnabled
          ? l10n.hrPresRecapStepDecidedSeen(total)
          : l10n.hrPresRecapStepDecidedKept(total),
    );
  }

  Widget _closed(AppLocalizations l10n) {
    final text = _body(
      [
        l10n.hrPresRecapClosedBody,
        if (state.unsynced > 0 && !closing.isClosed)
          l10n.hrPresRecapClosedUnsynced(state.unsynced),
      ].join(' '),
    );
    if (!closing.canClose) return text;
    return Builder(
      builder: (context) {
        if (!RecapGestures(context).canClose) return text;
        final button = KubaButton(
          label: l10n.hrPresRecapCloseSend,
          icon: Icons.lock_outline,
          tone: KubaButtonTone.secondary,
          height: AppDimensions.minTouchTarget,
          busy: state.closingBusy,
          onPressed: onClose,
        );
        return stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [text, button],
              )
            : Row(
                spacing: AppSpacing.lg,
                children: [
                  Expanded(child: text),
                  button,
                ],
              );
      },
    );
  }

  Widget _sent(AppLocalizations l10n) => closing.sending == HrRecapSending.none
      ? _body(l10n.hrPresRecapSentBody)
      : RecapSendCard(
          closing: closing,
          busy: state.closingBusy || state.reopeningBusy,
          stacked: stacked,
          onRetry: onClose,
          onReopen: onReopen,
        );

  static Widget _body(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );
}
