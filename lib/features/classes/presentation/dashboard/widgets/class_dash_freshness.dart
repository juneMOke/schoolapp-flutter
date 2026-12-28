import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ● À jour · il y a 3 min » : l'âge réel de la dernière synchronisation.
/// Passé un jour, la pastille ne dit plus « à jour » ; jamais synchronisé, ou
/// année passée, elle ne paraît pas. Une copie hors ligne dit sa date.
class ClassDashFreshness extends StatefulWidget {
  final DateTime Function() now;
  final bool isCurrentYear;

  /// La date de la copie gardée, quand le serveur n'a pas répondu.
  final DateTime? keptSince;

  const ClassDashFreshness({
    super.key,
    required this.now,
    required this.isCurrentYear,
    this.keptSince,
  });

  @override
  State<ClassDashFreshness> createState() => _ClassDashFreshnessState();
}

class _ClassDashFreshnessState extends State<ClassDashFreshness> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  (String, Color)? _content(AppLocalizations l10n, int? lastSyncAtMs) {
    if (!widget.isCurrentYear) {
      final since = widget.keptSince;
      return since == null
          ? null
          : (l10n.clsDashKeptCopy(since), AppColors.syncWarningOnDark);
    }
    if (lastSyncAtMs == null) return null;
    // L'heure vient du serveur : une horloge en retard donnerait un âge
    // négatif.
    final elapsed = Duration(
      milliseconds: widget.now().millisecondsSinceEpoch - lastSyncAtMs,
    );
    if (elapsed.inDays >= 1) {
      return (
        l10n.clsDashFreshOld(elapsed.inDays),
        AppColors.syncWarningOnDark,
      );
    }
    final label = elapsed.inMinutes < 1
        ? l10n.clsDashFreshNow
        : elapsed.inHours < 1
        ? l10n.clsDashFreshMinutes(elapsed.inMinutes)
        : l10n.clsDashFreshHours(elapsed.inHours);
    return (label, AppColors.clsDashBannerFresh);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sync = context.watch<SyncStatusCubit?>();
    final content = _content(l10n, sync?.state.lastSyncAtMs);
    if (content == null) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            CircleAvatar(
              radius: AppDimensions.clsDashDot / 2,
              backgroundColor: content.$2,
            ),
            Flexible(
              child: Text(
                content.$1,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.kubaBannerOn,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
