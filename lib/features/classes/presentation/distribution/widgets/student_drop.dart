import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drag.dart';

/// La surface où un élève se dépose : elle cherche la classe **sous le
/// pointeur**, et la cherche encore quand la page défile ou quand on lâche. Un
/// `DragTarget` par classe garderait celle du dernier mouvement de souris.
class StudentDropArea extends StatefulWidget {
  final Widget child;

  const StudentDropArea({super.key, required this.child});

  @override
  State<StudentDropArea> createState() => _StudentDropAreaState();
}

class _StudentDropAreaState extends State<StudentDropArea> {
  ScrollPosition? _scroll;
  StudentDrag? _drag;
  Offset? _at;
  _StudentDropZoneState? _over;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _scroll) return;
    _scroll?.removeListener(_onScroll);
    _scroll = position?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_onScroll);
    super.dispose();
  }

  /// La page n'a bougé qu'une fois peinte.
  void _onScroll() {
    if (_drag == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _aim();
    });
  }

  void _follow(DragTargetDetails<StudentDrag> details) {
    _drag = details.data;
    _at = details.offset;
    _aim();
  }

  void _aim() {
    final drag = _drag, at = _at;
    if (drag == null || at == null) return;
    final hits = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hits, at, View.of(context).viewId);
    _enter(
      hits.path
          .map((hit) => hit.target)
          .whereType<RenderMetaData>()
          .map((target) => target.metaData)
          .whereType<_StudentDropZoneState>()
          .where((zone) => zone.mounted && zone.widget.accepts(drag))
          .firstOrNull,
      drag,
    );
  }

  void _enter(_StudentDropZoneState? zone, StudentDrag drag) {
    if (zone == _over) return;
    if (_over?.mounted ?? false) _over!._show(null);
    _over = zone?.._show(drag);
  }

  void _drop(DragTargetDetails<StudentDrag> details) {
    _follow(details);
    final zone = _over;
    _leave();
    zone?.widget.onDrop(details.data);
  }

  void _leave() {
    if (_over?.mounted ?? false) _over!._show(null);
    _over = null;
    _drag = null;
    _at = null;
  }

  @override
  Widget build(BuildContext context) => DragTarget<StudentDrag>(
    onMove: _follow,
    onLeave: (_) => _leave(),
    onAcceptWithDetails: _drop,
    builder: (_, _, _) => widget.child,
  );
}

/// Une classe qui reçoit ; [builder] sait qui la survole.
class StudentDropZone extends StatefulWidget {
  final bool Function(StudentDrag drag) accepts;
  final ValueChanged<StudentDrag> onDrop;
  final Widget Function(BuildContext context, StudentDrag? incoming) builder;

  const StudentDropZone({
    super.key,
    required this.accepts,
    required this.onDrop,
    required this.builder,
  });

  @override
  State<StudentDropZone> createState() => _StudentDropZoneState();
}

class _StudentDropZoneState extends State<StudentDropZone> {
  StudentDrag? _incoming;

  void _show(StudentDrag? drag) => setState(() => _incoming = drag);

  @override
  Widget build(BuildContext context) => MetaData(
    metaData: this,
    behavior: HitTestBehavior.translucent,
    child: widget.builder(context, _incoming),
  );
}
