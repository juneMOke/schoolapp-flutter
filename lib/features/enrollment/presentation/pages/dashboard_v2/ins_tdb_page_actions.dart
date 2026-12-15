import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_list_filters.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_export.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes du tableau de bord qui sortent de l'écran : exports composés
/// par le serveur, et les modules voisins (Première inscription,
/// Réinscription).
abstract final class InsTdbPageActions {
  /// L'effectif par classe entier (§7).
  static void exportClasses(BuildContext context, CashReportFormat format) {
    final l10n = AppLocalizations.of(context)!;
    openInsTdbExport(
      context,
      title: l10n.insTdbClassesTitle,
      reference: l10n.insTdbClassesExportRef,
      format: format,
      loader: getIt<EnrollmentDashboardRepository>().classesExport,
    );
  }

  /// La liste « À relancer » à l'écran : statut et classe (§5).
  static void exportPending(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = context
        .read<EnrollmentReenrollmentCubit>()
        .state
        .pendingQuery;
    openInsTdbExport(
      context,
      title: l10n.insTdbRePendingTitle,
      reference: l10n.insTdbRePendingExportRef,
      format: CashReportFormat.xlsx,
      loader: (_) =>
          getIt<EnrollmentDirectoryRepository>().pendingReenrollmentXlsx(query),
    );
  }

  /// Première inscription ▸ Brouillons à terminer.
  static void openDrafts(BuildContext context) {
    EnrollmentListLaunch.maybe?.requestDossier(DossierFilter.drafts);
    _subMenu(
      context,
      MenuConstants.preInscriptionsId,
      AppLocalizations.of(context)!.subMenuPreRegistrations,
    );
  }

  /// Première inscription, depuis l'état vide.
  static void openFirstRegistration(BuildContext context) => _subMenu(
    context,
    MenuConstants.premiereInscriptionId,
    AppLocalizations.of(context)!.subMenuFirstRegistration,
  );

  /// Le module Réinscription.
  static void openReenrollment(BuildContext context) => _subMenu(
    context,
    MenuConstants.reInscriptionsId,
    AppLocalizations.of(context)!.subMenuReRegistrations,
  );

  static void _subMenu(BuildContext context, String id, String title) =>
      context.read<NavigationBloc>().add(
        SubMenuItemSelected(
          menuId: MenuConstants.inscriptionsMenuId,
          subMenuId: id,
          title: title,
        ),
      );
}
