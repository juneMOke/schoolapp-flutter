import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_unite_view.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/banner/bulletins_hero.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/document/bulletins_document_head.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/document/bulletins_document_view.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La classe choisie : son bandeau, puis la case choisie
/// ([BulletinsUniteView]) ou la page d'un bulletin ; ou l'attente, l'erreur,
/// l'absence de classe.
class BulletinsContent extends StatelessWidget {
  final BulletinsState state;
  final ClassroomOfflineState rooms;
  final ResultsScopeCatalog catalog;
  final BulletinsGestures gestures;
  final BulletinsRights rights;
  final bool printing;
  final ValueChanged<List<BulletinRow>> onRows;

  const BulletinsContent({
    super.key,
    required this.state,
    required this.rooms,
    required this.catalog,
    required this.gestures,
    required this.rights,
    required this.printing,
    required this.onRows,
  });

  @override
  Widget build(BuildContext context) {
    final classroomId = state.classroomId;
    if (classroomId == null) return _noClass(context);
    return BlocBuilder<BulletinsCibleCubit, BulletinsCibleState>(
      builder: (context, cible) {
        final unite = state.selected;
        final rows = state.status == BulletinsStatus.ready
            ? BulletinsRows.of(state, cible)
            : const <BulletinRow>[];
        WidgetsBinding.instance.addPostFrameCallback((_) => onRows(rows));
        final open = rows
            .where((r) => r.key == gestures.openRowKey)
            .firstOrNull;
        if (unite != null && open != null) {
          return _document(context, unite, rows, open, cible);
        }
        return ResultsBoardText(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<ClotureCubit, ClotureState>(
                buildWhen: (p, c) => p.busy != c.busy,
                builder: (context, cloture) => BulletinsHero(
                  catalog: catalog,
                  classroomId: classroomId,
                  onClassroom: gestures.classroom,
                  state: state,
                  cible: cible,
                  effectif:
                      cible.results?.entete.effectif ??
                      (rows.isEmpty ? null : rows.length),
                  onSelect: gestures.select,
                  onPrint: rows.isEmpty || cloture.busy || printing
                      ? null
                      : gestures.printClass,
                ),
              ),
              const SizedBox(height: AppDimensions.rdTabPad),
              _below(context, classroomId, unite, cible, rows),
            ],
          ),
        );
      },
    );
  }

  String _classe(String classroomId) =>
      catalog.classrooms.where((c) => c.id == classroomId).firstOrNull?.label ??
      '';

  Widget _below(
    BuildContext context,
    String classroomId,
    BulletinUnite? unite,
    BulletinsCibleState cible,
    List<BulletinRow> rows,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (state.status == BulletinsStatus.failure) {
      return ResultatsResultsErrorState(
        type: state.errorType,
        incidentCode: state.incidentCode,
        onRetry: context.read<BulletinsCubit>().reload,
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
        onContactAdmin: resultatsContactSupport,
      );
    }
    if (state.status != BulletinsStatus.ready) {
      return const ResultsBoardCard(child: EteeloBarRowsSkeleton(rows: 6));
    }
    if (unite == null) {
      return EteeloEmptyResult(
        medallionIcon: Icons.event_busy_outlined,
        label: l10n.bulletinsNoUnitsTitle,
        description: l10n.bulletinsNoUnitsDescription,
        fullWidthCard: true,
      );
    }
    return BulletinsUniteView(
      unite: unite,
      unites: state.unites,
      state: state,
      cible: cible,
      rows: rows,
      gestures: gestures,
      rights: rights,
      printing: printing,
      classe: _classe(classroomId),
    );
  }

  /// La page d'un bulletin, à la place du bandeau et de la liste.
  Widget _document(
    BuildContext context,
    BulletinUnite unite,
    List<BulletinRow> rows,
    BulletinRow row,
    BulletinsCibleState cible,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final classroomId = state.classroomId!;
    final levelId = catalog.pathOfClassroom(classroomId).levelId;
    return BlocBuilder<BulletinsRemiseCubit, BulletinsRemiseState>(
      buildWhen: (p, c) => p.busy != c.busy,
      builder: (context, remise) {
        final b = row.bulletin;
        final can = rights.deliver && remise.busy == null && b != null;
        return BulletinsDocumentView(
          key: ValueKey(row.key),
          row: row,
          onRetry: () => gestures.retryDocument(row),
          head: BulletinsDocumentHead(
            classe: _classe(classroomId),
            niveau: catalog.levels
                .where((l) => l.id == levelId)
                .firstOrNull
                ?.label,
            etape: BulletinsFormat.unite(l10n, unite),
            rows: rows,
            row: row,
            onBack: gestures.closeRow,
            onGo: gestures.openRow,
            onPrint: printing ? null : () => gestures.printRow(row),
            onDeliver: can && BulletinsUniteView.deliverable(b)
                ? () => gestures.deliver([b.id])
                : null,
            onCancelDelivery:
                can &&
                    BulletinsUniteView.cancellable(
                      b,
                      BulletinsUniteView.today(cible),
                    )
                ? () => gestures.cancelDelivery([b.id])
                : null,
          ),
        );
      },
    );
  }

  Widget _noClass(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (rooms.classroomsStatus == ClassroomStatus.failure) {
      return ResultatsResultsErrorState(
        type: ResultatsErrorType.storage,
        onRetry: () {
          final year = context
              .read<AcademicYearContextBloc>()
              .state
              .context
              ?.academicYear
              .id;
          if (year == null) return;
          context.read<ClassroomOfflineBloc>().add(
            OfflineClassroomsRequested(academicYearId: year),
          );
        },
      );
    }
    if (rooms.classroomsStatus == ClassroomStatus.success &&
        catalog.classrooms.isEmpty) {
      return EteeloEmptyResult(
        medallionIcon: Icons.class_outlined,
        label: l10n.rclChooseClassTitle,
        description: l10n.rclChooseClassMessage,
        fullWidthCard: true,
      );
    }
    return const ResultsDashboardSkeleton();
  }
}
