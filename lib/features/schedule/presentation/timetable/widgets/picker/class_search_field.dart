import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/keyboard/arrow_navigable_results.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_search_results.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Chercher une classe » : sans tenir compte des accents ni des majuscules,
/// sur le nom et le niveau. La liste se pose sous le champ ; ↓ y entre, Entrée
/// prend la première, Échap la ferme.
class TimetableClassSearch extends StatefulWidget {
  final List<TimetableClassOption> options;
  final bool canWrite;
  final ValueChanged<String> onSelected;
  final FocusNode focusNode;

  const TimetableClassSearch({
    super.key,
    required this.options,
    required this.canWrite,
    required this.onSelected,
    required this.focusNode,
  });

  @override
  State<TimetableClassSearch> createState() => _TimetableClassSearchState();
}

class _TimetableClassSearchState extends State<TimetableClassSearch> {
  final _controller = TextEditingController();
  final _anchor = FocusNode();
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _group = Object();
  double _width = 0;

  @override
  void dispose() {
    _controller.dispose();
    _anchor.dispose();
    super.dispose();
  }

  List<TimetableClassOption> get _found => [
    for (final o in widget.options)
      if (SearchNormalizationHelper.containsAllWords([
        o.name,
        o.levelName,
      ], _controller.text))
        o,
  ];

  void _changed(String text) {
    setState(() {});
    text.trim().isEmpty ? _portal.hide() : _portal.show();
  }

  void _pick(TimetableClassOption option) {
    _controller.clear();
    _portal.hide();
    widget.focusNode.unfocus();
    setState(() {});
    widget.onSelected(option.classroomId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TapRegion(
      groupId: _group,
      onTapOutside: (_) => _portal.hide(),
      child: CallbackShortcuts(
        bindings: {
          if (_portal.isShowing)
            const SingleActivator(LogicalKeyboardKey.escape): _portal.hide,
        },
        child: SearchToResultsShortcut(
          anchor: _anchor,
          child: CompositedTransformTarget(
            link: _link,
            child: LayoutBuilder(
              builder: (context, constraints) {
                _width = constraints.maxWidth;
                return OverlayPortal(
                  controller: _portal,
                  overlayChildBuilder: (_) => _results(),
                  child: EteeloSearchField(
                    controller: _controller,
                    focusNode: widget.focusNode,
                    hint: l10n.agdTtSearch,
                    clearLabel: l10n.agdTtSearchClear,
                    radius: AppRadius.brMd,
                    onChanged: _changed,
                    onSubmitted: (_) {
                      final found = _found;
                      if (_controller.text.trim().isNotEmpty &&
                          found.isNotEmpty) {
                        _pick(found.first);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _results() => Align(
    alignment: Alignment.topLeft,
    child: CompositedTransformFollower(
      link: _link,
      showWhenUnlinked: false,
      targetAnchor: Alignment.bottomLeft,
      offset: const Offset(0, AppSpacing.xs),
      child: TapRegion(
        groupId: _group,
        child: SizedBox(
          width: _width,
          child: ArrowNavigableResults(
            anchor: _anchor,
            child: ClassSearchResults(
              options: _found,
              canWrite: widget.canWrite,
              onPick: _pick,
            ),
          ),
        ),
      ),
    ),
  );
}
