import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page, et la fiche d'une école par-dessus : voile, panneau à droite —
/// plein écran quand c'est étroit —, Échap, retour, et le focus rendu là où il
/// était.
class SchoolSheetLayer extends StatefulWidget {
  final Widget child;

  /// L'école dont la fiche est ouverte ; `null` = fermée.
  final String? sheetId;
  final Widget Function(String schoolId) sheet;
  final VoidCallback onClose;

  const SchoolSheetLayer({
    super.key,
    required this.child,
    required this.sheetId,
    required this.sheet,
    required this.onClose,
  });

  @override
  State<SchoolSheetLayer> createState() => _SchoolSheetLayerState();
}

class _SchoolSheetLayerState extends State<SchoolSheetLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _scope = FocusScopeNode(debugLabel: 'fiche école');

  /// Reste affichée pendant que le panneau s'en va.
  late String? _shown = widget.sheetId;
  FocusNode? _origin;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.layout,
      value: widget.sheetId == null ? 0 : 1,
    )..addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(SchoolSheetLayer old) {
    super.didUpdateWidget(old);
    final id = widget.sheetId;
    if (id == old.sheetId) return;
    final still = etReduceMotion(context);
    if (id != null) {
      if (old.sheetId == null) _origin = FocusManager.instance.primaryFocus;
      _shown = id;
      still ? _controller.value = 1 : _controller.forward();
    } else {
      still ? _controller.value = 0 : _controller.reverse();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (_origin?.context?.mounted ?? false)) {
          _origin!.requestFocus();
        }
        _origin = null;
      });
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status.isDismissed && _shown != null && mounted) {
      setState(() => _shown = null);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.sheetId != null;
    final shown = isOpen ? widget.sheetId : _shown;
    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isOpen) widget.onClose();
      },
      child: Stack(
        children: [
          ExcludeFocus(excluding: isOpen, child: widget.child),
          if (shown != null) ...[
            Positioned.fill(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0, 0.75, curve: AppMotion.outCurve),
                ),
                child: ModalBarrier(
                  color: AppColors.bleuProfond.withValues(alpha: 0.45),
                  semanticsLabel: AppLocalizations.of(context)!.msClose,
                  onDismiss: widget.onClose,
                ),
              ),
            ),
            _panel(shown),
          ],
        ],
      ),
    );
  }

  Widget _panel(String id) {
    final width = MediaQuery.sizeOf(context).width;
    final panel = width < MySchoolsDimensions.narrowMax
        ? width
        : MySchoolsDimensions.sheetWidth;
    final curve = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.outCurve,
    );
    return Positioned(
      top: 0,
      right: 0,
      bottom: 0,
      width: panel,
      child: FadeTransition(
        opacity: curve,
        child: AnimatedBuilder(
          animation: curve,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              MySchoolsDimensions.sheetSlide * (1 - curve.value),
              0,
            ),
            child: child,
          ),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
            },
            child: FocusScope(
              node: _scope,
              autofocus: true,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: AppLocalizations.of(context)!.msSheetTitle,
                child: KeyedSubtree(key: ValueKey(id), child: widget.sheet(id)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
