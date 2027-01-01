import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';

/// Se reconstruit quand les chiffres de cet élève bougent, jamais pour un autre.
class CoteStudentBuilder extends StatelessWidget {
  final String studentId;
  final Widget Function(BuildContext, CoteSaisieReady) builder;

  const CoteStudentBuilder({
    super.key,
    required this.studentId,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
      buildWhen: (previous, current) =>
          current is CoteSaisieReady &&
          (previous is! CoteSaisieReady ||
              previous.calcs[studentId] != current.calcs[studentId]),
      builder: (context, state) => state is CoteSaisieReady
          ? builder(context, state)
          : const SizedBox.shrink(),
    );
  }
}

/// Le filet droit d'une colonne de notes : plus marqué à la fin d'un groupe.
Border coteColumnEdge(CoteColumn column, CoteGridContext grid) {
  final index = grid.columns.indexOf(column);
  final last = index == grid.columns.length - 1;
  final endsGroup =
      last || grid.columns[index + 1].periodeId != column.periodeId;
  return Border(
    right: BorderSide(
      color: endsGroup ? AppColors.borderStrong : AppColors.border,
    ),
  );
}

/// Dans une bande ou un pied, le même filet ; rien après la dernière colonne
/// d'une bande, qui se lit d'un trait jusqu'au total.
Border? coteBandEdge(CoteColumn column, CoteGridContext grid) =>
    column == grid.columns.last ? null : coteColumnEdge(column, grid);

/// Les chiffres d'une bande et des pieds.
TextStyle coteFigureStyle(Color ink, {FontWeight weight = FontWeight.w600}) =>
    AppTypography.coteGridFigure.copyWith(color: ink, fontWeight: weight);

/// Le style de la ligne sombre du total.
TextStyle coteDarkRowStyle() =>
    coteFigureStyle(AppColors.textOnDark, weight: FontWeight.w700);
