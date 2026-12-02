import 'package:school_app_flutter/core/theme/form_field_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/text_capitalization_formatters.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

enum EteeloTextInputType { text, phone, email, number, multiline }

/// Règle de capitalisation appliquée pendant la frappe.
///
/// Le formatage est le comportement PAR DÉFAUT de tout champ texte : c'est
/// l'exception qui se déclare, pas la règle. Un champ qui ne doit rien
/// capitaliser (matricule, code, référence saisie telle quelle) le dit avec
/// [none].
enum EteeloTextCapitalization {
  /// Déduite du type de clavier : chaque mot pour du texte (identités, lieux),
  /// première lettre pour du multiligne (motifs, commentaires), et rien du tout
  /// pour un email, un numéro ou un nombre.
  auto,

  /// Chaque mot : « Jean-Pierre Mokili ».
  words,

  /// Première lettre du champ : « Absence non justifiée ».
  sentence,

  /// Tout en majuscules : les noms de personne (« BANZA NGOY SAMUEL »).
  upper,

  /// Aucune — la saisie part telle quelle.
  none,
}

class EteeloTextInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? placeholder;
  final EteeloTextInputType keyboardType;
  final bool readOnly;
  final bool required;
  final bool enabled;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  /// Prend le focus à l'ouverture de l'écran ou de la modale. Réservé au
  /// clavier physique (`expectsPhysicalKeyboard`) : sur la tablette, il
  /// ferait monter le clavier virtuel sur la moitié de l'écran.
  final bool autofocus;

  /// `null` sur un champ d'une ligne sans [onSubmitted] : Entrée (clavier
  /// physique) ou « Suivant » (clavier virtuel) passe au champ suivant — sans
  /// elle, le clavier virtuel se refermait à chaque champ.
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final int? minLines;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;

  /// Règle de capitalisation ; [EteeloTextCapitalization.auto] par défaut.
  final EteeloTextCapitalization capitalization;

  /// Bloc affiché À L'INTÉRIEUR du cadre, collé au bord gauche, avant la
  /// zone de saisie (ex. la case indicatif d'un [EteeloPhoneInput]). Il
  /// occupe toute la hauteur du champ et gère son propre rembourrage : le
  /// padding gauche du cadre passe donc à zéro quand il est fourni.
  final Widget? prefix;

  /// Masque le libellé visible ; il continue de nommer le champ pour les
  /// lecteurs d'écran. Réservé aux champs déjà nommés par leur contexte (une
  /// ligne numérotée d'une liste, la saisie libre sous des puces).
  final bool hideLabel;

  const EteeloTextInput({
    super.key,
    required this.controller,
    required this.label,
    this.placeholder,
    this.keyboardType = EteeloTextInputType.text,
    this.readOnly = false,
    this.required = false,
    this.enabled = true,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.inputFormatters,
    this.capitalization = EteeloTextCapitalization.auto,
    this.prefix,
    this.hideLabel = false,
  });

  @override
  State<EteeloTextInput> createState() => _EteeloTextInputState();
}

class _EteeloTextInputState extends State<EteeloTextInput> {
  static const double _fieldHeight = AppDimensions.minTouchTarget - 2;
  static const double _restBorderWidth = 1;
  static const double _focusBorderWidth = 2;
  static const double _restHorizontalPadding = AppSpacing.md;
  static const double _focusHorizontalPadding = AppSpacing.md - 1;
  static const double _labelGap = AppSpacing.sm - 2;

  final _formFieldKey = GlobalKey<FormFieldState<String>>();

  late FocusNode _focusNode;
  late bool _ownsFocusNode;

  bool get _isSingleLine => widget.maxLines == 1 && widget.minLines == null;

  TextInputAction? get _effectiveTextInputAction =>
      widget.textInputAction ??
      (_isSingleLine && widget.onSubmitted == null
          ? TextInputAction.next
          : null);

