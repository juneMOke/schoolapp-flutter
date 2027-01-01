import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/boutique/data/ticket/sale_ticket_composer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/domain/ticket/sale_ticket_text_layout.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/mark_sale_ticket_printed_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/ticket/sale_ticket_labels_factory.dart';
import 'package:school_app_flutter/features/boutique/presentation/ticket/sale_ticket_print_flow.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le ticket à montrer ; `null` : il n'a pas pu être composé.
Future<List<TicketLine>?> posTicketOf(
  AppLocalizations l10n,
  RecordedSale sale,
  Map<String, String> levelLabels,
) async {
  final built = await getIt<SaleTicketComposer>().compose(
    sale,
    labels: saleTicketLabelsOf(l10n),
    levelLabels: levelLabels,
    sizeText: (size) => articleSizeText(l10n, size),
    pendingNumber: l10n.boutiquePosTicketPending,
  );
  return built.fold((_) => null, SaleTicketTextLayout.renderRich);
}

Future<void> posPrintTicket(
  BuildContext context,
  RecordedSale sale,
  Map<String, String> levelLabels,
) async {
  final printed = await printSaleTicket(
    context,
    sale: sale,
    levelLabels: levelLabels,
    messenger: ScaffoldMessenger.maybeOf(context),
  );
  if (printed) await getIt<MarkSaleTicketPrintedUseCase>()(sale.id);
}
