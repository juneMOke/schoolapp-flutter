import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Une ligne qui entre dans « Arrivés » ou « Absents » : elle monte, et son
/// fond luit de la couleur du geste quand on vient de la pointer.
class ArrivingRow extends StatelessWidget {
  final String id;
  final PresenceStatus status;
  final bool landed;
  final Duration delay;
  final Widget child;

  const ArrivingRow({
    super.key,
    required this.id,
    required this.status,
    required this.landed,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) => EtRiseIn(
    delay: delay,
    duration: AppMotion.cascade,
    child: EtFlash(
      flashId: landed ? id : null,
      playOnMount: true,
      delay: Duration.zero,
      borderRadius: AppRadius.brMd,
      tone: switch (status) {
        PresenceStatus.late => EtTone.warn,
        PresenceStatus.absent => EtTone.danger,
        PresenceStatus.present || PresenceStatus.none => EtTone.ok,
      },
      child: child,
    ),
  );
}
