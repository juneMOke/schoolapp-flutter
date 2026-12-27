import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_flight.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_online.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en est le mois clos vers la Paie. Rien n'est envoyé d'ici : la Paie lit
/// le mois dès que le serveur a reçu la clôture.
class RecapSendCard extends StatelessWidget {
  final HrRecapClosing closing;
  final bool busy;
  final bool stacked;
  final VoidCallback onRetry;
  final VoidCallback onReopen;

  const RecapSendCard({
    super.key,
    required this.closing,
    required this.busy,
    required this.stacked,
    required this.onRetry,
    required this.onReopen,
  });

  /// Un refus de droit ne se retente pas.
  static const _forbidden = {'HTTP_403', 'MONTH_CLOSE_FORBIDDEN'};

  @override
  Widget build(BuildContext context) =>
      RecapOnline(builder: (context, online) => _card(context, online));

  Widget _card(BuildContext context, bool online) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RecapGestures(context);
    final recap = closing.recap;
    final sending = closing.sending;
    final failed = sending == HrRecapSending.failed;
    final forbidden = failed && _forbidden.contains(closing.refusalCode);
    final (Color wash, Color edge, Color ink) = switch (sending) {
      HrRecapSending.failed => (
        AppColors.presenceMarkAbsentSoft,
        AppColors.presenceMarkAbsentBorder,
        AppColors.presenceMarkAbsentInk,
      ),
      HrRecapSending.received => (
        AppColors.presenceMarkPresentSoft,
        AppColors.presenceMarkPresentBorder,
        AppColors.presenceMarkPresentInk,
      ),
      _ when !online => (
        AppColors.presenceMarkLateSoft,
        AppColors.presenceMarkLateBorder,
        AppColors.presenceMarkLateInk,
      ),
      _ => (
        AppColors.bleuArdoiseSoft,
        AppColors.finCollectFieldBorder,
        AppColors.bleuArdoise,
      ),
    };
    final texts = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            switch (sending) {
              HrRecapSending.received => l10n.hrPresRecapSendDone,
              HrRecapSending.failed => l10n.hrPresRecapSendFailed,
              _ =>
                online
                    ? l10n.hrPresRecapSendRunning
                    : l10n.hrPresRecapSendOffline,
            },
            style: AppTypography.titleSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            forbidden
                ? l10n.hrPresRecapSendForbidden
                : failed
                ? l10n.hrPresRecapSendFailedBody
                : _summary(context, l10n),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
    final actions = [
      if (sending == HrRecapSending.received &&
          recap.reopenable &&
          gestures.canReopen)
        KubaButton(
          label: l10n.hrPresenceRecapReopen,
          icon: Icons.lock_open,
          tone: KubaButtonTone.outline,
          height: AppDimensions.minTouchTarget,
          busy: busy,
          onPressed: onReopen,
        ),
      if (sending == HrRecapSending.received && gestures.canOpenPayroll)
        KubaButton(
          label: l10n.hrPresRecapOpenPayroll(
            RecapText.month(context, recap.month),
          ),
          icon: Icons.arrow_forward,
          tone: KubaButtonTone.secondary,
          height: AppDimensions.minTouchTarget,
          onPressed: () => gestures.openPayroll(recap.month),
        ),
      if (failed && !forbidden && closing.canClose && gestures.canClose)
        KubaButton(
          label: l10n.hrPresRecapSendRetry,
          icon: Icons.refresh,
          tone: KubaButtonTone.secondary,
          height: AppDimensions.minTouchTarget,
          busy: busy,
          onPressed: onRetry,
        ),
    ];
    final flight = RecapFlight(
      flying: sending == HrRecapSending.pending && online,
      icon: switch (sending) {
        HrRecapSending.received => Icons.check,
        HrRecapSending.failed => Icons.close,
        _ => Icons.payments_outlined,
      },
      tone: sending == HrRecapSending.pending ? AppColors.bleuArdoise : ink,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: edge),
        gradient: LinearGradient(colors: [wash, AppColors.surfaceRaised]),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                flight,
                texts,
                if (actions.isNotEmpty) _wrap(actions, WrapAlignment.start),
              ],
            )
          : Row(
              spacing: AppSpacing.lg,
              children: [
                flight,
                Expanded(child: texts),
                if (actions.isNotEmpty)
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _wrap(actions, WrapAlignment.end),
                    ),
                  ),
              ],
            ),
    );
  }

  static Widget _wrap(List<Widget> actions, WrapAlignment alignment) => Wrap(
    alignment: alignment,
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: actions,
  );

  /// « Clôturé le 5 sept. 2026 · 1:36 par … · 28,19 $ de retenues ».
  String _summary(BuildContext context, AppLocalizations l10n) {
    final recap = closing.recap;
    final when = RecapText.moment(
      context,
      recap.closedAt ?? closing.lock?.lockedAt,
    );
    final by = recap.closedBy ?? closing.lock?.lockedByName;
    final deducted = [
      for (final amount in recap.totals.amounts ?? const [])
        if (amount.absenceDeductionInCents > 0)
          RecapText.money(amount.absenceDeductionInCents, amount.currency),
    ];
    return [
      if (when != null)
        l10n.hrPresRecapSendClosedOn(
          by == null ? when : l10n.hrPresRecapSendBy(when, by),
        )
      else
        l10n.hrPresRecapStepClosedHere,
      if (recap.hasPay)
        deducted.isEmpty
            ? l10n.hrPresRecapSendNoDeduction
            : l10n.hrPresRecapSendDeduction(deducted.join(' + ')),
    ].join(' · ');
  }
}
