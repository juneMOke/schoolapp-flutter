import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:flutter/material.dart';

/// Obtient la photo du bon (la feuille commune de capture), ou `null`.
typedef ExpenseVoucherCapture =
    Future<CapturedDocument?> Function(BuildContext context);
