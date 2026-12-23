import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_head.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_body.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_footer.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';

/// La fiche d'un élève (R10), en fenêtre — une feuille du bas au téléphone.
/// ‹ › et ← → suivent l'ordre de la liste affichée ; l'adresse garde
/// l'élève, et la vider ferme la fenêtre.
class ClassSheetDialog extends StatefulWidget {
  const ClassSheetDialog({super.key});

  static Future<void> show(BuildContext context) {
    final results = context.read<ClassResultsCubit>();
    final view = context.read<ClassResultsViewCubit>();
    final sheet = context.read<ClassResultsSheetCubit>();
    final documents = context.read<ClassResultsDocumentsCubit>();
    return etShowPopin<void>(
      context,
      (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: results),
          BlocProvider.value(value: view),
          BlocProvider.value(value: sheet),
          BlocProvider.value(value: documents),
        ],
        child: const ResultsBoardText(child: ClassSheetDialog()),
      ),
      blurred: true,
      overShell: true,
    );
  }

  @override
  State<ClassSheetDialog> createState() => _ClassSheetDialogState();
}

class _ClassSheetDialogState extends State<ClassSheetDialog> {
  /// Le sens du dernier passage : l'en-tête glisse de ce côté.
  bool _back = false;
  bool _moved = false;

  void _go(List<String> order, int index, int step) {
    final next = index + step;
    if (index < 0 || next < 0 || next >= order.length) return;
    final cubit = context.read<ClassResultsSheetCubit>();
    final question = cubit.state.question;
    if (question == null) return;
    setState(() {
      _back = step < 0;
      _moved = true;
    });
    unawaited(
      cubit.load((
        classroomId: question.classroomId,
        studentId: order[next],
        cibleKey: context.read<ClassResultsCubit>().state.shownCible,
      )),
    );
  }

  /// L'adresse n'a plus d'élève. Fermée à la main, la fenêtre s'en va déjà :
  /// la refermer emporterait la page. Un document ouvert par-dessus part avec.
  void _close(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context)
      ..popUntil((r) => r == route)
      ..pop();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ClassResultsSheetCubit, ClassResultsSheetState>(
        listenWhen: (p, c) => p.question != null && c.question == null,
        listener: (context, _) => _close(context),
        child: BlocBuilder<ClassResultsSheetCubit, ClassResultsSheetState>(
          // Vidée, la fiche garde son contenu le temps de se fermer.
          buildWhen: (_, c) => c.question != null,
          builder: _sheet,
        ),
      );

  Widget _sheet(BuildContext context, ClassResultsSheetState state) {
    final page = context.watch<ClassResultsCubit>().state.results;
    final filters = context.watch<ClassResultsViewCubit>().state;
    final id = state.question?.studentId;
    var order = page == null
        ? const <String>[]
        : [for (final s in filters.apply(page)) s.studentId];
    // Un élève que le filtre cache (« Retrouver », adresse) : toute la classe.
    if (page != null && id != null && !order.contains(id)) {
      order = [for (final s in page.eleves) s.studentId];
    }
    final index = id == null ? -1 : order.indexOf(id);
    final row = page?.eleves.where((s) => s.studentId == id).firstOrNull;
    final loaded = state.sheet;
    // La fiche d'un autre élève reste affichée pendant le chargement du
    // suivant : elle ne passe jamais sous son nom.
    final sheet = loaded?.eleve.identite.studentId == id ? loaded : null;
    final size = MediaQuery.sizeOf(context);
    final bottom = size.width < AppBreakpoints.detailCompactMax;
    const corner = Radius.circular(AppDimensions.rdDialogRadius);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(order, index, -1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(order, index, 1),
      },
      child: Focus(
        autofocus: true,
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: bottom ? Alignment.bottomCenter : Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: bottom
                    ? double.infinity
                    : AppDimensions.rcvSheetWidth,
                maxHeight: size.height - AppDimensions.rdDialogMargin,
              ),
              child: Material(
                color: AppColors.rdSheet,
                clipBehavior: Clip.antiAlias,
                borderRadius: bottom
                    ? const BorderRadius.vertical(top: corner)
                    : const BorderRadius.all(corner),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClassSheetHead(
                      header: page?.entete ?? sheet?.entete,
                      student: row,
                      sheet: sheet,
                      index: index,
                      count: order.length,
                      back: _back,
                      moved: _moved,
                      onPrevious: index > 0
                          ? () => _go(order, index, -1)
                          : null,
                      onNext: index >= 0 && index < order.length - 1
                          ? () => _go(order, index, 1)
                          : null,
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        key: ValueKey(id),
                        padding: EdgeInsets.all(
                          bottom ? AppSpacing.md : AppDimensions.rdTabPad,
                        ),
                        child: _content(context, state, sheet),
                      ),
                    ),
                    if (sheet != null) ClassSheetFooter(sheet: sheet),
                    SizedBox(height: MediaQuery.paddingOf(context).bottom),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ClassResultsSheetState state,
    ClassResultsSheet? sheet,
  ) {
    if (sheet != null) return ClassSheetBody(sheet: sheet);
    if (state.failure case final failure?) {
      return ClassResultsErrorState(
        failure: failure,
        sheet: true,
        onRetry: () =>
            unawaited(context.read<ClassResultsSheetCubit>().retry()),
      );
    }
    return const EteeloBarRowsSkeleton(rows: 5);
  }
}
