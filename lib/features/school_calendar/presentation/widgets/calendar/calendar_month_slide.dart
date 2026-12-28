import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';

/// Changer de mois : le nouveau mois glisse dans le sens de la flèche (M1).
class CalendarMonthSlide extends StatefulWidget {
  final DateTime month;
  final Widget child;

  const CalendarMonthSlide({
    super.key,
    required this.month,
    required this.child,
  });

  @override
  State<CalendarMonthSlide> createState() => _CalendarMonthSlideState();
}

class _CalendarMonthSlideState extends State<CalendarMonthSlide> {
  bool _forward = true;

  @override
  void didUpdateWidget(CalendarMonthSlide old) {
    super.didUpdateWidget(old);
    if (old.month != widget.month) {
      _forward = widget.month.isAfter(old.month);
    }
  }

  @override
  Widget build(BuildContext context) => EtStepSwitcher(
    stepKey: widget.month,
    forward: _forward,
    child: widget.child,
  );
}
