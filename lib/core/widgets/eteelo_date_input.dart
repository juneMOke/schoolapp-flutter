import 'package:school_app_flutter/core/components/labels/field_requirement_tag.dart';
import 'package:school_app_flutter/core/theme/form_field_typography.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_pickers.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Champ de saisie de date avec calendrier intégré.
///
/// Expose [value] (DateTime?) et [onChanged] plutôt qu'un [TextEditingController].
/// S'intègre dans un [Form] via [FormField<DateTime>] et supporte [validator].
///
/// Usage minimal :
/// ```dart
/// EteeloDateInput(
///   label: l10n.dateOfBirth,
///   placeholder: l10n.dateHint,
///   value: _selectedDate,
///   onChanged: (date) => setState(() => _selectedDate = date),
/// )
/// ```
class EteeloDateInput extends StatefulWidget {
  final String label;

  /// Le libellé n'est pas dessiné (il reste lu par les lecteurs d'écran) :
  /// une colonne de champs sous un en-tête commun. Faux par défaut.
  final bool hideLabel;
  final String? placeholder;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final bool required;
  final bool enabled;

  /// Lecture seule : champ non interactif mais pleine couleur (comme au repos),
  /// contrairement à [enabled] = false qui grise le champ.
  final bool readOnly;
  final String? errorText;
  final String? Function(DateTime?)? validator;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialPickerDate;

  /// Paramètres optionnels passés au sélecteur ([showEteeloDatePicker]).
  final Locale? locale;
  final String? helpText;
  final String? cancelText;
  final String? confirmText;

  /// Libellé du bouton qui retire la date, à côté du champ quand il en a une.
  /// `null` (par défaut) : une date choisie se remplace, elle ne se retire pas.
  final String? clearLabel;

  const EteeloDateInput({
    super.key,
    required this.label,
    this.hideLabel = false,
    this.placeholder,
    this.value,
    this.onChanged,
    this.required = false,
    this.enabled = true,
    this.readOnly = false,
    this.errorText,
    this.validator,
    this.firstDate,
    this.lastDate,
    this.initialPickerDate,
    this.locale,
    this.helpText,
    this.cancelText,
    this.confirmText,
    this.clearLabel,
  });

  @override
  State<EteeloDateInput> createState() => _EteeloDateInputState();
}

class _EteeloDateInputState extends State<EteeloDateInput> {
  static const double _fieldHeight = AppDimensions.minTouchTarget - 2;
  static const double _restBorderWidth = 1;
  static const double _focusBorderWidth = 2;
  static const double _restHorizontalPadding = AppSpacing.md;
  static const double _focusHorizontalPadding = AppSpacing.md - 1;
  static const double _labelGap = AppSpacing.sm - 2;

  final _formFieldKey = GlobalKey<FormFieldState<DateTime>>();

  /// Vrai pendant l'ouverture du calendrier — simule le focus visuel.
  bool _isPickerOpen = false;

  // Interactif uniquement si activé ET pas en lecture seule.
  bool get _interactive => widget.enabled && !widget.readOnly;

  // Grisé (repère désactivé) uniquement si désactivé ET pas en lecture seule.
  bool get _dimmed => !widget.enabled && !widget.readOnly;

  // ── Formatage ──────────────────────────────────────────────────────────────

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  // ── Styles dynamiques ──────────────────────────────────────────────────────

  /// Le champ s'allume pendant le calendrier ET au focus clavier : c'est le
  /// même anneau que celui des champs texte.
  Color _borderColor(String? resolvedErrorText, bool active) {
    if (_dimmed) return AppColors.stateDisabled;
    if (resolvedErrorText != null && resolvedErrorText.isNotEmpty) {
      return AppColors.error;
    }
    if (active) return AppColors.bleuArdoise;
    return AppColors.border;
  }

  double _borderWidth(bool active) =>
      active ? _focusBorderWidth : _restBorderWidth;

  double _horizontalPadding(bool active) =>
      active ? _focusHorizontalPadding : _restHorizontalPadding;

  BoxShadow? _focusRing(bool active) {
    if (!active) return null;
    return const BoxShadow(
      color: AppColors.stateFocus,
      blurRadius: 0,
      spreadRadius: 2,
    );
  }

  Color _backgroundColor() =>
      _dimmed ? AppColors.surfaceAlt : AppColors.surface;

  // ── Interaction ────────────────────────────────────────────────────────────

