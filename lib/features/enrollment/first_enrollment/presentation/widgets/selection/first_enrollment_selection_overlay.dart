import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/selection/first_enrollment_selection_bar.dart';

/// La barre de la sélection, collée en haut de la page tant qu'un élève est
/// coché : elle flotte au-dessus de la liste qui défile, aux marges de la
/// page (img36), et monte en glissant (§6, coupé si le système réduit les
/// animations).
class FirstEnrollmentSelectionOverlay extends StatelessWidget {
  final Widget child;
  final FirstEnrollmentSelectionBar Function(List<FirstEnrollmentRow> rows) bar;

  const FirstEnrollmentSelectionOverlay({
    super.key,
    required this.child,
    required this.bar,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < AppBreakpoints.phoneNarrowMax
        ? AppDimensions.spacingM
        : AppDimensions.spacingL;
    final motion = resultsMotion(context);
    return Stack(
      children: [
        child,
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppDimensions.spacingS,
          left: gutter,
          right: gutter,
          child: ContentMaxWidth(
            maxWidth: PageContentWidth.wide.maxWidthIn(context),
            child:
                BlocSelector<
                  FirstEnrollmentSelectionCubit,
                  Map<String, FirstEnrollmentRow>,
                  List<FirstEnrollmentRow>
                >(
                  selector: (s) => s.values.toList(),
                  builder: (context, rows) => AnimatedSwitcher(
                    duration: motion ? AppMotion.standard : Duration.zero,
                    transitionBuilder: (child, animation) => SlideTransition(
                      position: Tween(
                        begin: const Offset(0, -1),
                        end: Offset.zero,
                      ).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: rows.isEmpty
                        ? const SizedBox.shrink()
                        : KeyedSubtree(
                            key: const ValueKey('selection-bar'),
                            child: bar(rows),
                          ),
                  ),
                ),
          ),
        ),
      ],
    );
  }
}
