import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'issue de la dernière clôture : une bande verte avec les numéros émis, ou
/// une bande terre cuite qui dit pourquoi elle n'a pas abouti. L'écran a déjà
/// relu l'état dans les deux cas.
class BulletinsClotureOutcome extends StatelessWidget {
  final ClotureState state;
  final List<BulletinUnite> unites;

  const BulletinsClotureOutcome({
    super.key,
    required this.state,
    required this.unites,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = state.status == ClotureStatus.done;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: done
              ? AppColors.bulletinSealedSoft
              : AppColors.bulletinNextSoft,
          borderRadius: AppRadius.brLg,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            done ? _done(l10n) : _failure(l10n),
            style: AppTypography.bodyMedium.copyWith(
              color: done
                  ? AppColors.bulletinSealedInk
                  : AppColors.bulletinNextInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _done(AppLocalizations l10n) {
    final result = state.task!;
    final unite = unites.where((u) => u.id == state.cible?.id).firstOrNull;
    final label = unite == null ? '' : BulletinsFormat.unite(l10n, unite);
    final numeros = result.numeros;
    return [
      l10n.bulletinsDone(label, result.emis),
      if (numeros.isNotEmpty)
        l10n.bulletinsDoneRange(numeros.first, numeros.last),
      if (result.rectificatifs > 0)
        l10n.bulletinsDoneRectified(result.rectificatifs),
      if (result.gardes > 0) l10n.bulletinsDoneKept(result.gardes),
      if (result.ignores > 0) l10n.bulletinsDoneSkipped(result.ignores),
    ].join(' ');
  }

  String _failure(AppLocalizations l10n) => switch (state.failure) {
    ClotureFailure.previousOpen => l10n.bulletinsClosePreviousOpen(
      unites.parEtape ? 'stage' : 'period',
    ),
    ClotureFailure.interrupted => l10n.bulletinsCloseInterrupted,
    ClotureFailure.stalled => l10n.bulletinsCloseStalled,
    ClotureFailure.busy => l10n.bulletinsCloseBusy,
    ClotureFailure.uncertain => l10n.bulletinsCloseUncertain,
    ClotureFailure.examRequired => l10n.bulletinsCloseExamRequired,
    ClotureFailure.forbidden => l10n.bulletinsCloseForbidden,
    _ => state.serverMessage ?? l10n.bulletinsCloseRefused,
  };
}