  /// Une valeur hors des bornes (une date à corriger parce que l'année a
  /// changé) ouvre le sélecteur à la borne la plus proche : `showDatePicker`
  /// refuse une date initiale hors bornes.
  static DateTime _within(DateTime date, DateTime first, DateTime last) {
    final day = DateUtils.dateOnly(date);
    if (day.isBefore(DateUtils.dateOnly(first))) return first;
    if (day.isAfter(DateUtils.dateOnly(last))) return last;
    return date;
  }

  Future<void> _pickDate(FormFieldState<DateTime> state) async {
    if (!_interactive) return;

    setState(() => _isPickerOpen = true);

    final first = widget.firstDate ?? DateTime(1900);
    final last = widget.lastDate ?? DateTime.now();
    final picked = await showEteeloDatePicker(
      context: context,
      initialDate: _within(
        widget.value ?? widget.initialPickerDate ?? DateTime.now(),
        first,
        last,
      ),
      firstDate: first,
      lastDate: last,
      locale: widget.locale,
      helpText: widget.helpText,
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
    );

    if (!mounted) return;
    setState(() => _isPickerOpen = false);

    if (picked != null) {
      state.didChange(picked);
      widget.onChanged?.call(picked);
    }
  }

  // ── Sémantique ─────────────────────────────────────────────────────────────

  String get _semanticLabel =>
      widget.required ? '${widget.label}, obligatoire' : widget.label;

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: _formFieldKey,
      initialValue: widget.value,
      validator: widget.validator,
      builder: (state) {
        // Synchronise l'état interne lorsque `value` change depuis le parent.
        final currentValue = widget.value;
        if (state.value != currentValue) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) state.didChange(currentValue);
          });
        }

        final resolvedErrorText = widget.errorText ?? state.errorText;
        final displayText = state.value != null
            ? _formatDate(state.value!)
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.hideLabel) ...[
              ExcludeSemantics(child: _buildLabel()),
              const SizedBox(height: _labelGap),
            ],
            _buildClearable(
              state,
              _buildField(state, resolvedErrorText, displayText),
            ),
            if (resolvedErrorText != null && resolvedErrorText.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              ExcludeSemantics(
                child: Text(
                  resolvedErrorText,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildClearable(FormFieldState<DateTime> state, Widget field) {
    final clearLabel = widget.clearLabel;
    if (clearLabel == null || !_interactive || state.value == null) {
      return field;
    }
    return Row(
      children: [
        Expanded(child: field),
        IconButton(
          tooltip: clearLabel,
          constraints: const BoxConstraints.tightFor(
            width: AppDimensions.minTouchTarget,
            height: AppDimensions.minTouchTarget,
          ),
          color: AppColors.textSecondary,
          onPressed: () {
            state.didChange(null);
            widget.onChanged?.call(null);
          },
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }

  Widget _buildLabel() {
    return FieldRequirementLabel(
      label: widget.label,
      requiredField: widget.required,
      style: FormFieldTypography.label(
        context,
      ).copyWith(color: AppColors.textPrimary, height: 1.3),
    );
  }

  Widget _buildField(
    FormFieldState<DateTime> state,
    String? resolvedErrorText,
    String? displayText,
  ) {
    return Semantics(
      label: _semanticLabel,
      value: displayText,
      button: true,
      enabled: _interactive,
      readOnly: widget.readOnly,
      child: EteeloActivatable(
        onActivate: _interactive ? () => _pickDate(state) : null,
        builder: (context, highlight) {
          final active = _isPickerOpen || highlight.focused;
          final focusRing = _focusRing(active);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            height: _fieldHeight,
            padding: EdgeInsets.symmetric(
              horizontal: _horizontalPadding(active),
            ),
            decoration: BoxDecoration(
              color: _backgroundColor(),
              borderRadius: AppRadius.brSm,
              border: Border.all(
                color: _borderColor(resolvedErrorText, active),
                width: _borderWidth(active),
              ),
              boxShadow: [?focusRing],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText ?? (widget.placeholder ?? ''),
                    style: FormFieldTypography.value(context).copyWith(
                      color: displayText != null
                          ? (_dimmed
                                ? AppColors.textMuted
                                : AppColors.textPrimary)
                          : AppColors.textMuted,
                      height: 1.3,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: _dimmed
                      ? AppColors.stateDisabled
                      : AppColors.bleuArdoise,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
