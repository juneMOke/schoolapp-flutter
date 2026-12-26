import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Une pièce photographiée, en grand et agrandissable.
abstract final class ExpenseSheetImage {
  static Future<void> show(
    BuildContext context, {
    required String eyebrow,
    required String title,
    required Uint8List bytes,
  }) => showExpenseDialog<void>(
    context: context,
    builder: (context) => ExpenseDialogFrame(
      maxWidth: AppDimensions.depSheetMaxWidth,
      header: ExpenseDialogHeader(
        eyebrow: eyebrow,
        title: title,
        onClose: () => Navigator.of(context).pop(),
      ),
      body: InteractiveViewer(
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          semanticLabel: title,
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.broken_image_outlined)),
        ),
      ),
    ),
  );
}
