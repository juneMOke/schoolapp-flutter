import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Ce que tout l'écran partage : l'année, le jour réel et les droits du
/// compte. Passé en paramètre, il suit dans les fenêtres.
class ListsEnv {
  final String academicYearId;
  final String yearName;

  /// Le jour des âges et du pied des documents.
  final DateTime today;

  /// Naissance, parent et téléphone : à qui lit les inscriptions.
  final bool personal;

  /// L'enseignant ne voit que ses classes.
  final bool ownClassesOnly;
  final bool canSetTeacher;

  /// Couture de test : la page PDF se dessine par un canal de plateforme.
  final Widget Function(CashReportFile file)? pdfPreviewBuilder;

  const ListsEnv({
    required this.academicYearId,
    required this.yearName,
    required this.today,
    required this.personal,
    required this.ownClassesOnly,
    required this.canSetTeacher,
    this.pdfPreviewBuilder,
  });

  static ({bool personal, bool ownClassesOnly, bool canSetTeacher}) rightsOf(
    BuildContext context,
  ) {
    final personal = PermissionGate.allows(context, const [
      Perm.enrollmentRead,
    ]);
    return (
      personal: personal,
      ownClassesOnly:
          !personal &&
          PermissionGate.allows(context, const [Perm.academicsGradeWrite]),
      canSetTeacher: PermissionGate.allowsAccess(
        context,
        kHomeroomTeacherWriteAccess,
      ),
    );
  }

  static bool isOffline(BuildContext context) =>
      context.read<SyncStatusCubit?>()?.state.status == SyncStatus.offline;

  static bool watchOffline(BuildContext context) =>
      context.watch<SyncStatusCubit?>()?.state.status == SyncStatus.offline;

  /// La disposition étroite de la maquette (moins de 760).
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
}
