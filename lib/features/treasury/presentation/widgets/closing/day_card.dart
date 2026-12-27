import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_day_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/day_movements_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card_figures.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card_footer.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card_header.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card_remaining.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/movement_row.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/movements_list.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une caisse sur la journée affichée (B3) : l'ouverture, les entrées et les
/// sorties (dépliables), le reste, et le pied — clôturer, ou ce qui l'en
/// empêche, ou la clôture et son écart.
class DayCard extends StatefulWidget {
  final CashDaySummary summary;
  final DateTime date;
  final bool isToday;
  final ClosingBlock? block;
  final int pendingSyncCount;
  final VoidCallback? onClose;
  final VoidCallback? onReopen;
  final Future<void> Function(CashMovement movement, bool alreadyCounted)?
  onAnswer;

  const DayCard({
    super.key,
    required this.summary,
    required this.date,
    required this.isToday,
    required this.block,
    this.pendingSyncCount = 0,
    this.onClose,
    this.onReopen,
    this.onAnswer,
  });

  /// La largeur sous laquelle le registre déplié passe sur deux lignes :
  /// [MovementColumns.wideMin], plus le rembourrage de la carte et le filet
  /// (1 dp par côté) de la liste.
  static const double ledgerColumnsMinWidth =
      MovementColumns.wideMin + 2 * _padding + 2;

  static const double _padding = AppSpacing.lg;

  @override
  State<DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<DayCard> {
  /// Une seule liste ouverte par carte.
  MovementDirection? _open;

  /// La liste montrée, gardée le temps qu'elle se replie.
  DayMovementsCubit? _moves;

  /// « Voir et confirmer » cherche la ligne qui attend, d'un côté ou de
  /// l'autre.
  bool _seeking = false;

  @override
  void didUpdateWidget(DayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // La journée relue (clôture, écart, réouverture) change le résumé : la
    // liste dépliée se relit avec lui, sinon son total ne tomberait plus sur
    // la case.
    if (oldWidget.summary != widget.summary && _open != null) {
      unawaited(_moves?.refresh());
    }
  }

  @override
  void dispose() {
    _moves?.close();
    super.dispose();
  }

  void _toggle(MovementDirection direction) =>
      _open == direction ? setState(() => _open = null) : _show(direction);

  void _show(MovementDirection direction) {
    final previous = _moves;
    setState(() {
      _open = direction;
      _moves = DayMovementsCubit(
        GetIt.instance<TreasuryDayRepository>(),
        date: widget.date,
        registerId: widget.summary.register.id,
        direction: direction,
      )..load();
    });
    previous?.close();
  }

  void _seeAwaiting() {
    _seeking = true;
    _show(MovementDirection.inflow);
  }

  /// La ligne n'est pas dans les entrées : on ouvre les sorties. Ni l'une ni
  /// l'autre : elle est inscrite sur une autre journée, on dit où.
  void _sought(DayMovementsState state) {
    if (!_seeking || state.status != DayMovementsStatus.ready) return;
    _seeking = false;
    if (state.awaitingHere) return;
    if (state.awaitingElsewhere) {
      _show(
        _open == MovementDirection.inflow
            ? MovementDirection.outflow
            : MovementDirection.inflow,
      );
      return;
    }
    AppSnackBar.showInfo(
      context,
      AppLocalizations.of(context)!.treasuryCloseAfterClosureWhere,
    );
  }

  Future<void> _answer(CashMovement movement, bool already) async {
    final before = widget.summary;
    await widget.onAnswer!(movement, already);
    if (mounted && widget.summary == before) await _moves?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final moves = _moves;
    return TreasuryGlow(
      lit: summary.isClosed,
      color: TreasuryTones.inflow.ink,
      borderRadius: AppRadius.brLg,
      duration: AppMotion.treasuryCardGlow,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.border),
          boxShadow: TreasuryTones.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DayCardHeader(
                summary: summary,
                date: widget.date,
                isToday: widget.isToday,
              ),
              Padding(
                padding: const EdgeInsets.all(DayCard._padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DayCardFigures(
                      summary: summary,
                      open: _open,
                      onToggle: _toggle,
                    ),
                    EteeloDisclosure(
                      open: _open != null,
                      duration: AppMotion.treasuryDetail,
                      child: moves == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.md,
                              ),
                              child: _movements(moves),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DayCardRemaining(summary: summary, isToday: widget.isToday),
                    const SizedBox(height: AppSpacing.md),
                    DayCardFooter(
                      summary: summary,
                      block: widget.block,
                      pendingSyncCount: widget.pendingSyncCount,
                      onClose: widget.onClose,
                      onReopen: widget.onReopen,
                      onSeeAwaiting: _seeAwaiting,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _movements(DayMovementsCubit moves) => BlocProvider.value(
    value: moves,
    child: BlocListener<DayMovementsCubit, DayMovementsState>(
      listener: (_, state) => _sought(state),
      child: MovementsList(
        // Une autre liste repart de sa propre recherche.
        key: ObjectKey(moves),
        currency: widget.summary.register.currency,
        direction: moves.direction,
        onAnswer: widget.onAnswer == null ? null : _answer,
      ),
    ),
  );
}
