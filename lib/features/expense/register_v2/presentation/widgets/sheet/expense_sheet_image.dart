import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Une pièce photographiée, en grand et agrandissable.
abstract final class ExpenseSheetImage {
  static Future<void> show(
    BuildContext context, {
    required String eyebrow,
    required String title,
    required Uint8List bytes,
  }) => showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (context) => EteeloAdaptiveDialog(
      maxWidth: AppDimensions.depSheetMaxWidth,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: EteeloDialogBody(
        header: EteeloDialogDarkHeader(
          eyebrow: eyebrow,
          title: title,
          onClose: () => Navigator.of(context).pop(),
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: InteractiveViewer(
            child: Image.memory(
              bytes,
              fit: BoxFit.contain,
              semanticLabel: title,
              errorBuilder: (_, _, _) =>
                  const Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
        footer: const [],
      ),
    ),
  );
}
