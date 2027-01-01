import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_pending_text.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_field_label.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_subject_catalog.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_branch_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les matières d'un enseignant : des pastilles et un champ dans un même
/// cadre, avec des suggestions dès deux lettres. Déclaratif — l'affectation
/// réelle reste celle des cours.
///
/// Au clavier : ↑ ↓ parcourent les suggestions, Entrée prend celle qui est
/// marquée, retour arrière dans un champ vide retire la dernière pastille.
class StaffBranchesField extends StatefulWidget {
  final List<String> branches;
  final ValueChanged<List<String>> onChanged;

  const StaffBranchesField({
    super.key,
    required this.branches,
    required this.onChanged,
  });

  @override
  State<StaffBranchesField> createState() => _StaffBranchesFieldState();
}

class _StaffBranchesFieldState extends State<StaffBranchesField> {
  final TextEditingController _input = TextEditingController();
  late final FocusNode _focus = FocusNode(onKeyEvent: _onKey)
    ..addListener(_onFocus);
  int _marked = 0;

  @override
  void dispose() {
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  /// Quitter le champ garde ce qui y est écrit : une matière tapée puis
  /// oubliée avant « Enregistrer » disparaîtrait sans un mot.
  void _onFocus() {
    if (!mounted) return;
    if (!_focus.hasFocus && _input.text.trim().isNotEmpty) {
      _add(_input.text);
    } else {
      setState(() {});
    }
  }

  /// Les matières proposées, puis la saisie libre si rien ne lui correspond
  /// exactement.
  List<String> get _options {
    final text = _input.text.trim();
    if (text.length < StaffSubjectCatalog.minLetters) return const [];
    final found = StaffSubjectCatalog.suggest(text, chosen: widget.branches);
    final known =
        StaffSubjectCatalog.holds(found, text) ||
        StaffSubjectCatalog.holds(widget.branches, text);
    return [...found, if (!known) text];
  }

  void _add(String subject) {
    final typed = subject.trim();
    // « mathematiques » tapé en entier devient la matière du catalogue.
    final value = StaffSubjectCatalog.subjects.firstWhere(
      (known) => StaffSubjectCatalog.holds([known], typed),
      orElse: () => typed,
    );
    final add =
        value.isNotEmpty && !StaffSubjectCatalog.holds(widget.branches, value);
    setState(() {
      _input.clear();
      _marked = 0;
    });
    const StaffPendingText(waiting: false).dispatch(context);
    if (add) widget.onChanged([...widget.branches, value]);
  }

  void _remove(String subject) => widget.onChanged([
    for (final branch in widget.branches)
      if (branch != subject) branch,
  ]);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final options = _options;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown when options.isNotEmpty:
        setState(() => _marked = (_marked + 1) % options.length);
      case LogicalKeyboardKey.arrowUp when options.isNotEmpty:
        setState(
          () => _marked = (_marked - 1 + options.length) % options.length,
        );
      case LogicalKeyboardKey.backspace
          when _input.text.isEmpty && widget.branches.isNotEmpty:
        _remove(widget.branches.last);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _submit() {
    final options = _options;
    if (options.isNotEmpty) {
      _add(options[_marked.clamp(0, options.length - 1)]);
    } else {
      _add(_input.text);
    }
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = _options;
    final typed = _input.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: StaffFieldLabel(l10n.hrAgentBranches)),
        const SizedBox(height: AppSpacing.tight),
        TextFieldTapRegion(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _frame(l10n),
              if (_focus.hasFocus && typed.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: options.isEmpty
                      ? _hint(l10n, typed)
                      : StaffBranchSuggestions(
                          options: options,
                          marked: _marked,
                          onPick: (option) {
                            _add(option);
                            _focus.requestFocus();
                          },
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hint(AppLocalizations l10n, String typed) =>
      typed.length >= StaffSubjectCatalog.minLetters
      ? const SizedBox.shrink()
      : Text(
          l10n.hrAgentBranchKeepTyping,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        );

  Widget _frame(AppLocalizations l10n) => GestureDetector(
    onTap: _focus.requestFocus,
    child: Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: _focus.hasFocus ? AppColors.bleuArdoise : AppColors.border,
          width: _focus.hasFocus ? 1.5 : 1,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: AppSpacing.tight,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final branch in widget.branches)
              StaffBranchPill(
                name: branch,
                removeLabel: l10n.hrAgentBranchRemove(branch),
                onRemove: () => _remove(branch),
              ),
            SizedBox(
              width: widget.branches.isEmpty
                  ? constraints.maxWidth
                  : MediaQuery.textScalerOf(context)
                        .scale(AppDimensions.staffFieldMinWidth * 0.8)
                        .clamp(0, constraints.maxWidth),
              child: Semantics(
                label: l10n.hrAgentBranches,
                child: TextField(
                  controller: _input,
                  focusNode: _focus,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.md,
                    ),
                    hintText: widget.branches.isEmpty
                        ? l10n.hrAgentBranchFirst
                        : l10n.hrAgentBranchMore,
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                  onChanged: (text) {
                    setState(() => _marked = 0);
                    StaffPendingText(
                      waiting: text.trim().isNotEmpty,
                    ).dispatch(context);
                  },
                  onEditingComplete: () {},
                  onSubmitted: (_) => _submit(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
