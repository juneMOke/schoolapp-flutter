import 'package:flutter/material.dart';

/// Le plan des messages d'une fenêtre de la fiche. La page derrière est
/// floutée : un message posé sur elle ne se lirait pas, et ses boutons
/// (« Paramètres » d'une permission) seraient hors d'atteinte. Ici il se pose
/// au-dessus de la fenêtre ; si elle s'est refermée entre-temps (une
/// thermique répond parfois trente secondes plus tard), il passe à la page.
class ReaderMessageHost extends StatelessWidget {
  final Widget child;

  const ReaderMessageHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) => _RelayMessenger(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Le `Scaffold` couvre le voile de la popin : toucher à côté ferme
          // toujours la fenêtre.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    ),
  );
}

class _RelayMessenger extends ScaffoldMessenger {
  const _RelayMessenger({required super.child});

  @override
  ScaffoldMessengerState createState() => _RelayMessengerState();
}

class _RelayMessengerState extends ScaffoldMessengerState {
  ScaffoldMessengerState? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = context.findAncestorStateOfType<ScaffoldMessengerState>();
  }

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final page = _page;
    return mounted || page == null
        ? super.showSnackBar(
            snackBar,
            snackBarAnimationStyle: snackBarAnimationStyle,
          )
        : page.showSnackBar(
            snackBar,
            snackBarAnimationStyle: snackBarAnimationStyle,
          );
  }
}
