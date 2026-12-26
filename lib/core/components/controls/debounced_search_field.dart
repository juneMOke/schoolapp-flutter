import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';

/// Une recherche 100 % serveur : elle part
/// après une pause de frappe ; une question changée ailleurs (adresse,
/// « Effacer les filtres ») réécrit le champ, jamais pendant une frappe.
class DebouncedSearchField extends StatefulWidget {
  final String query;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;

  /// La pause de frappe ; zéro quand l'appelant attend déjà lui-même.
  final Duration delay;

  /// Le libellé reste dit à l'assistance vocale, sans s'écrire au-dessus.
  final bool hideLabel;

  /// Nomme la croix qui vide le champ ; `null` — le défaut — : pas de croix.
  final String? clearLabel;

  const DebouncedSearchField({
    super.key,
    required this.query,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.delay = AppConstants.journalSearchDebounce,
    this.hideLabel = false,
    this.clearLabel,
  });

  @override
  State<DebouncedSearchField> createState() => _DebouncedSearchFieldState();
}

class _DebouncedSearchFieldState extends State<DebouncedSearchField> {
  late final _controller = TextEditingController(text: widget.query);
  Timer? _timer;

  @override
  void didUpdateWidget(DebouncedSearchField old) {
    super.didUpdateWidget(old);
    if (_timer == null && widget.query.trim() != _controller.text.trim()) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _send(String text) {
    _timer?.cancel();
    _timer = null;
    if (text.trim() != widget.query.trim()) widget.onChanged(text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final clearLabel = widget.clearLabel;
    final field = EteeloTextInput(
      controller: _controller,
      label: widget.label,
      hideLabel: widget.hideLabel,
      placeholder: widget.hint,
      capitalization: EteeloTextCapitalization.none,
      textInputAction: TextInputAction.search,
      prefix: const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.spacingM),
        child: Icon(Icons.search, color: AppColors.textMuted),
      ),
      onChanged: (text) {
        if (widget.delay == Duration.zero) return _send(text);
        _timer?.cancel();
        _timer = Timer(widget.delay, () {
          if (mounted) _send(text);
        });
      },
      onSubmitted: _send,
    );
    if (clearLabel == null) return field;
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        field,
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: clearLabel,
                  onPressed: () {
                    _controller.clear();
                    _send('');
                  },
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                ),
        ),
      ],
    );
  }
}
