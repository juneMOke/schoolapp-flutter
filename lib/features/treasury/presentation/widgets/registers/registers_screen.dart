import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_register_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_registers_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/new_register_tile.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/register_card.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/registers_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trésorerie ▸ Configuration des caisses (v2.1) : le bandeau, une carte par
/// caisse dans l'ordre de création, la tuile « + » (promoteur), les
/// signataires des rapports, puis la note « Bon à savoir ».
///
/// [onCreate] et [onAdjust] valent `null` hors promoteur : les gestes
/// disparaissent et l'encadré « Consultation seule » les remplace (§04). Hors
/// ligne, ils restent, grisés.
class RegistersScreen extends StatelessWidget {
  final bool online;
  final VoidCallback? onCreate;
  final ValueChanged<RegisterConfig>? onAdjust;

  /// La journée d'une caisse dans Clôture de caisse.
  final ValueChanged<String>? onSeeDay;

  /// La section « Signataires des rapports ».
  final Widget? signatories;

  const RegistersScreen({
    super.key,
    required this.online,
    this.onCreate,
    this.onAdjust,
    this.onSeeDay,
    this.signatories,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CashRegistersCubit, CashRegistersState>(
        builder: (context, state) {
          final live = online && state.snapshotAt == null;
          final missing = _missing(state);
          final offered = onCreate != null && missing.isNotEmpty;
          final create = offered && live ? onCreate : null;
          // Ctrl+N : « Nouvelle caisse », tant qu'une devise reste sans
          // caisse. Le raccourci reste posé (l'arbre ne change pas de forme)
          // et ne prend la touche que si le bouton est offert.
          return PageActionShortcut(
            action: PageAction.create,
            onInvoke: onCreate,
            isAllowed: () => create != null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RegistersBanner(
                  online: online,
                  snapshotAt: state.snapshotAt,
                  // Sans aucune caisse, l'état vide porte le geste.
                  showCreate: offered && state.registers.isNotEmpty,
                  onCreate: create,
                ),
                const SizedBox(height: AppSpacing.lg),
                _body(context, state, missing, create, live: live),
                if (signatories case final signatories?) ...[
                  const SizedBox(height: AppSpacing.lg),
                  signatories,
                ],
                if (state.registers.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const GoodToKnowNote(),
                ],
              ],
            ),
          );
        },
      );

  /// Les devises encore sans caisse, une fois les caisses connues.
  List<TreasuryCurrency> _missing(CashRegistersState state) =>
      state.status != CashRegistersStatus.ready
      ? const []
      : CashRegisterRules.availableCurrencies([
          for (final config in state.registers) config.register,
        ]);

  Widget _body(
    BuildContext context,
    CashRegistersState state,
    List<TreasuryCurrency> missing,
    VoidCallback? create, {
    required bool live,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return switch (state.status) {
      CashRegistersStatus.loading => Semantics(
        label: l10n.treasuryRegistersLoading,
        child: _RegisterGrid(
          children: [
            for (final _ in TreasuryCurrency.values)
              const EteeloSkeletonBox(
                height: AppDimensions.treasuryRegisterSkeletonHeight,
                borderRadius: AppRadius.brLg,
              ),
          ],
        ),
      ),
      CashRegistersStatus.failure => TreasuryResultsErrorState(
        failure: state.failure ?? const ServerFailure(),
        onRetry: context.read<CashRegistersCubit>().load,
      ),
      _ when state.registers.isEmpty => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onCreate == null) ...[
            _readOnly(l10n),
            const SizedBox(height: AppSpacing.lg),
          ],
          EteeloEmptyResult(
            label: l10n.treasuryEmptyTitle,
            description: l10n.treasuryEmptyConfig,
            medallionIcon: Icons.payments_outlined,
            fullWidthCard: true,
            primaryAction: onCreate == null
                ? null
                : EteeloButton.primary(
                    label: l10n.treasuryCreateRegister,
                    icon: Icons.add,
                    onPressed: create,
                    fullWidth: false,
                  ),
          ),
        ],
      ),
      _ => _cards(context, state, missing, create, live: live),
    };
  }

  Widget _cards(
    BuildContext context,
    CashRegistersState state,
    List<TreasuryCurrency> missing,
    VoidCallback? create, {
    required bool live,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final adjust = onAdjust;
    final seeDay = onSeeDay;
    // Le jour du serveur ; à défaut, celui de l'école.
    final today = context.select<TreasuryOverviewCubit, DateTime>(
      (cubit) =>
          cubit.state.overview?.businessDate ??
          SchoolTime.today(DateTime.now()),
    );
    final cards = [
      for (final config in state.registers)
        RegisterCard(
          key: ValueKey(config.register.id),
          config: config,
          online: live,
          changed: state.changed == config.register.id,
          isNew: CashRegisterRules.isNew(config.register, today),
          onAdjust: adjust == null ? null : () => adjust(config),
          onSeeDay: seeDay == null ? null : () => seeDay(config.register.id),
        ),
      if (onCreate != null && missing.isNotEmpty)
        NewRegisterTile(
          key: const ValueKey('new'),
          onTap: create,
          missing: missing,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterCurrencyPills(
          registers: [for (final config in state.registers) config.register],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (onCreate == null && adjust == null) ...[
          _readOnly(l10n),
          const SizedBox(height: AppSpacing.lg),
        ],
        _RegisterGrid(
          children: [
            for (final (index, card) in cards.indexed)
              DashboardArrival(key: card.key, index: index, child: card),
          ],
        ),
      ],
    );
  }

  Widget _readOnly(AppLocalizations l10n) => TreasuryNote(
    icon: Icons.visibility_outlined,
    tone: TreasuryTones.neutral,
    text: l10n.treasuryReadOnlyPromoter,
  );
}

/// La grille des caisses : 300 dp au moins par carte, et la même largeur de
/// colonne qu'il y ait une, deux ou trois cartes.
class _RegisterGrid extends StatelessWidget {
  final List<Widget> children;

  const _RegisterGrid({required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpacing.lg;
      final columns =
          ((box.maxWidth + gap) /
                  (AppDimensions.treasuryRegisterCardMinWidth + gap))
              .floor()
              .clamp(1, 3);
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children)
            SizedBox(key: child.key, width: width, child: child),
        ],
      );
    },
  );
}
