import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/bloc/receipt_presence_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_modal_host.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet.dart';

/// Ouvre la fiche d'un reçu (M6 : popin qui monte de 14 dp, feuille de
/// 40 dp sur téléphone). Rend, à la fermeture, si le versement vient d'y
/// être annulé : l'appelant fait alors clignoter sa ligne en rouge (M8).
Future<ReceiptSheetResult> showReceiptSheet(
  BuildContext context, {
  required ReceiptSheetModel model,
  ReceiptCorrect? onCorrect,
  VoidCallback? onStudentAccount,
}) async {
  var cancelled = false;
  final getIt = GetIt.instance;
  await etShowPopin<void>(
    context,
    (_) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<PaymentReceiptCubit>()..load(model.paymentId),
        ),
        BlocProvider(
          create: (_) => getIt<TicketPrintStatusCubit>()..load(model.paymentId),
        ),
        BlocProvider(create: (_) => getIt<PaymentCorrectionCubit>()),
        BlocProvider(
          create: (_) => getIt<ReceiptPresenceCubit>()..check(model.paymentId),
        ),
      ],
      child: ReceiptModalHost(
        child: ReceiptSheet(
          model: model,
          onCorrect: onCorrect,
          onStudentAccount: onStudentAccount,
          onCancelled: () => cancelled = true,
        ),
      ),
    ),
    // La maquette : toute l'app, barre latérale comprise, floutée derrière.
    blurred: true,
    overShell: true,
  );
  return ReceiptSheetResult(cancelled: cancelled);
}
