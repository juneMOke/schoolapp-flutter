import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/programme_view.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/list/programmes_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Orga pédagogique ▸ Programmes : les programmes d'un niveau, puis l'un
/// d'eux. L'adresse retient le niveau, la tuile, le programme et l'ordre en
/// cours de changement.
class SchoolProgrammesPage extends StatefulWidget {
  const SchoolProgrammesPage({super.key});

  static const levelParam = 'niveau';
  static const viewParam = 'vue';
  static const programmeParam = 'programme';
  static const orderParam = 'ordre';

  @override
  State<SchoolProgrammesPage> createState() => _SchoolProgrammesPageState();
}

class _SchoolProgrammesPageState extends State<SchoolProgrammesPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<SchoolProgrammesCubit>().load());
  }

  static Map<String, String?> _params(SchoolProgrammesState state) => {
    SchoolProgrammesPage.levelParam: state.levelId,
    SchoolProgrammesPage.viewParam: state.view == ProgrammesView.all
        ? null
        : state.view.name,
    SchoolProgrammesPage.programmeParam: state.programmeId,
    SchoolProgrammesPage.orderParam: state.ordering ? '1' : null,
  };

  /// L'adresse a changé (Précédent, un lien). Un ordre changé et pas
  /// enregistré pose d'abord sa question ; refusée, l'adresse revient.
  Future<void> _onLocation(Map<String, String?> values) async {
    final cubit = context.read<SchoolProgrammesCubit>();
    if (cubit.state.ordering) {
      final leave = RouteExitGuard.mayLeave(context);
      final left = leave is bool ? leave : await leave;
      if (!mounted) return;
      if (!left) {
        final router = LocationQuery.ownedBy(context);
        if (router != null) LocationQuery.write(router, _params(cubit.state));
        return;
      }
    }
    cubit.follow(
      levelId: values[SchoolProgrammesPage.levelParam],
      view:
          ProgrammesView.values
              .where((v) => v.name == values[SchoolProgrammesPage.viewParam])
              .firstOrNull ??
          ProgrammesView.all,
      programmeId: values[SchoolProgrammesPage.programmeParam],
      ordering: values[SchoolProgrammesPage.orderParam] != null,
    );
  }

  /// Un cran en arrière : l'ordre, puis le programme.
  Future<void> _back() async {
    final cubit = context.read<SchoolProgrammesCubit>();
    if (!await RouteExitGuard.mayLeave(context) || !mounted) return;
    cubit.state.ordering ? cubit.order(on: false) : cubit.closeProgramme();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SchoolProgrammesCubit, SchoolProgrammesState>(
        builder: (context, state) {
          final cubit = context.read<SchoolProgrammesCubit>();
          return LocationParamsSync(
            current: _params(state),
            onLocation: (values) => unawaited(_onLocation(values)),
            child: ScreenBackScope(
              canPop: state.programmeId == null,
              onBack: _back,
              child: AppPageBackground(
                width: PageContentWidth.wide,
                child: PageActionShortcut(
                  action: PageAction.refresh,
                  // Relire effacerait un ordre en cours de changement.
                  isAllowed: () => !state.ordering,
                  onInvoke: () => unawaited(cubit.load()),
                  child: OnlineOnly(
                    builder: (context, online) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        if (!online && state.load == ProgrammesLoad.ready)
                          EteeloNotice.warning(
                            AppLocalizations.of(context)!.opgOffline,
                          ),
                        state.programmeId == null
                            ? ProgrammesListView(
                                state: state,
                                cubit: cubit,
                                online: online,
                              )
                            : ProgrammeView(
                                state: state,
                                cubit: cubit,
                                online: online,
                                onBack: () => unawaited(_back()),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
