import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom, l'icône et l'état écrit de chaque étape.
class RecapStepTexts {
  final HrRecapClosing closing;
  final bool canClose;

  const RecapStepTexts({required this.closing, required this.canClose});

  static IconData icon(HrRecapStep step) => switch (step) {
    HrRecapStep.scored => Icons.event_available_outlined,
    HrRecapStep.decided => Icons.checklist_rounded,
    HrRecapStep.closed => Icons.lock_outline,
    HrRecapStep.sent => Icons.send_outlined,
  };

  static String label(AppLocalizations l10n, HrRecapStep step) =>
      switch (step) {
        HrRecapStep.scored => l10n.hrPresRecapStepScored,
        HrRecapStep.decided => l10n.hrPresRecapStepDecided,
        HrRecapStep.closed => l10n.hrPresRecapStepClosed,
        HrRecapStep.sent => l10n.hrPresRecapStepSent,
      };

  String detail(BuildContext context, HrRecapStep step) {
    final l10n = AppLocalizations.of(context)!;
    final recap = closing.recap;
    return switch (step) {
      HrRecapStep.scored =>
        recap.unscored == 0
            ? l10n.hrPresRecapStepScoredDone
            : closing.isClosed
            ? l10n.hrPresRecapStepScoredClosed(recap.unscored)
            : l10n.hrPresRecapStepScoredTodo(recap.unscored),
      HrRecapStep.decided => _decided(l10n, recap),
      HrRecapStep.closed => _closed(context, l10n, recap),
      HrRecapStep.sent => switch (closing.sending) {
        HrRecapSending.none => l10n.hrPresRecapStepSentTodo,
        HrRecapSending.pending => l10n.hrPresRecapStepSentPending,
        HrRecapSending.received => l10n.hrPresRecapStepSentDone,
        HrRecapSending.failed => l10n.hrPresRecapStepSentFailed,
      },
    };
  }

  String _decided(AppLocalizations l10n, HrAttendanceRecap recap) {
    final left = closing.toDecide.length;
    final total = recap.unjustifiedDays.length;
    if (left > 0) return l10n.hrPresRecapStepDecidedTodo(left);
    if (total == 0) return l10n.hrPresRecapStepDecidedNone;
    return recap.hasPay && !recap.absenceDeductionEnabled
        ? l10n.hrPresRecapStepDecidedSeen(total)
        : l10n.hrPresRecapStepDecidedKept(total);
  }

  /// La date où la clôture s'ouvre ne s'écrit qu'ici, une seule fois.
  String _closed(
    BuildContext context,
    AppLocalizations l10n,
    HrAttendanceRecap recap,
  ) {
    if (closing.isClosed) {
      final when = RecapText.moment(
        context,
        recap.closedAt ?? closing.lock?.lockedAt,
      );
      return when == null
          ? l10n.hrPresRecapStepClosedHere
          : l10n.hrPresRecapStepClosedOn(when);
    }
    if (!canClose) return l10n.hrPresRecapStepClosedRole;
    if (recap.closable) {
      return closing.toDecide.isEmpty
          ? l10n.hrPresRecapStepClosedReady
          : l10n.hrPresRecapStepClosedAfter;
    }
    if (recap.toDate) {
      return switch (recap.closableFrom) {
        final from? => l10n.hrPresRecapStepClosedFrom(
          RecapText.day(context, from),
        ),
        null => l10n.hrPresRecapStepClosedWait,
      };
    }
    // Un mois passé que le serveur ne laisse pas clore à ce compte.
    return l10n.hrPresRecapStepClosedRole;
  }
}
