import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_content.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_pickers.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de la page, que le corps et ses panneaux déclenchent.
abstract interface class BulletinsGestures {
  String? get openRowKey;
  void classroom(String id);
  void select(String unitId);
  Future<void> seal();
  void openEntry();
  void printClass();
  void printSelection(List<BulletinRow> rows);
  void printRow(BulletinRow row);
  void deliver(List<String> bulletinIds);
  void cancelDelivery(List<String> bulletinIds);
  void openRow(BulletinRow row);
  void closeRow();
  void retryDocument(BulletinRow row);
}

/// Ce que l'écran a le droit de faire.
typedef BulletinsRights = ({bool seal, bool deliver, bool enter});

/// L'en-tête de la page, puis la classe choisie ([BulletinsContent]).
/// Choisit la première classe quand l'adresse n'en donne pas.
class BulletinsBody extends StatefulWidget {
  final BulletinsGestures gestures;

  /// Les lignes de la liste, à chaque changement : la page y retrouve le
  /// bulletin ouvert à l'adresse.
  final ValueChanged<List<BulletinRow>> onRows;

  const BulletinsBody({
    super.key,
    required this.gestures,
    required this.onRows,
  });

  /// Le nom de la classe, tel que la liste Classe l'affiche.
  static String classLabel(BuildContext context, String classroomId) {
    final year = context.read<AcademicYearContextBloc>().state.context;
    final rooms = context.read<ClassroomOfflineBloc>().state.classrooms;
    final catalog = ResultsScopeCatalog.of(year, rooms);
    return catalog.classrooms
            .where((c) => c.id == classroomId)
            .firstOrNull
            ?.label ??
        '';
  }

  @override
  State<BulletinsBody> createState() => _BulletinsBodyState();
}

class _BulletinsBodyState extends State<BulletinsBody> {
  bool _defaulted = false;

  void _defaultClassroom(ResultsScopeCatalog catalog) {
    if (_defaulted || catalog.classrooms.isEmpty) return;
    if (context.read<BulletinsCubit>().state.classroomId != null) return;
    _defaulted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<BulletinsCubit>().state.classroomId != null) return;
      widget.gestures.classroom(catalog.classrooms.first.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rights = (
      seal: PermissionGate.allowsAccess(context, kBulletinsClotureAccess),
      deliver: PermissionGate.allowsAccess(context, kBulletinsRemiseAccess),
      enter: PermissionGate.allowsAccess(
        context,
        const ModuleAccess([Perm.academicsGradeEnter]),
      ),
    );
    return AppPageBackground(
      width: PageContentWidth.wide,
      scrollable: true,
      child: BlocBuilder<ClassroomOfflineBloc, ClassroomOfflineState>(
        buildWhen: (p, c) =>
            p.classrooms != c.classrooms ||
            p.classroomsStatus != c.classroomsStatus,
        builder: (context, rooms) {
          final year = context.watch<AcademicYearContextBloc>().state.context;
          final catalog = ResultsScopeCatalog.of(year, rooms.classrooms);
          _defaultClassroom(catalog);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<BulletinsCibleCubit, BulletinsCibleState>(
                buildWhen: (p, c) =>
                    p.results?.entete.aujourdhui !=
                    c.results?.entete.aujourdhui,
                builder: (context, cible) {
                  final today = DateTime.tryParse(
                    cible.results?.entete.aujourdhui ?? '',
                  );
                  return EteeloPageHeader(
                    eyebrow: l10n.bulletinsEyebrow,
                    title: l10n.bulletinsTitle,
                    subtitle: year == null
                        ? l10n.bulletinsPageSubtitleNoYear
                        : today == null
                        ? l10n.bulletinsPageSubtitleNoDay(
                            year.academicYear.name,
                          )
                        : l10n.bulletinsPageSubtitle(
                            year.academicYear.name,
                            MaterialLocalizations.of(
                              context,
                            ).formatFullDate(today),
                          ),
                  );
                },
              ),
              const SizedBox(height: AppDimensions.spacingL),
              BlocBuilder<BulletinsCubit, BulletinsState>(
                builder: (context, state) => BulletinsContent(
                  state: state,
                  rooms: rooms,
                  catalog: catalog,
                  pickers: ClassResultsScopePickers.of(
                    context,
                    catalog: catalog,
                    classroomId: state.classroomId,
                    onClassroom: widget.gestures.classroom,
                  ),
                  gestures: widget.gestures,
                  rights: rights,
                  printing: context.select<BulletinPrintCubit, bool>(
                    (c) => c.state.busy != null,
                  ),
                  onRows: widget.onRows,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXL),
            ],
          );
        },
      ),
    );
  }
}
