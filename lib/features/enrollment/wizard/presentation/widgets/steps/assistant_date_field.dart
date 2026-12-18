import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_pickers.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La date de naissance, tapée « jj/mm/aaaa » ou choisie au calendrier
/// (Q4). Rend la date ISO (`2012-01-14`) quand elle est complète et
/// plausible, `null` sinon.
class AssistantDateField extends StatefulWidget {
  final String? isoValue;
  final ValueChanged<String?> onChanged;
  final String? errorText;
  final bool readOnly;

  /// « Date inconnue » cochée (avenant du 18/12) : le champ se vide et se
  /// fige. La case n'apparaît que si [onUnknownChanged] est fourni.
  final bool unknown;
  final ValueChanged<bool>? onUnknownChanged;

  const AssistantDateField({
    super.key,
    required this.isoValue,
    required this.onChanged,
    this.errorText,
    this.readOnly = false,
    this.unknown = false,
    this.onUnknownChanged,
  });

  /// `14/01/2012` → `2012-01-14` ; `null` si incomplète, impossible ou future.
  static String? parse(String text, {DateTime? today}) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text.trim());
    if (m == null) return null;
    final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
    final date = DateTime(y, mo, d);
    if (date.day != d || date.month != mo || date.year != y) return null;
    final now = today ?? DateTime.now();
    if (date.isAfter(now) || y < 1900) return null;
    return _iso(date);
  }

  static String _iso(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String display(String iso) {
    final p = iso.split('-');
    return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : iso;
  }

  @override
  State<AssistantDateField> createState() => _AssistantDateFieldState();
}

class _AssistantDateFieldState extends State<AssistantDateField> {
  late final _controller = TextEditingController(
    text: widget.isoValue == null
        ? ''
        : AssistantDateField.display(widget.isoValue!),
  );
  bool _typedInvalid = false;

  @override
  void didUpdateWidget(covariant AssistantDateField old) {
    super.didUpdateWidget(old);
    // Une valeur posée d'ailleurs (calendrier, dossier rattaché) s'affiche.
    if (widget.isoValue != null &&
        AssistantDateField.parse(_controller.text) != widget.isoValue) {
      _controller.text = AssistantDateField.display(widget.isoValue!);
    }
    if (widget.unknown && !old.unknown) {
      _controller.clear();
      _typedInvalid = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final iso = AssistantDateField.parse(text);
    setState(() => _typedInvalid = iso == null && text.length == 10);
    widget.onChanged(iso);
  }

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final picked = await showEteeloDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: now,
      initialDate: widget.isoValue == null
          ? DateTime(now.year - 14)
          : DateTime.parse(widget.isoValue!),
      locale: const Locale('fr'),
      helpText: l10n.selectDateOfBirthHelpText,
      cancelText: l10n.cancel,
      confirmText: l10n.confirm,
    );
    if (!mounted || picked == null) return;
    final iso = AssistantDateField._iso(picked);
    _controller.text = AssistantDateField.display(iso);
    setState(() => _typedInvalid = false);
    widget.onChanged(iso);
  }

  @override
  Widget build(BuildContext context) {
    final onUnknown = widget.onUnknownChanged;
    if (onUnknown == null) return _input(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _input(context),
        InkWell(
          onTap: widget.readOnly ? null : () => onUnknown(!widget.unknown),
          child: Row(
            children: [
              Checkbox(
                value: widget.unknown,
                onChanged: widget.readOnly
                    ? null
                    : (v) => onUnknown(v ?? false),
              ),
              Flexible(
                child: Text(
                  l10n.asstBirthDateUnknown,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _input(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locked = widget.readOnly || widget.unknown;
    return EteeloTextInput(
      label: l10n.asstDateOfBirth,
      controller: _controller,
      placeholder: widget.unknown
          ? l10n.asstBirthDateToComplete
          : l10n.dateHint,
      required: !widget.unknown,
      readOnly: locked,
      keyboardType: EteeloTextInputType.number,
      capitalization: EteeloTextCapitalization.none,
      errorText: widget.unknown
          ? null
          : (_typedInvalid ? l10n.asstDateInvalid : widget.errorText),
      inputFormatters: const [DateMaskFormatter()],
      onChanged: _typed,
      prefix: IconButton(
        tooltip: l10n.asstOpenCalendar,
        onPressed: locked ? null : _pick,
        icon: const Icon(Icons.calendar_today_outlined),
      ),
    );
  }
}

/// Garde les chiffres et pose les barres : `14012012` → `14/01/2012`.
class DateMaskFormatter extends TextInputFormatter {
  const DateMaskFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final cut = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < cut.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(cut[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
