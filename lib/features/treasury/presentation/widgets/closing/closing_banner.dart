import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_offline_band.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de Clôture : la frise « Ce soir » de la journée affichée, puis
/// les tuiles du tableau de bord, toujours pour **aujourd'hui** (R24).
class ClosingBanner extends StatelessWidget {
  final bool online;

  /// L'heure de la photo de la journée affichée, sans réseau.
  final DateTime? snapshotAt;

  /// La frise ; `null` en semaine et en mois, ou sans caisse.
  final Widget? strip;

  /// La page montre un autre jour qu'aujourd'hui, ou une période.
  final bool elsewhere;

  /// La journée affichée est en erreur : ni frise ni tuiles.
  final bool failed;
  final ValueChanged<String?> onOpenToday;
  final VoidCallback onReports;

  const ClosingBanner({
    super.key,
    required this.online,
    required this.snapshotAt,
    required this.strip,
    required this.elsewhere,
    required this.failed,
    required this.onOpenToday,
    required this.onReports,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<TreasuryOverviewCubit, TreasuryOverviewState>(
      builder: (context, state) {
        final overview = state.overview;
        // La journée et les soldes se lisent à part : que l'un des deux
        // vienne d'une photo suffit, et la plus ancienne date le bandeau.
        final photos = [?snapshotAt, ?state.snapshotAt]..sort();
        final offline = !online || photos.isNotEmpty;
        // En erreur, la page ne montre aucun chiffre : elle ne les date pas.
        final readAt = failed ? null : photos.firstOrNull ?? state.readAt;
        final tiled =
            overview != null && overview.registers.isNotEmpty && !failed;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TreasuryBanner(
              title: l10n.treasuryClosingTitle,
              subtitle: l10n.treasuryClosingSubtitle,
              yearName: overview?.academicYear.name,
              offline: offline,
              readAt: readAt,
              strip: strip,
              tiles: !tiled
                  ? null
                  : LayoutBuilder(
                      builder: (context, box) => TreasuryTiles(
                        overview: overview,
                        width: box.maxWidth,
                        offline: offline,
                        elsewhere: elsewhere,
                        onRegister: onOpenToday,
                        onDay: () => onOpenToday(null),
                        onReports: onReports,
                      ),
                    ),
            ),
            if (offline && readAt != null) ...[
              const SizedBox(height: AppSpacing.md),
              TreasuryOfflineBand(readAt: readAt, pending: state.pending),
            ],
          ],
        );
      },
    );
  }
}
