import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_download_button.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_table.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Bulletins · Étape n » : le titre, le décompte, « Imprimer toute la
/// classe », puis le tableau — ou le squelette, le vide, l'erreur.
class BulletinsListSection extends StatelessWidget {
  const BulletinsListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<BulletinsCubit, BulletinsState>(
      buildWhen: (previous, current) =>
          previous.listStatus != current.listStatus ||
          previous.bulletins != current.bulletins ||
          previous.selectedId != current.selectedId ||
          previous.unites != current.unites ||
          previous.horsLigne != current.horsLigne ||
          previous.recueLe != current.recueLe,
      builder: (context, state) {
        final unite = state.selected;
        if (unite == null) return const SizedBox.shrink();
        final label = BulletinsFormat.unite(l10n, unite);
        final header = _header(context, l10n, state, label);
        if (state.listStatus == BulletinsStatus.ready &&
            state.bulletins.isNotEmpty) {
          // La liste et son en-tête sur une même carte, le tableau collé au
          // cadre (maquette).
          return DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.brCard,
              border: Border.all(color: AppColors.borderStrong),
              boxShadow: AppElevation.shadowCard,
            ),
            child: ClipRRect(
              borderRadius: AppRadius.brCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: header,
                  ),
                  BulletinsTable(bulletins: state.bulletins),
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpacing.md),
            _state(context, l10n, state, unite, label),
          ],
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    AppLocalizations l10n,
    BulletinsState state,
    String label,
  ) {
    final shown =
        state.listStatus == BulletinsStatus.ready && state.bulletins.isNotEmpty;
    final classes = state.bulletins.where((b) => b.classe).length;
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.bulletinsListTitle(label),
          style: AppTypography.bulletinsListTitle.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        if (shown)
          Text(
            l10n.bulletinsListSummary(
              classes,
              state.bulletins.length - classes,
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        if (shown) const BulletinsHeldLine(),
        if (shown && state.horsLigne)
          Text(
            l10n.bulletinsOfflineCopy(
              BulletinsFormat.dateTime(context, state.recueLe),
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.bulletinNextInk,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
    if (!shown) return titles;
    Widget buttons({required bool full}) {
      final print = BlocBuilder<BulletinPrintCubit, BulletinPrintState>(
        buildWhen: (previous, current) => previous.busy != current.busy,
        builder: (context, print) => EteeloButton.primary(
          label: l10n.bulletinsPrintClass,
          icon: Icons.print_outlined,
          fullWidth: full,
          isLoading: print.busy?.cible != null,
          onPressed: print.busy != null ? null : () => printWholeClass(context),
        ),
      );
      final download = BulletinsDownloadButton(fullWidth: full);
      if (full) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            print,
            const SizedBox(height: AppSpacing.sm),
            download,
          ],
        );
      }
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        alignment: WrapAlignment.end,
        children: [download, print],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Sur téléphone, les boutons passent sous le titre : à côté, ils
        // s'abrégeaient.
        if (constraints.maxWidth < AppBreakpoints.dataTableCardsMax) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titles,
              const SizedBox(height: AppSpacing.sm),
              buttons(full: true),
            ],
          );
        }
        return LeadingTrailingRow(
          gap: AppSpacing.md,
          leading: titles,
          trailing: buttons(full: false),
        );
      },
    );
  }

  Widget _state(
    BuildContext context,
    AppLocalizations l10n,
    BulletinsState state,
    BulletinUnite unite,
    String label,
  ) => switch (state.listStatus) {
    BulletinsStatus.idle || BulletinsStatus.loading => const EteeloListSkeleton(
      rowCount: AppDimensions.bulletinsSkeletonRows,
    ),
    BulletinsStatus.failure => ResultatsResultsErrorState(
      type: state.listErrorType,
      onRetry: context.read<BulletinsCubit>().reload,
      onReconnect: () =>
          context.read<AuthBloc>().add(const AuthLogoutRequested()),
      onContactAdmin: resultatsContactSupport,
    ),
    BulletinsStatus.ready => EteeloEmptyResult(
      medallionIcon: Icons.description_outlined,
      label: l10n.bulletinsEmptyTitle(label),
      description: _emptyLine(context, l10n, state, unite),
      fullWidthCard: true,
    ),
  };

  String _emptyLine(
    BuildContext context,
    AppLocalizations l10n,
    BulletinsState state,
    BulletinUnite unite,
  ) {
    final next = state.unites.prochaine;
    if (next != null && unite.numero > next.numero) {
      return l10n.bulletinsEmptyWaitPrevious(_kind(unite.etape));
    }
    return PermissionGate.allowsAccess(context, kBulletinsClotureAccess)
        ? l10n.bulletinsEmptyCanClose
        : l10n.bulletinsEmptyClerk;
  }
}

String _kind(bool etape) => etape ? 'stage' : 'period';

/// « Imprimer toute la classe » (bouton et Ctrl+P) : rien ne part tant que
/// la liste scellée n'est pas sous les yeux.
void printWholeClass(BuildContext context) {
  final state = context.read<BulletinsCubit>().state;
  final classroomId = state.classroomId;
  final unite = state.selected;
  if (classroomId == null ||
      unite == null ||
      state.listStatus != BulletinsStatus.ready ||
      state.bulletins.isEmpty) {
    return;
  }
  context.read<BulletinPrintCubit>().request(
    BulletinPrintRequest.classe(unite.cibleDe(classroomId)),
  );
}
