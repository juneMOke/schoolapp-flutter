import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permission_policy.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_attachment_repository.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef ExpenseAttachmentCapture =
    Future<CapturedDocument?> Function(BuildContext context);

/// Prendre une pièce facultative et la mettre en file.
abstract final class ExpenseAttachments {
  /// `null` quand la session ou le poste ne peut pas joindre : la zone
  /// disparaît plutôt que d'offrir un bouton sans effet.
  static ExpenseAttachmentCapture? captureFor(
    BuildContext context,
    String Function(AppLocalizations l10n) title,
  ) {
    final allowed = canAccess(
      requires: kExpenseAttachAccess.requires,
      permissions: PermissionGate.maybeBlocOf(context)?.state.permissions,
    );
    final di = GetIt.instance;
    if (!allowed ||
        !di.isRegistered<DocumentCaptureFlow>() ||
        !di.isRegistered<ExpenseAttachmentRepository>()) {
      return null;
    }
    return (context) => di<DocumentCaptureFlow>().run(
      context,
      title: title(AppLocalizations.of(context)!),
      policy: DocumentCapturePolicy.expenseAttachment,
    );
  }

  /// Joint [document] à une dépense déjà écrite. Un échec se dit, mais ne
  /// défait rien : la dépense et son paiement tiennent sans la pièce.
  static Future<bool> attach(
    BuildContext context, {
    required String expenseId,
    required ExpenseAttachmentKind kind,
    required CapturedDocument document,
  }) async {
    final result = await GetIt.instance<ExpenseAttachmentRepository>().attach(
      expenseId,
      kind,
      document,
    );
    if (result.isLeft() && context.mounted) {
      AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.depAttachFailed,
      );
    }
    return result.isRight();
  }
}
