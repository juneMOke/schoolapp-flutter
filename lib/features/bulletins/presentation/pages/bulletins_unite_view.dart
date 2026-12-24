import 'dart:async';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_resume_note.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture/bulletins_cloture_band.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_list_panel.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_selection_bar.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_panel.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_sealed_panel.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La case choisie : l'issue ou la progression d'une clôture, « Avant de
/// sceller » ou « Bulletins scellés », puis la liste de la classe.
class BulletinsUniteView extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinUnite> unites;
  final BulletinsState state;
  final BulletinsCibleState cible;
  final List<BulletinRow> rows;
  final BulletinsGestures gestures;
  final BulletinsRights rights;
  final bool printing;

  /// Le nom de la classe, pour les examens qui y manquent.
  final String classe;

  const BulletinsUniteView({
    super.key,
    required this.unite,
    required this.unites,
    required this.state,
    required this.cible,
    required this.rows,
    required this.gestures,
    required this.rights,
    required this.printing,
    required this.classe,
  });

  /// Un bulletin à remettre : scellé, pas encore remis.
  static bool deliverable(BulletinScelle b) => b.remisLe == null;

  /// Une remise s'annule le jour même (contrat §1.2 bis). Le serveur juge
  /// sur SON jour (Kinshasa) : on compare à son `aujourdhui`, l'horloge de
  /// la tablette ne sert qu'à défaut.
  static bool cancellable(BulletinScelle b, DateTime today) {
    final remisLe = b.remisLe;
    return remisLe != null && BulletinsFormat.sameDay(remisLe, today);
  }

  /// Le jour du serveur, lu dans l'en-tête des résultats de la classe.
  static DateTime today(BulletinsCibleState cible) =>
      DateTime.tryParse(cible.results?.entete.aujourdhui ?? '') ??
      DateTime.now();

  bool get _sealed => unite.etat == BulletinUniteEtat.scellee;

  Widget _error(BuildContext context) =>
      unite.etat != BulletinUniteEtat.scellee && cible.noCourse
      ? EteeloEmptyResult(
          medallionIcon: Icons.menu_book_outlined,
          label: AppLocalizations.of(context)!.bulletinsNoCourseTitle,
          description: AppLocalizations.of(context)!.bulletinsNoCourseMessage,
          fullWidthCard: true,
        )
      : ResultatsResultsErrorState(
          type: unite.etat == BulletinUniteEtat.scellee
              ? state.listErrorType
              : cible.resultsError,
          onRetry: unite.etat == BulletinUniteEtat.scellee
              ? context.read<BulletinsCubit>().reloadList
              : context.read<BulletinsCibleCubit>().reload,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onContactAdmin: resultatsContactSupport,
        );

  /// L'état d'erreur ou d'attente de la liste ; `null` : elle est là.
  Widget? _pending(BuildContext context) {
    final failed = _sealed
        ? state.listStatus == BulletinsStatus.failure
        : cible.results == null &&
              cible.resultsStatus == BulletinsCibleStatus.failure;
    if (failed) return _error(context);
    final ready = _sealed
        ? state.listStatus == BulletinsStatus.ready
        : cible.results != null;
    if (!ready) {
      return const EteeloListSkeleton(
        rowCount: AppDimensions.bulletinsSkeletonRows,
      );
    }
    return rows.isEmpty
        ? EteeloEmptyResult(
            medallionIcon: Icons.groups_outlined,
            label: AppLocalizations.of(context)!.rclEmptyClassTitle,
            description: AppLocalizations.of(context)!.rclEmptyClassMessage,
            fullWidthCard: true,
          )
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = AppDimensions.rdTabPad;
    final recueLe = state.recueLe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsUnitScope(
          stages: unites.parEtape,
          child: BulletinsClotureBand(
            unites: unites,
            classe: classe,
            canDeclare: rights.seal,
          ),
        ),
        if (_sealed && state.horsLigne && recueLe != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.bulletinsOfflineCopy(BulletinsFormat.day(recueLe)),
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ResultsCascade(
          key: ValueKey(('panel', unite.id)),
          index: 1,
          child: _sealed
              ? BulletinsSealedPanel(
                  unite: unite,
                  bulletins: state.bulletins,
                  onDashboard: gestures.openDashboard,
                  resume: _resume(),
                )
              : _prepare(context),
        ),
        const SizedBox(height: gap),
        _pending(context) ??
            ResultsCascade(
              key: ValueKey(('list', unite.id)),
              index: 2,
              child: _list(context),
            ),
      ],
    );
  }

  /// La reprise d'une étape scellée en partie ; `null` : tout est scellé.
  Widget? _resume() {
    final missing = cible.preparation?.total;
    if (unite.scellement != Scellement.partiel || missing == 0) return null;
    return BlocBuilder<ClotureCubit, ClotureState>(
      buildWhen: (p, c) => p.busy != c.busy,
      builder: (context, cloture) => BulletinsResumeNote(
        missing: missing,
        sealing: cloture.busy,
        onResume: rights.seal ? gestures.seal : null,
      ),
    );
  }

  Widget _prepare(BuildContext context) {
    final next = unites.prochaine;
    return BlocBuilder<ClotureCubit, ClotureState>(
      buildWhen: (p, c) => p.busy != c.busy,
      builder: (context, cloture) => BulletinsPrepPanel(
        unite: unite,
        preparation: cible.preparation,
        blockedBy: next != null && next.id != unite.id ? next : null,
        canSeal: rights.seal && next?.id == unite.id,
        sealing: cloture.busy,
        onSeal: gestures.seal,
        error: cible.prepStatus == BulletinsCibleStatus.failure
            ? ResultatsResultsErrorState(
                type: cible.prepError,
                // Une étape scellée d'un autre poste refuse sa préparation :
                // son état se relit aussi.
                onRetry: () {
                  unawaited(context.read<BulletinsCubit>().reload());
                  unawaited(context.read<BulletinsCibleCubit>().reload());
                },
                onReconnect: () =>
                    context.read<AuthBloc>().add(const AuthLogoutRequested()),
                onContactAdmin: resultatsContactSupport,
              )
            : null,
        onGoToNext: () {
          if (next != null) gestures.select(next.id);
        },
        onOpenEntry: rights.enter ? gestures.openEntry : null,
      ),
    );
  }

  Widget _list(BuildContext context) =>
      BlocBuilder<BulletinsViewCubit, BulletinsViewState>(
        builder: (context, view) {
          final actions = context.read<BulletinsViewCubit>();
          return BulletinsListPanel(
            unite: unite,
            rows: rows,
            seuil: cible.results?.entete.seuil,
            view: view,
            onFilter: actions.filter,
            onToggle: actions.toggle,
            onToggleAll: actions.toggleAll,
            onOpen: gestures.previewRow,
            selectionBar: _selection(context, view),
          );
        },
      );

  Widget _selection(BuildContext context, BulletinsViewState view) =>
      BlocBuilder<BulletinsRemiseCubit, BulletinsRemiseState>(
        buildWhen: (p, c) => p.busy != c.busy,
        builder: (context, remise) {
          final picked = [
            for (final r in rows)
              if (view.selected.contains(r.key)) r,
          ];
          final bulletins = [for (final r in picked) ?r.bulletin];
          final toDeliver = [
            for (final b in bulletins)
              if (deliverable(b)) b.id,
          ];
          final day = today(cible);
          final deliver = rights.deliver && _sealed && remise.busy == null;
          return BulletinsSelectionBar(
            count: picked.length,
            onPrint: printing ? null : () => gestures.printSelection(picked),
            onDeliver: deliver && toDeliver.isNotEmpty
                ? () => gestures.deliver(toDeliver)
                : null,
            onCancelDelivery:
                deliver &&
                    bulletins.isNotEmpty &&
                    bulletins.every((b) => cancellable(b, day))
                ? () =>
                      gestures.cancelDelivery([for (final b in bulletins) b.id])
                : null,
            onClear: context.read<BulletinsViewCubit>().clearSelection,
          );
        },
      );
}
