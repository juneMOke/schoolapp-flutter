import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un champ de recherche qui filtre à la frappe. [query] vient d'ailleurs —
/// l'adresse, la classe suivante — et remplace alors la saisie.
class ClassDashSearch extends StatefulWidget {
  final String query;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;

  const ClassDashSearch({
    super.key,
    required this.query,
    required this.label,
    required this.hint,
    required this.onChanged,
  });

  @override
  State<ClassDashSearch> createState() => _ClassDashSearchState();
}

class _ClassDashSearchState extends State<ClassDashSearch> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(ClassDashSearch old) {
    super.didUpdateWidget(old);
    if (widget.query.trim() != _controller.text.trim()) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: EteeloSearchField(
      controller: _controller,
      hint: widget.hint,
      clearLabel: AppLocalizations.of(context)!.clsDashSearchClear,
      radius: AppRadius.brMd,
      height: AppDimensions.minTouchTarget,
      onChanged: (text) => widget.onChanged(text.trim()),
    ),
  );
}
