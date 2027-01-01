import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pastille Payé / Partiel / À payer.
class DossierFeePill extends StatelessWidget {
  final DossierFeeState state;

  const DossierFeePill({super.key, required this.state});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: state.fill,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      state.label(AppLocalizations.of(context)!),
      style: AppTypography.labelSmall.copyWith(
        color: state.ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
