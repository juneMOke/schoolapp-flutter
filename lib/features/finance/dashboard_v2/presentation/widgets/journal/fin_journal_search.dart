import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La recherche du journal (élève ou n° de reçu), 100 % serveur : elle part
/// après une pause de frappe ; une question changée ailleurs (adresse,
/// « Effacer les filtres ») réécrit le champ, jamais pendant une frappe.
class FinJournalSearch extends StatefulWidget {
  final String query;
  final ValueChanged<String> onChanged;

  const FinJournalSearch({
    super.key,
    required this.query,
    required this.onChanged,
  });

  @override
  State<FinJournalSearch> createState() => _FinJournalSearchState();
}

class _FinJournalSearchState extends State<FinJournalSearch> {
  late final _controller = TextEditingController(text: widget.query);
  Timer? _timer;

  @override
  void didUpdateWidget(FinJournalSearch old) {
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
    final l10n = AppLocalizations.of(context)!;
    return EteeloTextInput(
      controller: _controller,
      label: l10n.finDashSearchLabel,
      placeholder: l10n.finDashSearchHint,
      capitalization: EteeloTextCapitalization.none,
      textInputAction: TextInputAction.search,
      prefix: const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.spacingM),
        child: Icon(Icons.search, color: AppColors.textMuted),
      ),
      onChanged: (text) {
        _timer?.cancel();
        _timer = Timer(AppConstants.finDashSearchDebounce, () {
          if (mounted) _send(text);
        });
      },
      onSubmitted: _send,
    );
  }
}