  bool get _hasEditingFocus =>
      _focusNode.hasFocus && widget.enabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _setupFocusNode();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant EteeloTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      _syncFormFieldValue();
    }

    if (oldWidget.focusNode != widget.focusNode) {
      _teardownFocusNode();
      _setupFocusNode();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _teardownFocusNode();
    super.dispose();
  }

  void _setupFocusNode() {
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_handleFocusChanged);
  }

  void _teardownFocusNode() {
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
  }

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _handleControllerChanged() {
    _syncFormFieldValue();
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _syncFormFieldValue() {
    final state = _formFieldKey.currentState;
    final value = widget.controller.text;
    if (state != null && state.value != value) {
      state.didChange(value);
    }
  }

  TextInputType get _textInputType => switch (widget.keyboardType) {
    EteeloTextInputType.phone => TextInputType.phone,
    EteeloTextInputType.email => TextInputType.emailAddress,
    EteeloTextInputType.number => const TextInputType.numberWithOptions(
      decimal: true,
    ),
    EteeloTextInputType.multiline => TextInputType.multiline,
    EteeloTextInputType.text => TextInputType.text,
  };

  /// Règle effective : `auto` se résout sur la forme réelle du champ.
  ///
  /// La hauteur compte autant que le type de clavier : un champ à plusieurs
  /// lignes est un texte libre même quand l'appelant n'a pas pensé à déclarer
  /// `EteeloTextInputType.multiline` — et « Absence Non Justifiée » serait le
  /// prix de cet oubli.
  EteeloTextCapitalization get _resolvedCapitalization {
    if (widget.capitalization != EteeloTextCapitalization.auto) {
      return widget.capitalization;
    }
    return switch (widget.keyboardType) {
      EteeloTextInputType.text =>
        _isSingleLine
            ? EteeloTextCapitalization.words
            : EteeloTextCapitalization.sentence,
      EteeloTextInputType.multiline => EteeloTextCapitalization.sentence,
      EteeloTextInputType.email ||
      EteeloTextInputType.phone ||
      EteeloTextInputType.number => EteeloTextCapitalization.none,
    };
  }

  /// Les formatters de l'appelant, suivis de la capitalisation.
  ///
  /// La capitalisation passe EN DERNIER : elle s'applique au texte déjà filtré
  /// (un formatter qui refuse les espaces produit « JeanPierre », pas
  /// « Jeanpierre »), et un appelant ne perd jamais son propre filtrage.
  List<TextInputFormatter>? get _effectiveInputFormatters {
    final capitalizer = switch (_resolvedCapitalization) {
      EteeloTextCapitalization.words =>
        const WordCapitalizationInputFormatter(),
      EteeloTextCapitalization.sentence =>
        const SentenceCapitalizationInputFormatter(),
      EteeloTextCapitalization.upper => const UpperCaseInputFormatter(),
      EteeloTextCapitalization.none || EteeloTextCapitalization.auto => null,
    };
    if (capitalizer == null) {
      return widget.inputFormatters;
    }
    return [...?widget.inputFormatters, capitalizer];
  }

  /// Même règle portée au clavier logiciel, pour que la touche majuscule
  /// s'arme d'elle-même au lieu de corriger après coup.
  TextCapitalization get _keyboardCapitalization =>
      switch (_resolvedCapitalization) {
        EteeloTextCapitalization.words => TextCapitalization.words,
        EteeloTextCapitalization.sentence => TextCapitalization.sentences,
        EteeloTextCapitalization.upper => TextCapitalization.characters,
        EteeloTextCapitalization.none ||
        EteeloTextCapitalization.auto => TextCapitalization.none,
      };

  String get _semanticLabel =>
      widget.required ? '${widget.label}, obligatoire' : widget.label;

  String? _semanticHint(String? resolvedErrorText) {
    final parts = <String>[];
    if (widget.placeholder?.isNotEmpty ?? false) {
      parts.add(widget.placeholder!);
    }
    if (resolvedErrorText?.isNotEmpty ?? false) {
      parts.add('Erreur: ${resolvedErrorText!}');
    }
    if (parts.isEmpty) {
      return null;
    }
    return parts.join('. ');
  }

  // Pas de couleur particulière en lecture (readOnly / désactivé) : un champ
  // non éditable conserve l'apparence d'un champ au repos (même fond, bordure
  // et couleur de texte que l'état éditable). Seul l'état focus se distingue.
  Color _backgroundColor() => AppColors.surface;

  Color _borderColor(String? resolvedErrorText) {
    if (resolvedErrorText != null && resolvedErrorText.isNotEmpty) {
      return AppColors.error;
    }
    if (_hasEditingFocus) {
      return AppColors.bleuArdoise;
    }
    return AppColors.border;
  }

  double _borderWidth() =>
      _hasEditingFocus ? _focusBorderWidth : _restBorderWidth;

  double _horizontalPadding() =>
      _hasEditingFocus ? _focusHorizontalPadding : _restHorizontalPadding;

  BoxShadow? _focusRing() {
    if (!_hasEditingFocus) {
      return null;
    }

    return const BoxShadow(
      color: AppColors.stateFocus,
      blurRadius: 0,
      spreadRadius: 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _formFieldKey,
      initialValue: widget.controller.text,
      validator: widget.validator,
      builder: (state) {
        final resolvedErrorText = widget.errorText ?? state.errorText;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.hideLabel) ...[
              ExcludeSemantics(child: _buildLabel()),
              const SizedBox(height: _labelGap),
            ],
            _buildField(state, resolvedErrorText),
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

  Widget _buildLabel() {
    return Text.rich(
      TextSpan(
        text: widget.label,
        children: [
          if (widget.required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
        ],
      ),
      style: FormFieldTypography.label(
        context,
      ).copyWith(color: AppColors.textPrimary, height: 1.3),
    );
  }

  Widget _buildField(FormFieldState<String> state, String? resolvedErrorText) {
    final field = TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      keyboardType: _textInputType,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      onTap: widget.onTap,
      onSubmitted: widget.onSubmitted,
      onChanged: (value) {
        state.didChange(value);
        widget.onChanged?.call(value);
      },
      textInputAction: _effectiveTextInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: _effectiveInputFormatters,
      textCapitalization: _keyboardCapitalization,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      textAlignVertical: TextAlignVertical.center,
      cursorColor: AppColors.bleuArdoise,
      style: FormFieldTypography.value(
        context,
      ).copyWith(color: AppColors.textPrimary, height: 1.3),
      decoration: InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        hintText: widget.placeholder,
        hintStyle: FormFieldTypography.value(
          context,
        ).copyWith(color: AppColors.textMuted, height: 1.3),
      ),
    );

    return Semantics(
      label: _semanticLabel,
      hint: _semanticHint(resolvedErrorText),
      value: widget.controller.text.isEmpty ? null : widget.controller.text,
      textField: true,
      enabled: widget.enabled,
      focused: _focusNode.hasFocus,
      readOnly: widget.readOnly,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        constraints: BoxConstraints(
          minHeight: _fieldHeight,
          maxHeight: _isSingleLine ? _fieldHeight : double.infinity,
        ),
        padding: EdgeInsets.only(
          left: widget.prefix == null ? _horizontalPadding() : 0,
          right: _horizontalPadding(),
          top: _isSingleLine ? 0 : AppSpacing.md - 1,
          bottom: _isSingleLine ? 0 : AppSpacing.md - 1,
        ),
        decoration: BoxDecoration(
          color: _backgroundColor(),
          borderRadius: AppRadius.brSm,
          border: Border.all(
            color: _borderColor(resolvedErrorText),
            width: _borderWidth(),
          ),
          boxShadow: [if (_focusRing() != null) _focusRing()!],
        ),
        // Un [prefix] a son propre fond, collé au bord : sans découpe, ses
        // angles droits dépasseraient du cadre arrondi.
        clipBehavior: widget.prefix == null ? Clip.none : Clip.antiAlias,
        // Sans alignement, le contenu reçoit la hauteur pleine du cadre :
        // c'est ce qui permet au séparateur du [prefix] de filer de bord à
        // bord. On ne s'en prive que là où la hauteur est libre (multiligne).
        alignment: widget.prefix != null && _isSingleLine
            ? null
            : (_isSingleLine ? Alignment.centerLeft : Alignment.topLeft),
        child: widget.prefix == null
            ? field
            : Row(
                // stretch : le bloc préfixe reçoit la hauteur pleine du
                // cadre, sinon son séparateur ne toucherait pas les bords.
                crossAxisAlignment: _isSingleLine
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.start,
                children: [
                  // Le préfixe occupe une bonne part du cadre : sans ce
                  // relais, taper dessus n'ouvrirait pas le clavier alors
                  // que tout le cadre était la zone de saisie auparavant.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.enabled ? _focusNode.requestFocus : null,
                    child: widget.prefix!,
                  ),
                  // La saisie garde sa hauteur naturelle et se centre :
                  // étirée comme le préfixe, elle se collerait en haut du
                  // cadre.
                  Expanded(
                    child: _isSingleLine
                        ? Align(alignment: Alignment.centerLeft, child: field)
                        : field,
                  ),
                ],
              ),
      ),
    );
  }
}
