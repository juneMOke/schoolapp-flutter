import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_cell_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une cellule modifiable. Son texte vit dans son contrôleur : il ne suit l'état
/// que quand la cellule n'a pas le focus, sinon le curseur sauterait.
class CoteNoteCell extends StatefulWidget {
  final CoteCours cours;
  final CoteColumn column;
  final CoteCellRegistry registry;
  final double height;
  final String columnLabel;

  /// Beaucoup de colonnes : le texte se resserre pour tenir.
  final bool dense;

  /// Ce que fait Entrée : cours suivant, ou colonne suivante.
  final CoteMove enterMove;

  /// La hauteur de l'en-tête des colonnes, collé en haut de la page quand
  /// elle défile : la case qui prend le focus se montre sous lui, pas dessous.
  final double headerHeight;

  /// La hauteur de la bande d'aide qui flotte en bas de la page : la case se
  /// montre aussi au-dessus d'elle.
  final ValueListenable<double>? hintBandHeight;

  /// La grande case de la saisie par cours (spec : chiffre en gras, coins
  /// plus ronds). `null` : la case du bulletin.
  final TextStyle? largeStyle;
  final BorderRadius? radius;

  const CoteNoteCell({
    super.key,
    required this.cours,
    required this.column,
    required this.registry,
    required this.height,
    required this.columnLabel,
    required this.enterMove,
    this.headerHeight = 0,
    this.hintBandHeight,
    this.dense = false,
    this.largeStyle,
    this.radius,
  });

  @override
  State<CoteNoteCell> createState() => _CoteNoteCellState();
}

class _CoteNoteCellState extends State<CoteNoteCell> {
  final _controller = TextEditingController();
  late final FocusNode _focusNode;
  late final CoteCellKey _key;
  late final CoteSaisieBloc _bloc;

