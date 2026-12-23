import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le × carré d'une fenêtre : [size] dp à l'œil, 48 dp sous le doigt.
class ReceiptSquareClose extends StatelessWidget {
  final VoidCallback onClose;
  final Color fill;
  final Color ink;
  final Color? border;
  final double size;

  const ReceiptSquareClose({
    super.key,
    required this.onClose,
    required this.fill,
    required this.ink,
    required this.size,
    this.border,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.finDashClose,
    onPressed: onClose,
    style: IconButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: ink,
      padding: EdgeInsets.zero,
      fixedSize: Size.square(size),
      minimumSize: Size.square(size),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      side: border == null ? null : BorderSide(color: border!),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
    ),
    icon: const Icon(Icons.close_rounded, size: AppDimensions.finReceiptHeadH),
  );
}
