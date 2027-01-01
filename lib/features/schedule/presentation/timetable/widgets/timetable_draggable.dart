import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';

/// Un cours de la réserve ou une séance posée, à glisser : tout de suite à la
/// souris, après un appui long au doigt. Pendant le geste, la grille sait ce
/// qui est glissé ([ScheduleGridDrag.active]).
class TimetableDraggable extends StatelessWidget {
  final ScheduleGridDrag drag;
  final TimetableDragData data;
  final Widget feedback;
  final Widget child;

  const TimetableDraggable({
    super.key,
    required this.drag,
    required this.data,
    required this.feedback,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final carried = Material(color: Colors.transparent, child: feedback);
    final ghost = Opacity(
      opacity: AppDimensions.timetableDragGhostOpacity,
      child: child,
    );
    void start() => drag.active.value = data;
    void end(DraggableDetails _) => drag.active.value = null;
    return drag.longPress
        ? LongPressDraggable<TimetableDragData>(
            data: data,
            feedback: carried,
            childWhenDragging: ghost,
            onDragStarted: start,
            onDragEnd: end,
            child: child,
          )
        : Draggable<TimetableDragData>(
            data: data,
            feedback: carried,
            childWhenDragging: ghost,
            onDragStarted: start,
            onDragEnd: end,
            child: child,
          );
  }
}