  /// La cellule à l'arrivée du focus : toute frappe se juge contre elle, et Échap
  /// y revient. Rien ne s'écrit avant de quitter la case.
  CoteCell? _base;
  bool _dirty = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<CoteSaisieBloc>();
    _key = widget.registry.keyOf(widget.cours, widget.column);
    _focusNode = widget.registry.nodeFor(widget.cours, widget.column)
      ..onKeyEvent = _onKey
      ..addListener(_onFocusChanged);
    widget.hintBandHeight?.addListener(_onBandResized);
  }

  /// « Abs. » se lit dans les traductions, hors de portée d'`initState`.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_dirty) _controller.text = _textOf(_cell(_bloc.state));
  }

  @override
  void dispose() {
    _commit();
    widget.hintBandHeight?.removeListener(_onBandResized);
    _focusNode
      ..removeListener(_onFocusChanged)
      ..onKeyEvent = null;
    _controller.dispose();
    super.dispose();
  }

  CoteCell? _cell(CoteSaisieState state) => state is CoteSaisieReady
      ? state.cells.cell(_key.studentId, _key.coursId, _key.colonneId)
      : null;

  CoteCell get _currentCell => _cell(_bloc.state) ?? CoteCell(key: _key);

  String _textOf(CoteCell? cell) {
    if (cell == null) return '';
    final raw = cell.invalidRaw;
    if (raw != null) return raw;
    final statut = cell.displayedStatut;
    if (statut != null) {
      final l10n = AppLocalizations.of(context)!;
      return widget.largeStyle == null
          ? CoteLabels.statutShort(l10n, statut)
          : CoteLabels.statutLong(l10n, statut);
    }
    final value = cell.displayedValue;
    return value == null ? '' : formatCote(value);
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _base = _currentCell;
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else {
      _commit();
      _controller.text = _textOf(_cell(_bloc.state));
    }
    setState(() {});
  }

  /// Seule la case au focus se révèle : les autres n'ont rien à reprendre.
  void _onBandResized() {
    if (mounted && _focusNode.hasFocus) setState(() {});
  }

  void _commit() {
    final base = _base;
    if (!_dirty || base == null || _bloc.isClosed) return;
    _dirty = false;
    _base = null;
    _bloc.add(CoteCellCommitted(_key, _controller.text, base));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // Alt+flèche appartient à l'écran (élève voisin, rubriques), Maj+flèche à
    // la sélection du texte : la case n'y touche pas.
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final move = switch (key) {
      LogicalKeyboardKey.arrowDown => CoteMove.down,
      LogicalKeyboardKey.arrowUp => CoteMove.up,
      // De côté, seulement au bord du texte : sinon la flèche déplace le
      // curseur dans la case, comme partout ailleurs.
      LogicalKeyboardKey.arrowLeft when _caretAt(start: true) => CoteMove.left,
      LogicalKeyboardKey.arrowRight when _caretAt(start: false) =>
        CoteMove.right,
      _ => null,
    };
    if (move != null) {
      widget.registry.move(_key, move);
      return KeyEventResult.handled;
    }
    final statut = switch (key) {
      LogicalKeyboardKey.keyA => CoteStatut.absent,
      LogicalKeyboardKey.keyD => CoteStatut.dispense,
      _ => null,
    };
    if (statut != null) {
      if (event is KeyDownEvent) _mark(statut);
      return KeyEventResult.handled;
    }
    // Rien à annuler : Échap remonte (fermer, revenir), au lieu de mourir ici.
    if (key == LogicalKeyboardKey.escape && _dirty) {
      _revert();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Le curseur, sans sélection, au début ou à la fin du texte — ou une case
  /// vide.
  bool _caretAt({required bool start}) {
    final text = _controller.text;
    if (text.isEmpty) return true;
    final selection = _controller.selection;
    if (!selection.isValid || !selection.isCollapsed) return false;
    return selection.extentOffset == (start ? 0 : text.length);
  }

  void _revert() {
    final base = _base;
    if (!_dirty || base == null) return;
    _dirty = false;
    _bloc.add(CoteCellReverted(base));
    _controller.text = _textOf(base);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  /// A ou D : le statut remplace ce qui se tapait, et s'écrit tout de suite.
  void _mark(CoteStatut statut) {
    _bloc.add(CoteStatutToggled(_key, statut, base: _dirty ? _base : null));
    _dirty = false;
    _base = null;
  }

  void _typed(String raw) {
    _base ??= _currentCell;
    _dirty = true;
    _bloc.add(CoteCellTyped(_key, raw, _base!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<CoteSaisieBloc, CoteSaisieState>(
      listenWhen: (previous, current) => _cell(previous) != _cell(current),
      listener: (context, state) {
        // Une frappe en cours garde son texte et son curseur ; un statut posé
        // au clavier, lui, se montre dans la case.
        if (_focusNode.hasFocus && _dirty) return;
        final text = _textOf(_cell(state));
        if (text == _controller.text) return;
        _controller.value = TextEditingValue(
          text: text,
          selection: _focusNode.hasFocus
              ? TextSelection(baseOffset: 0, extentOffset: text.length)
              : TextSelection.collapsed(offset: text.length),
        );
      },
      child: BlocSelector<CoteSaisieBloc, CoteSaisieState, (CoteCell?, bool)>(
        selector: (state) => (
          _cell(state),
          state is CoteSaisieReady && state.changedKeys.contains(_key),
        ),
        builder: (context, data) {
          final (cell, changed) = data;
          return _frame(l10n, cell, changed);
        },
      ),
    );
  }

  Widget _frame(AppLocalizations l10n, CoteCell? cell, bool changed) {
    final max = widget.column.maxFor(widget.cours);
    final value = cell?.displayedValue;
    final look = CoteCellLook.of(
      cell: cell,
      column: widget.column,
      focused: _focusNode.hasFocus,
      changed: changed,
      empty: _controller.text.isEmpty,
      large: widget.largeStyle != null,
      // La grande case : le chiffre reste bleu, la barre de la ligne dit
      // la moitié.
      scoreInk: value == null || widget.largeStyle != null
          ? null
          : coteScoreInk(toCentis(value), max * 100),
    );
    // Le survol ne touche ni l'erreur ni le focus, qui parlent déjà.
    final edge = _hovered && !(cell?.isInvalid ?? false)
        ? AppColors.bleuArdoise
        : look.border;
    final field = TextField(
      controller: _controller,
      focusNode: _focusNode,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.next,
      scrollPadding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg + widget.headerHeight,
        AppSpacing.lg,
        AppSpacing.lg + (widget.hintBandHeight?.value ?? 0),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        // « 139,25 » : les chiffres du maximum, la virgule, deux décimales.
        LengthLimitingTextInputFormatter('$max'.length + 3),
      ],
      style:
          (widget.largeStyle ??
                  (widget.dense
                      ? AppTypography.bodyMedium
                      : AppTypography.bodyLarge))
              .copyWith(
                color: look.ink,
                fontWeight: widget.largeStyle != null
                    ? FontWeight.w700
                    : look.dashed
                    ? FontWeight.w500
                    : FontWeight.w600,
                // « Absent » est un mot, pas une note.
                fontSize:
                    widget.largeStyle != null && cell?.displayedStatut != null
                    ? AppTypography.labelLarge.fontSize
                    : null,
                decoration: value == null || widget.largeStyle != null
                    ? TextDecoration.none
                    : coteScoreMark(toCentis(value), max * 100),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
      decoration: const InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        // La case n'a qu'un cadre, le sien (maquette) : ni fond ni filet du
        // thème autour du champ.
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        hintText: '—',
        hintStyle: TextStyle(color: AppColors.textMutedAa),
      ),
      onChanged: _typed,
      onEditingComplete: () {},
      onSubmitted: (_) {
        _commit();
        widget.registry.move(_key, widget.enterMove);
      },
    );
    final body = AnimatedContainer(
      duration: AppMotion.micro,
      height: widget.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: widget.radius ?? AppRadius.brSm,
        border: look.dashed
            ? null
            : Border.all(color: edge, width: look.borderWidth),
        boxShadow: _focusNode.hasFocus
            ? const [
                BoxShadow(
                  color: AppColors.stateFocus,
                  spreadRadius: AppDimensions.coteFocusHalo,
                ),
              ]
            : null,
      ),
      // Une seule forme d'arbre : remonter le champ au gain de focus lui ferait
      // perdre sa connexion au clavier.
      child: CustomPaint(
        painter: look.dashed
            ? DashedRRectPainter(
                color: edge,
                borderRadius: widget.radius ?? AppRadius.brSm,
                strokeWidth: 1,
                dash: AppDimensions.coteCellDash,
                gap: AppDimensions.coteCellDashGap,
              )
            : null,
        child: Center(child: field),
      ),
    );
    final hint = CoteLabels.cellHint(l10n, cell, max);
    return Semantics(
      label: l10n.coteCellSemantics(
        widget.cours.branche,
        widget.columnLabel,
        '$max',
      ),
      value: _controller.text,
      hint: hint,
      // Toujours visible et jamais vide : autrement, `Tooltip` rend son enfant
      // nu, et son apparition remonterait le champ en pleine frappe.
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Tooltip(message: hint ?? widget.columnLabel, child: body),
      ),
    );
  }
}
