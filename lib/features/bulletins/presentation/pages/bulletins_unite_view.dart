import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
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
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture/bulletins_cloture_outcome.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture/bulletins_cloture_progress.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/document/bulletins_document_view.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_list_panel.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_panel.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_sealed_panel.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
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

  /// La page d'un bulletin, à la place de la case.
  static Widget document({
    required BulletinUnite unite,
    required String classe,
    required String? niveau,
    required List<BulletinRow> rows,
    required BulletinRow row,
    required BulletinsGestures gestures,
    required BulletinsRights rights,
    required bool printing,
    required DateTime today,
  }) => BlocBuilder<BulletinsRemiseCubit, BulletinsRemiseState>(
    buildWhen: (p, c) => p.busy != c.busy,
    builder: (context, remise) {
      final bulletin = row.bulletin;
      return BulletinsDocumentView(
        key: ValueKey(row.key),
        classe: classe,
        niveau: niveau,
        rows: rows,
        row: row,
        onBack: gestures.closeRow,
        onGo: gestures.openRow,
        onPrint: () => gestures.printRow(row),
        printing: printing,
        delivering: remise.busy != null,
        onDeliver: rights.deliver && bulletin != null && deliverable(bulletin)
            ? () => gestures.deliver([bulletin.id])
            : null,
        onCancelDelivery:
            rights.deliver && bulletin != null && cancellable(bulletin, today)
            ? () => gestures.cancelDelivery([bulletin.id])
            : null,
        onRetry: () => gestures.retryDocument(row),
      );
    },
  );

  BulletinsListPhase get _phase {
    if (unite.etat == BulletinUniteEtat.scellee) {
      return switch (state.listStatus) {
        BulletinsStatus.failure => BulletinsListPhase.error,
        BulletinsStatus.ready => BulletinsListPhase.ready,
        _ => BulletinsListPhase.loading,
      };
    }
    if (cible.results != null) return BulletinsListPhase.ready;
    return cible.resultsStatus == BulletinsCibleStatus.failure
        ? BulletinsListPhase.error
        : BulletinsListPhase.loading;
  }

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

  @override
  Widget build(BuildContext context) {
    final next = unites.prochaine;
    final scellee = unite.etat == BulletinUniteEtat.scellee;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<ClotureCubit, ClotureState>(
          builder: (context, cloture) {
            final Widget? band = cloture.busy
                ? BulletinsClotureProgress(state: cloture)
                : cloture.status == ClotureStatus.done ||
                      cloture.status == ClotureStatus.failure
                ? BulletinsClotureOutcome(state: cloture, unites: unites)
                : null;
            if (band == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingM),
              child: band,
            );
          },
        ),
        if (scellee)
          BulletinsSealedPanel(unite: unite, bulletins: state.bulletins)
        else
          BlocBuilder<ClotureCubit, ClotureState>(
            buildWhen: (p, c) => p.busy != c.busy,
            builder: (context, cloture) => BulletinsPrepPanel(
              unite: unite,
              preparation: cible.preparation,
              loading: cible.prepStatus == BulletinsCibleStatus.loading,
              blockedBy: next != null && next.id != unite.id ? next : null,
              // Pendant la clôture, le bouton reste et tourne.
              sealing: cloture.busy && rights.seal && next?.id == unite.id,
              onSeal: rights.seal && next?.id == unite.id && !cloture.busy
                  ? gestures.seal
                  : null,
              error: cible.prepStatus == BulletinsCibleStatus.failure
                  ? ResultatsResultsErrorState(
                      type: cible.prepError,
                      onRetry: context.read<BulletinsCibleCubit>().reload,
                      onReconnect: () => context.read<AuthBloc>().add(
                        const AuthLogoutRequested(),
                      ),
                      onContactAdmin: resultatsContactSupport,
                    )
                  : null,
              onGoToNext: () {
                if (next != null) gestures.select(next.id);
              },
              onOpenEntry: rights.enter ? gestures.openEntry : null,
            ),
          ),
        const SizedBox(height: AppDimensions.spacingM),
        if (scellee && state.horsLigne && state.recueLe != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
            child: Text(
              AppLocalizations.of(
                context,
              )!.bulletinsOfflineCopy(BulletinsFormat.day(state.recueLe)),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        BlocBuilder<BulletinsViewCubit, BulletinsViewState>(
          builder: (context, view) =>
              BlocBuilder<BulletinsRemiseCubit, BulletinsRemiseState>(
                buildWhen: (p, c) => p.busy != c.busy,
                builder: (context, remise) {
                  final view0 = context.read<BulletinsViewCubit>();
                  final picked = BulletinsListPanel.selectedBulletins(
                    rows,
                    view.selected,
                  );
                  final toDeliver = [
                    for (final b in picked)
                      if (deliverable(b)) b.id,
                  ];
                  final canCancel =
                      picked.isNotEmpty &&
                      picked.every((b) => cancellable(b, today(cible)));
                  return BulletinsListPanel(
                    unite: unite,
                    rows: rows,
                    phase: _phase,
                    error: _error(context),
                    filter: view.filter,
                    selected: view.selected,
                    seuil: cible.results?.entete.seuil,
                    onFilter: view0.filter,
                    onToggle: view0.toggle,
                    onToggleAll: view0.toggleAll,
                    onOpen: gestures.openRow,
                    onClearSelection: view0.clearSelection,
                    onPrintSelection: printing
                        ? null
                        : () => gestures.printSelection([
                            for (final r in rows)
                              if (view.selected.contains(r.key)) r,
                          ]),
                    onDeliver: rights.deliver && scellee && toDeliver.isNotEmpty
                        ? () => gestures.deliver(toDeliver)
                        : null,
                    onCancelDelivery: rights.deliver && scellee && canCancel
                        ? () => gestures.cancelDelivery([
                            for (final b in picked) b.id,
                          ])
                        : null,
                    printing: printing,
                    delivering: remise.busy != null,
                    replayKey: (state.classroomId, unite.id),
                  );
                },
              ),
        ),
      ],
    );
  }
}
