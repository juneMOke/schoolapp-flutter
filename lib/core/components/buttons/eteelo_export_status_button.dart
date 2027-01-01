import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

enum _Phase { rest, busy, done }

/// Un [EteeloExportButton] à retour d'état (Finances ▸ Tableau de bord M5) :
/// à l'appui, « PDF… » et l'indicateur qui tourne (au moins
/// [AppMotion.exportBusyMin], bouton inactif) ; le geste fini, « PDF prêt »
/// sur fond vert ([AppMotion.exportDoneHold]) ; puis le repos. Chaque
/// libellé arrive en glissant de 5 px ; il est annoncé au lecteur d'écran.
/// Sous `disableAnimations`, les libellés changent sans glisser.
class EteeloExportStatusButton extends StatefulWidget {
  final bool pdf;

  /// Rend `true` si le fichier est arrivé : « prêt » ne se dit que là.
  final Future<bool> Function()? onPressed;
  final String label;
  final String busyLabel;
  final String doneLabel;
  final bool plain;
  final bool outlined;

  const EteeloExportStatusButton.pdf({
    super.key,
    required this.onPressed,
    required this.label,
    required this.busyLabel,
    required this.doneLabel,
    this.plain = false,
    this.outlined = false,
  }) : pdf = true;

  const EteeloExportStatusButton.excel({
    super.key,
    required this.onPressed,
    required this.label,
    required this.busyLabel,
    required this.doneLabel,
    this.plain = false,
    this.outlined = false,
  }) : pdf = false;

  @override
  State<EteeloExportStatusButton> createState() =>
      _EteeloExportStatusButtonState();
}

class _EteeloExportStatusButtonState extends State<EteeloExportStatusButton> {
  _Phase _phase = _Phase.rest;
  Timer? _rest;

  @override
  void dispose() {
    _rest?.cancel();
    super.dispose();
  }

  Future<void> _press() async {
    final action = widget.onPressed;
    if (action == null || _phase == _Phase.busy) return;
    _rest?.cancel();
    setState(() => _phase = _Phase.busy);
    final hold = Future<void>.delayed(AppMotion.exportBusyMin);
    var ready = false;
    try {
      ready = await action();
      await hold;
    } finally {
      if (mounted) setState(() => _phase = ready ? _Phase.done : _Phase.rest);
    }
    if (!mounted || !ready) return;
    _rest = Timer(AppMotion.exportDoneHold, () {
      if (mounted) setState(() => _phase = _Phase.rest);
    });
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final busy = _phase == _Phase.busy;
    final done = _phase == _Phase.done;
    final label = switch (_phase) {
      _Phase.rest => widget.label,
      _Phase.busy => widget.busyLabel,
      _Phase.done => widget.doneLabel,
    };
    final onPressed = widget.onPressed == null ? null : _press;
    final button = widget.pdf
        ? EteeloExportButton.pdf(
            key: ValueKey(_phase),
            onPressed: onPressed,
            busy: busy,
            done: done,
            label: label,
            plain: widget.plain,
            outlined: widget.outlined,
          )
        : EteeloExportButton.excel(
            key: ValueKey(_phase),
            onPressed: onPressed,
            busy: busy,
            done: done,
            label: label,
            plain: widget.plain,
            outlined: widget.outlined,
          );
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : AppMotion.standard,
        switchInCurve: AppMotion.easeOut,
        switchOutCurve: AppMotion.easeIn,
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.centerEnd,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                0,
                AppDimensions.exportLabelSlide * (1 - animation.value),
              ),
              child: child,
            ),
          ),
        ),
        child: button,
      ),
    );
  }
}
