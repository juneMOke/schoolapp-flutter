import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le cadre d'une fiche d'élève : fenêtre au bureau, feuille du bas au
/// téléphone. ← et → passent d'un élève à l'autre, comme ‹ et ›.
class ResultsSheetFrame extends StatelessWidget {
  final double width;
  final Widget head;

  /// Change avec l'élève : le défilement repart du haut.
  final Object? bodyKey;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ResultsSheetFrame({
    super.key,
    required this.width,
    required this.head,
    required this.bodyKey,
    required this.body,
    required this.onPrevious,
    required this.onNext,
    this.footer,
  });

  /// Une feuille du bas, plutôt qu'une fenêtre.
  static bool isSheet(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

  /// Referme la fenêtre et ce qui est ouvert au-dessus. Fermée à la main,
  /// elle s'en va déjà : la refermer emporterait la page.
  static void close(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context)
      ..popUntil((r) => r == route)
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottom = isSheet(context);
    const corner = Radius.circular(AppDimensions.rdDialogRadius);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            onPrevious?.call(),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            onNext?.call(),
      },
      child: Focus(
        autofocus: true,
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: bottom ? Alignment.bottomCenter : Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: bottom ? double.infinity : width,
                maxHeight: size.height - AppDimensions.rdDialogMargin,
              ),
              child: Material(
                color: AppColors.rdSheet,
                clipBehavior: Clip.antiAlias,
                borderRadius: bottom
                    ? const BorderRadius.vertical(top: corner)
                    : const BorderRadius.all(corner),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    head,
                    Flexible(
                      child: SingleChildScrollView(
                        key: ValueKey(bodyKey),
                        padding: EdgeInsets.all(
                          bottom ? AppSpacing.md : AppDimensions.rdTabPad,
                        ),
                        child: body,
                      ),
                    ),
                    ?footer,
                    SizedBox(height: MediaQuery.paddingOf(context).bottom),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le pied blanc d'une fiche, sous un filet.
class ResultsSheetFooter extends StatelessWidget {
  final Widget child;

  const ResultsSheetFooter({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      border: Border(top: BorderSide(color: AppColors.rdNeutralCell)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: child,
    ),
  );
}
