import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un bloc qui remonte quand [value] change — pas à sa première apparition :
/// la section qui le porte monte déjà.
class StaffRiseOnChange extends StatefulWidget {
  final Object? value;
  final Widget child;

  const StaffRiseOnChange({
    super.key,
    required this.value,
    required this.child,
  });

  @override
  State<StaffRiseOnChange> createState() => _StaffRiseOnChangeState();
}

class _StaffRiseOnChangeState extends State<StaffRiseOnChange> {
  bool _changed = false;

  @override
  void didUpdateWidget(covariant StaffRiseOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _changed = true;
  }

  @override
  Widget build(BuildContext context) => _changed
      ? EtRiseIn(
          key: ValueKey(widget.value),
          duration: AppMotion.stepSlide,
          offset: const Offset(0, AppDimensions.staffRise),
          curve: AppMotion.glide,
          child: widget.child,
        )
      : widget.child;
}
