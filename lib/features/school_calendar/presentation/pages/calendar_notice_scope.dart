import 'package:flutter/material.dart';

/// Tient la proposition « Prévenir les familles » de l'écran : elle se ferme
/// quand on le quitte, et une proposition tardive ne remplace pas le message
/// d'un geste plus récent.
class CalendarNoticeScope extends StatefulWidget {
  final Widget child;

  const CalendarNoticeScope({super.key, required this.child});

  static CalendarNoticeScopeState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<CalendarNoticeScopeState>();

  @override
  State<CalendarNoticeScope> createState() => CalendarNoticeScopeState();
}

class CalendarNoticeScopeState extends State<CalendarNoticeScope> {
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _offer;
  ScaffoldMessengerState? _messenger;
  int _turn = 0;

  /// Le rang du geste qui commence.
  int begin() => ++_turn;

  bool isLatest(int turn) => turn == _turn;

  void hold(ScaffoldFeatureController<SnackBar, SnackBarClosedReason> offer) {
    _offer = offer;
    offer.closed.then((_) {
      if (identical(_offer, offer)) _offer = null;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    // L'arbre se démonte : la fermeture attend la fin de l'image. Un message
    // posé depuis sur la page suivante a déjà remplacé celui-ci.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_messenger?.mounted ?? false) _offer?.close();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
