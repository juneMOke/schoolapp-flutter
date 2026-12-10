import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';

/// Tient l'adresse et la page d'accord, dans les deux sens : un geste écrit
/// l'adresse, Précédent ou F5 repose la question. Une cible corrigée par le
/// serveur s'écrit sans entrée d'historique.
class PalmaresLocation extends StatelessWidget {
  final Widget child;

  const PalmaresLocation({super.key, required this.child});

  /// L'adresse à l'ouverture ; le défaut sans routeur (tests).
  static PalmaresPageAddress opening(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    if (router == null) return const PalmaresPageAddress();
    return PalmaresPageAddress.fromParams({
      for (final key in PalmaresPageAddress.keys)
        key: LocationQuery.read(router, key),
    });
  }

  /// Pose la question de [address] ; sans année connue, rien ne part.
  static Future<void> ask(BuildContext context, PalmaresPageAddress address) {
    context.read<PalmaresViewCubit>().apply(address);
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year == null) return Future.value();
    return context.read<PalmaresProclamationCubit>().ensure(
      year,
      address.question,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PalmaresProclamationCubit, PalmaresProclamationState>(
        buildWhen: (p, c) =>
            p.question != c.question || p.corrected != c.corrected,
        builder: (context, page) =>
            BlocBuilder<PalmaresViewCubit, PalmaresViewState>(
              builder: (context, view) => LocationParamsSync(
                current: PalmaresPageAddress(
                  question: page.question,
                  tab: view.tab,
                  gridClassroomId: view.gridClassroomId,
                ).toParams(),
                quietKeys: page.corrected
                    ? const {
                        PalmaresPageAddress.cibleParam,
                        PalmaresPageAddress.scopeParam,
                        PalmaresPageAddress.scopeIdParam,
                      }
                    : const {PalmaresPageAddress.legacyClassParam},
                onLocation: (values) =>
                    ask(context, PalmaresPageAddress.fromParams(values)),
                child: child,
              ),
            ),
      );
}
