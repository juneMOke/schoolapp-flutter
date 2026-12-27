import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_offline_band.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de Configuration : celui des deux autres écrans, sans tuiles ni
/// frise (R25), avec « Nouvelle caisse » tant qu'une devise n'a pas la sienne.
class RegistersBanner extends StatelessWidget {
  final bool online;

  /// L'heure de la photo des caisses, sans réseau.
  final DateTime? snapshotAt;

  /// Le bouton est là ; [onCreate] `null` le grise (hors ligne).
  final bool showCreate;
  final VoidCallback? onCreate;

  const RegistersBanner({
    super.key,
    required this.online,
    required this.snapshotAt,
    required this.showCreate,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<TreasuryOverviewCubit, TreasuryOverviewState>(
      builder: (context, state) {
        final offline = !online || snapshotAt != null;
        final readAt = snapshotAt ?? state.readAt;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TreasuryBanner(
              title: l10n.treasuryConfigTitle,
              subtitle: l10n.treasuryConfigSubtitle,
              yearName: state.overview?.academicYear.name,
              offline: offline,
              readAt: readAt,
              action: showCreate
                  ? KubaBannerAction(
                      label: l10n.treasuryNewRegister,
                      icon: Icons.add,
                      primary: true,
                      onPressed: onCreate,
                    )
                  : null,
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

/// « $ 1 caisse en dollars » · « FC 0 caisse en francs ».
class RegisterCurrencyPills extends StatelessWidget {
  final List<CashRegister> registers;

  const RegisterCurrencyPills({super.key, required this.registers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final currency in TreasuryCurrency.values)
          _pill(
            currency,
            registers.where((r) => r.currency == currency).length,
            l10n,
          ),
      ],
    );
  }

  Widget _pill(TreasuryCurrency currency, int count, AppLocalizations l10n) {
    final tone = TreasuryTones.currency(currency);
    final text = switch (currency) {
      TreasuryCurrency.usd => l10n.treasuryRegistersUsd(count),
      TreasuryCurrency.cdf => l10n.treasuryRegistersCdf(count),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: tone.soft,
        border: Border.all(color: tone.border),
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        '${TreasuryFormat.symbol(currency)} $text',
        style: AppTypography.labelMedium.copyWith(color: tone.ink),
      ),
    );
  }
}
