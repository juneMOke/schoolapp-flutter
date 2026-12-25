import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le cadre des fenêtres salaires : bandeau sombre, corps défilant, pied, et
/// le tampon qui confirme le geste par-dessus.
class SalaryDialogFrame extends StatelessWidget {
  final double maxWidth;
  final String eyebrow;
  final String title;
  final Widget? headerBottom;
  final Widget body;
  final List<Widget> actions;

  /// À gauche du pied : un lien, un total.
  final Widget? leading;

  /// Le tampon « Versé · {montant} ».
  final Widget? overlay;

  const SalaryDialogFrame({
    super.key,
    required this.maxWidth,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.actions,
    this.headerBottom,
    this.leading,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) => EteeloAdaptiveDialog(
    maxWidth: maxWidth,
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.all(AppSpacing.lg),
    child: Stack(
      children: [
        EteeloDialogBody(
          header: EteeloDialogDarkHeader(
            eyebrow: eyebrow,
            uppercaseEyebrow: false,
            title: title,
            titleMaxLines: 2,
            onClose: () => Navigator.of(context).pop(),
            bottom: headerBottom,
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: body,
          ),
          footer: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: leading == null
                      ? WrapAlignment.end
                      : WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ?leading,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: actions,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (overlay case final overlay?) Positioned.fill(child: overlay),
      ],
    ),
  );
}
