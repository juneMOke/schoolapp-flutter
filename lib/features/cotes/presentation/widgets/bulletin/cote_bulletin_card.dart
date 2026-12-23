import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/route_key_shortcut.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_bulletin_footer.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_bulletin_header.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_bulletin_legend.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';

/// Le bulletin de l'élève courant. La grille n'est reconstruite qu'au changement
/// d'élève ou de colonnes : une frappe ne touche que ses cellules et ses totaux.
class CoteBulletinCard extends StatefulWidget {
  final String classroomName;

  /// Appelé à chaque passage à un autre élève (la frappe en attente part).
  final VoidCallback? onStudentChanged;

  const CoteBulletinCard({
    super.key,
    required this.classroomName,
    this.onStudentChanged,
  });

  @override
  State<CoteBulletinCard> createState() => _CoteBulletinCardState();
}

class _CoteBulletinCardState extends State<CoteBulletinCard> {
  GlobalKey<CoteGridState> _gridKey = GlobalKey<CoteGridState>();
  CoteMove _enterMove = CoteMove.down;
  bool _focusAfterStep = false;

  /// Un élève après l'autre, on garde les mêmes rubriques ouvertes.
  Set<String> _collapsed = const {};

  /// Le rang de l'élève affiché : le suivant glisse depuis la droite, le
  /// précédent depuis la gauche.
  int? _shownIndex;
  bool _fromStart = false;
  bool _slides = false;

  void _toggleRubrique(String id) {
    setState(() {
      _collapsed = _collapsed.contains(id)
          ? (_collapsed.toSet()..remove(id))
          : {..._collapsed, id};
    });
  }

  void _expandAll() {
    if (_collapsed.isEmpty) return;
    setState(() => _collapsed = const {});
  }

  /// Tout déplier (Alt+↓) et l'élève voisin (Alt+←/→) valent depuis la
  /// grille, ou sans focus. Un champ ou une liste d'ailleurs (recherche
  /// d'élève, choix de la classe) garde ces touches — Alt+↓ y ouvre la liste,
  /// Option+← y saute au mot précédent sur macOS : le clavier matériel passe
  /// avant leur focus.
  bool _gridOwnsKeys() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || focus is FocusScopeNode) return true;
    return _gridKey.currentState?.holdsFocus ?? false;
  }

  void _stepped() {
    _focusAfterStep = true;
    widget.onStudentChanged?.call();
  }

  void _step(int delta) {
    final state = context.read<CoteSaisieBloc>().state;
    if (state is! CoteSaisieReady) return;
    if (delta < 0 ? !state.hasPrevious : !state.hasNext) return;
    context.read<CoteSaisieBloc>().add(CoteStudentStepped(delta));
    _stepped();
  }

  @override
  Widget build(BuildContext context) {
    // Au niveau de l'écran : ils valent aussi sans focus dans la carte, juste
    // après un clic dans la liste par exemple — mais pas dans un champ
    // d'ailleurs ([_gridOwnsKeys]).
    return RouteKeyShortcut(
      activators: const [
        SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true),
      ],
      isEnabled: _gridOwnsKeys,
      onPressed: () => _step(-1),
      child: RouteKeyShortcut(
        activators: const [
          SingleActivator(LogicalKeyboardKey.arrowRight, alt: true),
        ],
        isEnabled: _gridOwnsKeys,
        onPressed: () => _step(1),
        // Alt+↑ / Alt+↓ : ni la saisie (chiffres, virgule) ni le navigateur
        // ne s'en servent. Replier part de la case au focus ; tout déplier
        // vaut aussi sans focus, pour revenir d'une grille toute repliée.
        child: RouteKeyShortcut(
          activators: const [
            SingleActivator(LogicalKeyboardKey.arrowUp, alt: true),
          ],
          isEnabled: () => _gridKey.currentState?.hasFocusedCell ?? false,
          onPressed: () => _gridKey.currentState?.collapseFocusedRubrique(),
          child: RouteKeyShortcut(
            activators: const [
              SingleActivator(LogicalKeyboardKey.arrowDown, alt: true),
            ],
            isEnabled: () => _collapsed.isNotEmpty && _gridOwnsKeys(),
            onPressed: _expandAll,
            child: _card(),
          ),
        ),
      ),
    );
  }

  Widget _card() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ResultsPanel.decoration(
        radius: AppDimensions.rtbBannerRadius,
      ),
      child: BlocConsumer<CoteSaisieBloc, CoteSaisieState>(
        listenWhen: (previous, current) => _gridChanged(previous, current),
        listener: (context, state) {
          _gridKey = GlobalKey<CoteGridState>();
          if (!_focusAfterStep) return;
          _focusAfterStep = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _gridKey.currentState?.focusFirstEmpty();
          });
        },
        buildWhen: _gridChanged,
        builder: (context, state) {
          if (state is! CoteSaisieReady) return const SizedBox.shrink();
          // Le premier bulletin entre avec la page ; seul un autre élève
          // glisse.
          final index = state.currentIndex;
          if (index != _shownIndex) {
            _slides = _shownIndex != null;
            _fromStart = _shownIndex != null && index < _shownIndex!;
            _shownIndex = index;
          }
          return ResultsSlideIn(
            key: ValueKey(state.currentId),
            enabled: _slides,
            fromStart: _fromStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CoteBulletinHeader(
                  classroomName: widget.classroomName,
                  onStepped: _stepped,
                ),
                _legend(state),
                CoteGrid(
                  key: _gridKey,
                  enterMove: _enterMove,
                  collapsed: _collapsed,
                  onToggleRubrique: _toggleRubrique,
                ),
                CoteBulletinFooter(onStepped: _stepped),
              ],
            ),
          );
        },
      ),
    );
  }

  /// La légende suit l'élève : elle n'explique que les états qu'il montre.
  Widget _legend(CoteSaisieReady opened) {
    return BlocSelector<CoteSaisieBloc, CoteSaisieState, (bool, bool)>(
      selector: (state) {
        if (state is! CoteSaisieReady) return (false, false);
        final id = state.currentId;
        return (
          state.cours.any(
            (cours) => state.columns.any(
              (column) =>
                  column.isInput &&
                  (state.cells
                          .cell(id, cours.coursId, column.id)
                          ?.isCalculated ??
                      false),
            ),
          ),
          state.changedKeys.any((key) => key.studentId == id),
        );
      },
      builder: (context, shown) => CoteBulletinLegend(
        columns: opened.columns,
        cours: opened.cours,
        enterMove: _enterMove,
        hasCalculated: shown.$1,
        hasChanged: shown.$2,
        onToggleEnter: () => setState(
          () => _enterMove = _enterMove == CoteMove.down
              ? CoteMove.right
              : CoteMove.down,
        ),
      ),
    );
  }

  /// Un autre élève ou d'autres colonnes : la grille repart de zéro.
  static bool _gridChanged(CoteSaisieState previous, CoteSaisieState current) {
    if (previous is! CoteSaisieReady || current is! CoteSaisieReady) {
      return true;
    }
    return previous.currentId != current.currentId ||
        previous.columns != current.columns;
  }
}
