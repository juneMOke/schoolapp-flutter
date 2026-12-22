import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// primary · secondary · ghost · danger · success · dangerOutline
enum EteeloButtonVariant {
  primary,
  secondary,
  ghost,
  danger,
  success,
  dangerOutline,
  navy,

  /// Contour gris bleuté, libellé bleu nuit (pied de l'assistant).
  outline,
}

/// compact (sm) · regular (md)
enum EteeloButtonSize { compact, regular }

/// Bouton design-system Eteelo — 4 variantes sémantiques, 2 tailles.
/// Tokens : primary=terreCuite · secondary=outlined bleuArdoise 1.5px ·
/// ghost=texte bleuArdoise sans bordure · danger=error · success=vertSavane
/// (un retour à la normale : réactiver).
/// Focus ring via BoxShadow ; hover simulation via overlayColor.
class EteeloButton extends StatefulWidget {
  const EteeloButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.primary;

  const EteeloButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.secondary;

  const EteeloButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.ghost;

  const EteeloButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.danger;

  /// Le geste destructif qui n'est pas le choix par défaut d'une fenêtre
  /// (« Supprimer le brouillon » à côté de « Garder le brouillon ») : contour
  /// et texte rouges, fond de la surface.
  const EteeloButton.dangerOutline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.dangerOutline;

  /// Geste fort qui **ouvre** sans engager (« C'est lui : ouvrir son
  /// dossier », « Ouvrir la liste de la classe ») : fond bleu profond, à
  /// côté d'un primaire terre cuite qui, lui, fait avancer.
  const EteeloButton.navy({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.navy;

  /// Un geste second qui s'efface devant l'action principale : contour gris
  /// bleuté, libellé bleu nuit en gras.
  const EteeloButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.outline;

  const EteeloButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconTrailing = false,
    this.isLoading = false,
    this.loadingLabel,
    this.size = EteeloButtonSize.compact,
    this.fullWidth = true,
    this.tooltip,
  }) : _variant = EteeloButtonVariant.success;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// L'icône après le libellé (« Continuer → ») ; avant par défaut.
  final bool iconTrailing;
  final bool isLoading;

  /// Libellé affiché à côté du spinner pendant le chargement (ex. « Connexion… »).
  /// Si `null`, seul le spinner est montré (comportement par défaut).
  final String? loadingLabel;
  final EteeloButtonSize size;
  final bool fullWidth;

  /// Obligatoire pour les boutons icône seule (accessibilité 4.1.2).
  final String? tooltip;
  final EteeloButtonVariant _variant;

  @override
  State<EteeloButton> createState() => _EteeloButtonState();
}

class _EteeloButtonState extends State<EteeloButton> {
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onHighlightModeChanged(FocusHighlightMode _) => _onFocusChanged();

  /// L'anneau ne s'allume qu'au clavier : un clic de souris donne aussi le
  /// focus au bouton, et l'anneau restait allumé sous le curseur.
  void _onFocusChanged() {
    if (!mounted) return;
    final focused =
        _focusNode.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (focused != _isFocused) setState(() => _isFocused = focused);
  }

  // No-op pendant le chargement → conserve l'apparence "active".
  VoidCallback? get _effectiveOnPressed =>
      widget.isLoading ? () {} : widget.onPressed;

  bool get _isFilledVariant =>
      widget._variant == EteeloButtonVariant.primary ||
      widget._variant == EteeloButtonVariant.danger ||
      widget._variant == EteeloButtonVariant.success;

  BorderRadius get _focusBorderRadius => AppRadius.brPill;

