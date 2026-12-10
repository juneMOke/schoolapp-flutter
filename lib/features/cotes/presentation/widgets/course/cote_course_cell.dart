import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';

/// Le mouvement autour d'une case de la saisie par cours (§4.7) : elle
/// tremble une fois quand la note passe hors barème, et une coche verte
/// saute sur elle 2 secondes quand on la quitte avec une note retenue (S10).
class CoteCourseCell extends StatefulWidget {
  final String studentId;
  final String coursId;
  final String columnId;
  final Widget child;

  const CoteCourseCell({
    super.key,
    required this.studentId,
    required this.coursId,
    required this.columnId,
    required this.child,
  });

  @override
  State<CoteCourseCell> createState() => _CoteCourseCellState();
}

class _CoteCourseCellState extends State<CoteCourseCell> {
  int _shakes = 0;
  bool _saved = false;
  double? _valueOnFocus;
  Timer? _timer;

  CoteCell? _cell(CoteSaisieState state) => state is CoteSaisieReady
      ? state.cells.cell(widget.studentId, widget.coursId, widget.columnId)
      : null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _focusChanged(bool focused) {
    final cell = _cell(context.read<CoteSaisieBloc>().state);
    if (focused) {
      _valueOnFocus = cell?.countedValue;
      return;
    }
    final value = cell?.countedValue;
    if (value == null || value == _valueOnFocus) return;
    _timer?.cancel();
    setState(() => _saved = true);
    _timer = Timer(AppMotion.changedCellHighlight, () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<CoteSaisieBloc, CoteSaisieState>(
        listenWhen: (previous, current) =>
            !(_cell(previous)?.isInvalid ?? false) &&
            (_cell(current)?.isInvalid ?? false),
        listener: (context, _) => setState(() => _shakes++),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: _focusChanged,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ResultsShake(trigger: _shakes, child: widget.child),
              if (_saved)
                const PositionedDirectional(
                  top: -AppDimensions.coteSavedCheckOffset,
                  end: -AppDimensions.coteSavedCheckOffset,
                  child: ExcludeSemantics(
                    child: ResultsPop(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: AppDimensions.coteSavedCheck,
                          color: AppColors.vertSavane,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
