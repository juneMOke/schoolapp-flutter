import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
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

  /// Pose la question de [address]. Sans année ou sans classe, rien ne part :
  /// la page choisira sa classe quand les listes seront là.
  static Future<void> ask(BuildContext context, PalmaresPageAddress address) {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year == null) return Future.value();
    context.read<PalmaresViewCubit>().apply(address);
    final room = address.classroomId;
    if (room == null) return Future.value();
    final sheet = context.read<PalmaresSheetCubit>();
    final student = address.studentId;
    if (student == null) {
      sheet.clear();
    } else {
      unawaited(
        sheet.open((
          classroomId: room,
          studentId: student,
          cibleKey: address.cibleKey,
        )),
      );
    }
    return context.read<PalmaresProclamationCubit>().ensure(
      year,
      ResultsQuestion(
        cibleKey: address.cibleKey,
        scope: ResultsScope.classroom,
        scopeId: room,
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<PalmaresProclamationCubit, PalmaresProclamationState>(
    buildWhen: (p, c) =>
        p.classroomId != c.classroomId ||
        p.shownCible != c.shownCible ||
        p.corrected != c.corrected,
    builder: (context, page) =>
        BlocBuilder<PalmaresSheetCubit, PalmaresSheetState>(
          buildWhen: (p, c) => p.question != c.question,
          builder: (context, sheet) =>
              BlocBuilder<PalmaresViewCubit, PalmaresViewState>(
                builder: (context, view) => LocationParamsSync(
                  current: PalmaresPageAddress(
                    classroomId: page.classroomId,
                    cibleKey: page.shownCible,
                    tab: view.tab,
                    prizes: view.prizes,
                    // Le lauréat d'une autre classe ne se retrouverait
                    // pas dans celle de la page : l'adresse le tait.
                    studentId: sheet.question?.classroomId == page.classroomId
                        ? sheet.question?.studentId
                        : null,
                  ).toParams(),
                  quietKeys: page.corrected || page.question.cibleKey == null
                      ? const {
                          PalmaresPageAddress.classParam,
                          PalmaresPageAddress.cibleParam,
                          PalmaresPageAddress.scopeParam,
                          PalmaresPageAddress.scopeIdParam,
                        }
                      : const {
                          PalmaresPageAddress.scopeParam,
                          PalmaresPageAddress.scopeIdParam,
                        },
                  onLocation: (values) => unawaited(
                    ask(context, PalmaresPageAddress.fromParams(values)),
                  ),
                  child: child,
                ),
              ),
        ),
  );
}
