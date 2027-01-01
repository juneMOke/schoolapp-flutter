import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_message_host.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Ouvre un lecteur : popin sur la page floutée, au-dessus du menu, ses
/// messages posés sur elle.
Future<void> showReaderWindow(BuildContext context, WidgetBuilder builder) {
  FocusManager.instance.primaryFocus?.unfocus();
  return etShowPopin<void>(
    context,
    (context) =>
        TightTextTheme(child: ReaderMessageHost(child: builder(context))),
    blurred: true,
    overShell: true,
  );
}

/// La fenêtre de lecture d'un papier (maquette Encaissement §21) : l'en-tête,
/// le papier posé sur son bureau, ses réglages à droite ([side]), les gestes
/// au pied. Plein écran sur téléphone, où [side] n'a pas de place.
class ReaderWindow extends StatelessWidget {
  final Widget header;
  final Widget body;
  final Widget? side;
  final Widget footer;

  /// Ctrl+P ; `null` tant qu'il n'y a rien à imprimer.
  final VoidCallback? onPrint;

  const ReaderWindow({
    super.key,
    required this.header,
    required this.body,
    required this.footer,
    this.side,
    this.onPrint,
  });

  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final narrow = isNarrow(context);
    final side = this.side;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const Divider(height: 1, color: AppColors.finReceiptBorder),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: body),
              if (!narrow && side != null)
                Container(
                  width: AppDimensions.finReceiptPreviewSide,
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: AppColors.finReceiptBorder),
                    ),
                  ),
                  child: SingleChildScrollView(child: side),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.finReceiptBorder),
        footer,
      ],
    );
    return PageActionShortcut(
      action: PageAction.print,
      // Jamais nul : le raccourci retiré changerait l'arbre, et la fenêtre
      // repartirait de zéro (zoom perdu, pages redessinées) à chaque
      // impression.
      onInvoke: () => onPrint?.call(),
      isAllowed: () => onPrint != null,
      child: Center(
        child: SizedBox(
          width: narrow
              ? size.width
              : math.min(
                  size.width * AppDimensions.finReceiptPreviewMaxPart,
                  AppDimensions.finReceiptPreviewWidth,
                ),
          height: narrow
              ? size.height
              : math.min(
                  size.height * AppDimensions.finReceiptPreviewMaxPart,
                  AppDimensions.finReceiptPreviewHeight,
                ),
          child: Material(
            color: AppColors.surfaceRaised,
            clipBehavior: Clip.antiAlias,
            borderRadius: narrow ? BorderRadius.zero : AppRadius.brCard,
            child: narrow ? SafeArea(child: content) : content,
          ),
        ),
      ),
    );
  }
}
