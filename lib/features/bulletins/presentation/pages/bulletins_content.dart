import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_picker_layout.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_unite_view.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/header/bulletins_band.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La classe choisie : son bandeau (titre, listes, étapes), puis la case
/// choisie ([BulletinsUniteView]) ; ou l'attente, l'erreur, l'absence de
/// classe.
class BulletinsContent extends StatelessWidget {
  final BulletinsState state;
  final ClassroomOfflineState rooms;
  final ResultsScopeCatalog catalog;
  final List<Widget> pickers;
  final BulletinsGestures gestures;
  final BulletinsRights rights;
  final bool printing;
  final ValueChanged<List<BulletinRow>> onRows;

  const BulletinsContent({
    super.key,
    required this.state,
    required this.rooms,
    required this.catalog,
    required this.pickers,
    required this.gestures,
    required this.rights,
    required this.printing,
    required this.onRows,
  });

  Widget _pickersOnly(Widget below) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        decoration: ResultsPanel.decoration(
          radius: AppDimensions.rtbBannerRadius,
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingM),
        child: ResultsPickerRow(pickers: pickers),
      ),
      const SizedBox(height: AppDimensions.spacingM),
      below,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classroomId = state.classroomId;
    if (classroomId == null) {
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
    if (state.status == BulletinsStatus.failure) {
      return _pickersOnly(
        ResultatsResultsErrorState(
          type: state.errorType,
          incidentCode: state.incidentCode,
          onRetry: context.read<BulletinsCubit>().reload,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onContactAdmin: resultatsContactSupport,
        ),
      );
    }
    if (state.status != BulletinsStatus.ready) {
      return _pickersOnly(const ResultsDashboardSkeleton());
    }
    final unite = state.selected;
    final path = catalog.pathOfClassroom(classroomId);
    final classe =
        catalog.classrooms
            .where((c) => c.id == classroomId)
            .firstOrNull
            ?.label ??
        '';
    final niveau = catalog.levels
        .where((l) => l.id == path.levelId)
        .firstOrNull
        ?.label;
    return BlocBuilder<BulletinsCibleCubit, BulletinsCibleState>(
      builder: (context, cible) {
        final rows = unite == null
            ? const <BulletinRow>[]
            : unite.etat == BulletinUniteEtat.scellee
            ? BulletinsRows.scelles(state.bulletins, cible.results)
            : BulletinsRows.provisoires(cible.results, cible.preparation);
        WidgetsBinding.instance.addPostFrameCallback((_) => onRows(rows));
        final effectif =
            cible.results?.entete.effectif ??
            (rows.isEmpty ? null : rows.length);
        final open = rows
            .where((r) => r.key == gestures.openRowKey)
            .firstOrNull;
        if (unite != null && open != null) {
          return BulletinsUniteView.document(
            unite: unite,
            classe: classe,
            niveau: niveau,
            rows: rows,
            row: open,
            gestures: gestures,
            rights: rights,
            printing: printing,
            today: BulletinsUniteView.today(cible),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocBuilder<ClotureCubit, ClotureState>(
              buildWhen: (p, c) => p.busy != c.busy,
              builder: (context, cloture) => BulletinsBand(
                classe: classe,
                niveau: niveau,
                effectif: effectif ?? 0,
                scopePickers: pickers,
                unites: state.unites,
                selected: unite,
                onSelect: gestures.select,
                printing: printing,
                onPrint: unite == null || rows.isEmpty || cloture.busy
                    ? null
                    : gestures.printClass,
              ),
            ),
            if (unite == null) ...[
              const SizedBox(height: AppDimensions.spacingM),
              EteeloEmptyResult(
                medallionIcon: Icons.event_busy_outlined,
                label: l10n.bulletinsNoUnitsTitle,
                description: l10n.bulletinsNoUnitsDescription,
                fullWidthCard: true,
              ),
            ] else ...[
              const SizedBox(height: AppDimensions.spacingM),
              BulletinsUniteView(
                unite: unite,
                unites: state.unites,
                state: state,
                cible: cible,
                rows: rows,
                gestures: gestures,
                rights: rights,
                printing: printing,
              ),
            ],
          ],
        );
      },
    );
  }
}
