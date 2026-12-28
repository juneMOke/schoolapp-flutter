import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';

/// L'élève qu'on glisse, et sa classe ; nulle : il est à placer.
class StudentDrag {
  final BoardStudent student;
  final String? from;

  const StudentDrag(this.student, this.from);
}

/// Rend [child] glissable : tout de suite à la souris, après un appui long au
/// doigt — la page défile toujours. Le clavier et le lecteur d'écran passent
/// par « Transférer ».
class StudentDraggable extends StatefulWidget {
  final StudentDrag data;
  final Widget child;

  const StudentDraggable({super.key, required this.data, required this.child});

  @override
  State<StudentDraggable> createState() => _StudentDraggableState();
}

class _StudentDraggableState extends State<StudentDraggable> {
  EdgeDraggingAutoScroller? _scroller;

  /// Au bord de la fenêtre, la page défile vers la classe visée.
  void _onUpdate(DragUpdateDetails details) {
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) return;
    (_scroller ??= EdgeDraggingAutoScroller(
      scrollable,
      velocityScalar: AppDimensions.clsRepAutoScroll,
    )).startAutoScrollIfNecessary(
      Rect.fromCenter(
        center: details.globalPosition,
        width: 1,
        height: AppDimensions.clsRepEdgeZone,
      ),
    );
  }

  void _stop() => _scroller?.stopAutoScroll();

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faded = Opacity(
      opacity: AppDimensions.clsRepDraggedOpacity,
      child: widget.child,
    );
    final feedback = _DragFeedback(widget.data.student);
    return _TouchDraggable(
      data: widget.data,
      feedback: feedback,
      childWhenDragging: faded,
      onDragUpdate: _onUpdate,
      onDragEnd: (_) => _stop(),
      child: _MouseDraggable(
        data: widget.data,
        feedback: feedback,
        childWhenDragging: faded,
        onDragUpdate: _onUpdate,
        onDragEnd: (_) => _stop(),
        child: widget.child,
      ),
    );
  }
}

class _MouseDraggable extends Draggable<StudentDrag> {
  const _MouseDraggable({
    required super.data,
    required super.feedback,
    required super.childWhenDragging,
    required super.onDragUpdate,
    required super.onDragEnd,
    required super.child,
  }) : super(dragAnchorStrategy: pointerDragAnchorStrategy);

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) => ImmediateMultiDragGestureRecognizer(
    supportedDevices: const {PointerDeviceKind.mouse},
  )..onStart = onStart;
}

class _TouchDraggable extends Draggable<StudentDrag> {
  const _TouchDraggable({
    required super.data,
    required super.feedback,
    required super.childWhenDragging,
    required super.onDragUpdate,
    required super.onDragEnd,
    required super.child,
  }) : super(dragAnchorStrategy: pointerDragAnchorStrategy);

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) =>
      DelayedMultiDragGestureRecognizer(
          supportedDevices: const {
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
        )
        ..onStart = (position) {
          final drag = onStart(position);
          if (drag != null) unawaited(HapticFeedback.selectionClick());
          return drag;
        };
}

class _DragFeedback extends StatelessWidget {
  final BoardStudent student;

  const _DragFeedback(this.student);

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(-AppSpacing.xl, -AppSpacing.xl),
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.clsRepFeedbackWidth,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brMd,
          border: Border.fromBorderSide(BorderSide(color: AppColors.orDoux)),
          boxShadow: AppElevation.shadowPop,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            PersonAvatar(
              firstName: student.firstName,
              lastName: student.lastName,
              personId: student.id,
              size: AppDimensions.clsRepAvatar,
            ),
            Flexible(child: StudentName(student)),
          ],
        ),
      ),
    ),
  );
}