  @override
  Widget build(BuildContext context) {
    final core = AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.outCurve,
      decoration: BoxDecoration(
        borderRadius: _focusBorderRadius,
        // Anneau de 2 dp, détaché du bouton par 2 dp de surface : visible sur
        // un bouton plein comme sur un bouton contour.
        boxShadow: _isFocused
            ? const [
                BoxShadow(color: AppColors.focusRing, spreadRadius: 4),
                BoxShadow(color: AppColors.surface, spreadRadius: 2),
              ]
            : const [],
      ),
      child: Semantics(
        button: true,
        label: widget.tooltip ?? widget.label,
        enabled: !widget.isLoading && widget.onPressed != null,
        child: _buildByVariant(),
      ),
    );
    return widget.tooltip != null
        ? Tooltip(message: widget.tooltip!, child: core)
        : core;
  }

  Widget _buildByVariant() => switch (widget._variant) {
    EteeloButtonVariant.primary ||
    EteeloButtonVariant.navy ||
    EteeloButtonVariant.danger ||
    EteeloButtonVariant.success => _buildElevatedButton(),
    EteeloButtonVariant.secondary => _buildOutlinedButton(),
    EteeloButtonVariant.dangerOutline => _buildOutlinedButton(
      ink: AppColors.error,
    ),
    EteeloButtonVariant.outline => _buildOutlinedButton(
      ink: AppColors.bleuProfond,
      border: AppColors.outlineQuiet,
    ),
    EteeloButtonVariant.ghost => _buildTextButton(),
  };

  Widget _buildElevatedButton() {
    final bg = switch (widget._variant) {
      EteeloButtonVariant.danger => AppColors.error,
      EteeloButtonVariant.success => AppColors.success,
      EteeloButtonVariant.navy => AppColors.bleuProfond,
      _ => AppColors.terreCuite,
    };
    return _wrapWidth(
      ElevatedButton(
        focusNode: _focusNode,
        onPressed: _effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: AppColors.blancCasse,
          disabledBackgroundColor: AppColors.stateDisabled,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: _padding(),
          minimumSize: _minimumSize(),
          shape: _shape(),
          textStyle: _textStyle(),
        ).copyWith(overlayColor: _darkenOverlay()),
        child: _child(),
      ),
    );
  }

  Widget _buildOutlinedButton({
    Color ink = AppColors.bleuArdoise,
    Color? border,
  }) => _wrapWidth(
    OutlinedButton(
      focusNode: _focusNode,
      onPressed: _effectiveOnPressed,
      style:
          OutlinedButton.styleFrom(
            foregroundColor: ink,
            disabledForegroundColor: AppColors.textMuted,
            elevation: 0,
            padding: _padding(),
            minimumSize: _minimumSize(),
            shape: _shape(),
            textStyle: border == null
                ? _textStyle()
                : _textStyle().copyWith(fontWeight: FontWeight.w600),
          ).copyWith(
            overlayColor: _tintOverlay(ink),
            side: WidgetStateProperty.resolveWith<BorderSide?>(
              (states) => states.contains(WidgetState.disabled)
                  ? const BorderSide(color: AppColors.stateDisabled)
                  : BorderSide(
                      color: border ?? ink,
                      width: border == null ? 1.5 : 1,
                    ),
            ),
          ),
      child: _child(),
    ),
  );

  Widget _buildTextButton() => _wrapWidth(
    TextButton(
      focusNode: _focusNode,
      onPressed: _effectiveOnPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.bleuArdoise,
        disabledForegroundColor: AppColors.textMuted,
        padding: _padding(),
        minimumSize: _minimumSize(),
        shape: _shape(),
        textStyle: _textStyle(),
      ).copyWith(overlayColor: _tintOverlay(AppColors.bleuArdoise)),
      child: _child(),
    ),
  );

  Widget _child() {
    final iconSize = _iconSize();
    final spinnerSize = _iconSize();
    if (widget.isLoading) {
      final spinner = SizedBox(
        width: spinnerSize,
        height: spinnerSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            _isFilledVariant
                ? AppColors.blancCasse
                : widget._variant == EteeloButtonVariant.dangerOutline
                ? AppColors.error
                : AppColors.bleuArdoise,
          ),
        ),
      );
      if (widget.loadingLabel == null) return spinner;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          spinner,
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.loadingLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }
    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.iconTrailing) ...[
            Icon(widget.icon, size: iconSize),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.iconTrailing) ...[
            const SizedBox(width: 8),
            Icon(widget.icon, size: iconSize),
          ],
        ],
      );
    }
    return Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  // Hover/pressed sombre — primary, danger (fond foncé).
  WidgetStateProperty<Color?> _darkenOverlay() =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return Colors.black.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.hovered)) {
          return Colors.black.withValues(alpha: 0.06);
        }
        return null;
      });

  // Hover/pressed teinte — secondary, ghost (fond clair).
  WidgetStateProperty<Color?> _tintOverlay(Color base) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return base.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.hovered)) {
          return base.withValues(alpha: 0.06);
        }
        return null;
      });

  Widget _wrapWidth(Widget child) =>
      widget.size == EteeloButtonSize.regular && widget.fullWidth
      ? SizedBox(width: double.infinity, child: child)
      : child;

  EdgeInsets _padding() =>
      EdgeInsets.symmetric(horizontal: _horizontalPadding(), vertical: 0);

  double _horizontalPadding() {
    if (widget._variant == EteeloButtonVariant.ghost) {
      return 8;
    }
    return widget.size == EteeloButtonSize.regular ? 22 : 16;
  }

  double _iconSize() => widget.size == EteeloButtonSize.regular ? 18 : 16;

  Size _minimumSize() => widget.size == EteeloButtonSize.regular
      ? const Size(0, AppDimensions.minTouchTarget)
      : const Size(112, 40);

  OutlinedBorder _shape() => const StadiumBorder();

  TextStyle _textStyle() => AppTypography.labelLarge.copyWith(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    height: 1.2,
  );
}
