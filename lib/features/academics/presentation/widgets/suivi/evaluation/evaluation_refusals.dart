import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le serveur a refusé de cette évaluation, et pourquoi. Un geste
/// refusé se referme une fois lu.
class EvaluationRefusals extends StatelessWidget {
  final TrackedEvaluation eval;
  final ValueChanged<EvaluationGesture>? onRead;

  const EvaluationRefusals({
    super.key,
    required this.eval,
    required this.onRead,
  });

  static bool any(TrackedEvaluation eval) =>
      eval.rejectionCode != null ||
      eval.cadreRejectionCode != null ||
      eval.annonceRejectionCode != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fiche = eval.cadreRejectionCode;
    final annonce = eval.annonceRejectionCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (eval.rejectionCode != null) EteeloNotice.error(l10n.crsEdRefused),
        if (fiche != null)
          _notice(
            l10n,
            l10n.crsEdRefusedFiche(_reason(l10n, fiche)),
            EvaluationGesture.cadre,
          ),
        if (annonce != null)
          _notice(
            l10n,
            l10n.crsEdRefusedAnnounce(_reason(l10n, annonce)),
            EvaluationGesture.annonce,
          ),
      ],
    );
  }

  Widget _notice(
    AppLocalizations l10n,
    String message,
    EvaluationGesture gesture,
  ) => EteeloNotice.warning(
    message,
    action: onRead == null
        ? null
        : KubaButton(
            label: l10n.crsEdUnderstood,
            tone: KubaButtonTone.outline,
            squared: true,
            dense: true,
            onPressed: () => onRead!(gesture),
          ),
  );

  static String _reason(AppLocalizations l10n, String code) => switch (code) {
    EvaluationGestureCodes.alreadyUsed => l10n.crsEdReasonUsed,
    EvaluationGestureCodes.locked => l10n.crsEdReasonLocked,
    EvaluationGestureCodes.periodClosed => l10n.crsEdReasonClosed,
    EvaluationGestureCodes.examNotAllowed ||
    EvaluationGestureCodes.noExam => l10n.crsEdReasonExam,
    EvaluationGestureCodes.maxReached => l10n.crsEdReasonMax,
    EvaluationGestureCodes.chapitreMismatch => l10n.crsEdReasonChapter,
    EvaluationGestureCodes.coursStopped => l10n.crsEdReasonStopped,
    _ => l10n.crsEdReasonOther,
  };
}
