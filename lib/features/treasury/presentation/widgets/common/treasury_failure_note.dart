import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_refusal.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_failure_text.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un geste qui n'a pas abouti, dit dans sa popin : la saisie reste, la
/// raison s'affiche.
class TreasuryFailureNote extends StatelessWidget {
  final Failure failure;

  const TreasuryFailureNote({super.key, required this.failure});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: TreasuryNote(
        icon: Icons.error_outline,
        tone: TreasuryTones.outflow,
        text:
            _reopened(l10n) ??
            l10n.treasurySaveFailed(l10n.treasuryFailureReason(failure)),
      ),
    );
  }

  /// Quelqu'un a rouvert avant nous : le refus porte sa réouverture.
  String? _reopened(AppLocalizations l10n) {
    final failure = this.failure;
    if (failure is! TreasuryRefusalFailure ||
        failure.refusal != TreasuryRefusal.closureAlreadyReopened) {
      return null;
    }
    final at = failure.closure?.reopenedAt;
    final by = failure.closure?.reopenedByName;
    return at == null || by == null
        ? null
        : l10n.treasuryReopenedAlreadyBy(TreasuryFormat.time(at), by);
  }
}
