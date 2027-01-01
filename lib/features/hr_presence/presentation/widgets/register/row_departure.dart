import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Une ligne « à pointer » qu'on vient de pointer : un voile de la couleur du
/// statut la balaie avec sa coche, elle part — à droite arrivée, à gauche
/// absente —, puis sa place se referme. Partie, elle ne reçoit aucun appui.
class RowDeparture extends StatefulWidget {
  /// Le statut posé ; `null` : la ligne est là, normale.
  final PresenceStatus? status;
  final bool collapsing;
  final VoidCallback onGone;
  final VoidCallback onCollapsed;
  final Widget child;

  const RowDeparture({
    super.key,
    required this.status,
    required this.collapsing,
    required this.onGone,
    required this.onCollapsed,
    required this.child,
  });

  @override
  State<RowDeparture> createState() => _RowDepartureState();
}

class _RowDepartureState extends State<RowDeparture>
    with SingleTickerProviderStateMixin {
  static final Duration _total = AppMotion.standard + AppMotion.hrPresRegLeave;
  static final double _veilPart =
      AppMotion.standard.inMilliseconds / _total.inMilliseconds;

  late final AnimationController _run;
  late final Animation<double> _veil;
  late final Animation<double> _leave;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(vsync: this, duration: _total)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onGone();
      });
    _veil = CurvedAnimation(
      parent: _run,
      curve: Interval(0, _veilPart, curve: AppMotion.easeOut),
    );
    _leave = CurvedAnimation(
      parent: _run,
      curve: Interval(_veilPart, 1, curve: AppMotion.easeIn),
    );
    if (widget.status != null) _run.forward();
  }

  @override
  void didUpdateWidget(RowDeparture old) {
    super.didUpdateWidget(old);
    if (old.status == null && widget.status != null) {
      _run.forward(from: 0);
    } else if (old.status != null && widget.status == null) {
      // « Annuler » : la ligne reprend sa place d'un coup (M4).
      _run.value = 0;
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    return ClipRect(
      clipBehavior: status == null ? Clip.none : Clip.hardEdge,
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: widget.collapsing ? 0 : 1,
        duration: etDuration(context, AppMotion.fast),
        curve: AppMotion.outCurve,
        onEnd: () {
          if (widget.collapsing) widget.onCollapsed();
        },
        child: AnimatedBuilder(
          animation: _run,
          child: IgnorePointer(
            ignoring: status != null,
            child: ExcludeSemantics(
              excluding: status != null,
              child: widget.child,
            ),
          ),
          builder: (context, row) => Opacity(
            opacity: 1 - _leave.value,
            child: Transform.translate(
              offset: Offset(
                AppDimensions.rowLeaveSlide * _leave.value * _side(status),
                0,
              ),
              child: Stack(
                children: [
                  row!,
                  if (status != null) Positioned.fill(child: _cover(status)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _side(PresenceStatus? status) =>
      status == PresenceStatus.absent ? -1 : 1;

  Widget _cover(PresenceStatus status) {
    final absent = status == PresenceStatus.absent;
    return Stack(
      fit: StackFit.expand,
      children: [
        FractionallySizedBox(
          alignment: absent ? Alignment.centerRight : Alignment.centerLeft,
          widthFactor: _veil.value,
          child: ColoredBox(color: PresenceTone.of(status).color),
        ),
        Center(
          child: Opacity(
            opacity: _veil.value,
            child: Icon(
              absent ? Icons.close : Icons.check,
              size: AppSpacing.xl,
              color: AppColors.textOnDark,
            ),
          ),
        ),
      ],
    );
  }
}
