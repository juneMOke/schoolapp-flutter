import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_whatsapp_message.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_payslips_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Les bulletins d'un mois verrouillé, envoyés un à un par WhatsApp.
class PaymentPayslips {
  final BuildContext context;
  final PayrollPaymentsCubit cubit;

  const PaymentPayslips(this.context, this.cubit);

  Future<void> open() => PaymentPayslipsPopin.show(
    context,
    PaymentPayslipsPopin(cubit: cubit, onSend: send),
  );

  /// Ouvre WhatsApp sur le message prérempli ; la trace reste sur la tablette
  /// (A6) — ouvrir n'est pas envoyer.
  Future<void> send(PayrollLine line) async {
    final l10n = AppLocalizations.of(context)!;
    final snapshot = cubit.state.snapshot;
    final view = cubit.state.monthView;
    final phone = PayrollWhatsappMessage.phoneOf(snapshot, line.staffMemberId);
    if (view == null || phone == null) return;
    final uri = PayrollWhatsappMessage.uri(
      phone: phone,
      text: PayrollWhatsappMessage.of(
        l10n,
        line: line,
        settlement: view.settlementOf(line),
        name:
            snapshot.member(line.staffMemberId)?.firstName ??
            cubit.state.nameOf(line.staffMemberId),
        month: PayrollLabels.month(context, line.month),
        school: snapshot.school?.name ?? '',
      ),
    );
    if (!await _launch(uri)) {
      if (context.mounted) {
        AppSnackBar.showError(context, l10n.payrollPaymentsSendFailed);
      }
      return;
    }
    await cubit.month.recordShare(
      line.month,
      line.staffMemberId,
      PayrollShareChannel.whatsapp,
    );
    if (!cubit.isClosed) await cubit.refresh();
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
