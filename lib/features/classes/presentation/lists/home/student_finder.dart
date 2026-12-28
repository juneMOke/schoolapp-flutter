import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/student_finder_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La recherche d'un élève dans toute l'école : les huit premiers sous le
/// champ, à la souris ou au clavier (↑ ↓ Entrée Échap).
class StudentFinder extends StatefulWidget {
  static const shown = 8;

  final ClassesBoard board;
  final ListsEnv env;
  final ValueChanged<StudentHit> onOpen;

  const StudentFinder({
    super.key,
    required this.board,
    required this.env,
    required this.onOpen,
  });

  @override
  State<StudentFinder> createState() => _StudentFinderState();
}

class _StudentFinderState extends State<StudentFinder> {
  final _text = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: _onKey)..addListener(_redraw);
  List<StudentHit> _hits = const [];
  int _active = -1;

  void _redraw() => setState(() {});

  @override
  void didUpdateWidget(StudentFinder old) {
    super.didUpdateWidget(old);
    if (old.board != widget.board) _search();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search() {
    _hits = StudentSearch.inSchool(
      widget.board,
      _text.text,
      withPhone: widget.env.personal,
    );
    _active = -1;
  }

  void _clear() {
    _text.clear();
    setState(_search);
  }

  int get _count =>
      _hits.length < StudentFinder.shown ? _hits.length : StudentFinder.shown;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || _text.text.trim().isEmpty) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown when _count > 0:
        setState(() => _active = (_active + 1) % _count);
      case LogicalKeyboardKey.arrowUp when _count > 0:
        setState(() => _active = _active <= 0 ? _count - 1 : _active - 1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _count > 0:
        widget.onOpen(_hits[_active < 0 ? 0 : _active]);
      case LogicalKeyboardKey.escape:
        _clear();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = etReduceMotion(context);
    final open = _text.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(l10n, still),
        if (open)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.tight),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: still ? Duration.zero : AppMotion.medium,
              curve: AppMotion.easeOut,
              builder: (context, t, child) => ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: t,
                  child: Opacity(opacity: t, child: child),
                ),
              ),
              child: StudentFinderPanel(
                hits: _hits,
                shown: _count,
                text: _text.text.trim(),
                active: _active,
                personal: widget.env.personal,
                onOpen: widget.onOpen,
              ),
            ),
          ),
      ],
    );
  }

  Widget _field(AppLocalizations l10n, bool still) {
    final focused = _focus.hasFocus;
    final label = widget.env.personal
        ? l10n.clsListSearchLong
        : l10n.clsListSearchNoPhone;
    return AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.fast,
      constraints: const BoxConstraints(
        minHeight: AppDimensions.clsListFinderHeight,
      ),
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.lg,
        end: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: focused ? AppColors.orDoux : AppColors.border,
        ),
        boxShadow: [
          ...AppElevation.shadowCard,
          if (focused)
            const BoxShadow(
              color: AppColors.clsListWaitingSoft,
              spreadRadius: AppSpacing.xs,
            ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.bleuArdoise),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Semantics(
              label: label,
              child: TextField(
                controller: _text,
                focusNode: _focus,
                textInputAction: TextInputAction.search,
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.financeInk,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: ListsEnv.isNarrow(context)
                      ? l10n.clsListSearchShort
                      : label,
                  hintMaxLines: 1,
                ),
                onChanged: (_) => setState(_search),
              ),
            ),
          ),
          if (_text.text.isNotEmpty)
            IconButton(
              tooltip: l10n.clsListSearchClear,
              onPressed: _clear,
              icon: const Icon(Icons.close, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}
