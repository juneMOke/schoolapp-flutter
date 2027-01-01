import 'package:school_app_flutter/core/components/popins/kuba_popin_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/claim_sale_receipt_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_sale_detail_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_anomalies_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_sale_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_anomalies_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_level_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_ticket.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre la fiche d'une vente et rend ce qu'elle a changé.
Future<ShopSaleOutcome> openShopSale(
  BuildContext context,
  String saleId,
) async {
  final getIt = GetIt.instance;
  final user = context.read<AuthBloc>().state.user;
  final author = user == null
      ? ''
      : PersonNameFormat.full(
          lastName: user.lastName,
          firstName: user.firstName,
        );
  final labels = boutiqueLevelLabels(
    context.read<AcademicYearContextBloc>().state.context,
  );
  final canDeliver = PermissionGate.allowsAccess(
    context,
    kBoutiqueDeliverAccess,
  );
  final canCancel = PermissionGate.allowsAccess(
    context,
    kBoutiqueSaleCancelAccess,
  );
  final cubit = ShopSaleCubit(
    repository: getIt<ShopDashboardRepository>(),
    deliver: getIt<DeliverSaleItemsUseCase>(),
    saleId: saleId,
    authorName: author.isEmpty ? null : author,
  );
  cubit.load();
  try {
    final outcome = await showKubaPopin<ShopSaleOutcome>(
      context,
      BlocProvider.value(
        value: cubit,
        child: KubaPopinMessages(
          child: ShopSalePopin(
            canDeliver: canDeliver,
            canCancel: canCancel,
            onTicket: (context) => _ticket(context, saleId, labels),
            onReceipt: _receipt,
          ),
        ),
      ),
    );
    return outcome ?? (touched: cubit.state.touched, cancelled: false);
  } finally {
    await cubit.close();
  }
}

/// Le ticket se compose de la vente gardée par l'appareil, une fois son
/// numéro reçu.
Future<void> _ticket(
  BuildContext context,
  String saleId,
  Map<String, String> labels,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final absent = AppLocalizations.of(context)!.shopSaleTicketAbsent;
  final read = await GetIt.instance<GetBoutiqueSaleDetailUseCase>()(saleId);
  final detail = read.fold((_) => null, (value) => value);
  if (detail == null || !detail.hasReceiptNumber) {
    messenger?.showSnackBar(SnackBar(content: Text(absent)));
    return;
  }
  if (!context.mounted) return;
  await posPrintTicket(context, detail.sale, labels);
}

/// Le reçu scellé ; s'il manque encore, on le réclame au serveur.
Future<void> _receipt(BuildContext context, ShopSaleSheet sheet) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final title = l10n.boutiqueSaleDetailReceiptTitle;
  final documentId = sheet.receiptDocumentId;
  if (documentId != null) {
    await showEditiqueRestitutionDialog(
      context,
      type: EditiqueDocumentType.saleReceipt,
      title: title,
      documentId: documentId,
      documentNumber: sheet.receiptNumber,
    );
    return;
  }
  final claimed = await GetIt.instance<ClaimSaleReceiptUseCase>()(sheet.saleId);
  final document = claimed.fold((_) => null, (value) => value);
  if (document == null) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.shopSaleReceiptFailed)),
    );
    return;
  }
  if (!context.mounted) return;
  await showEteeloDocumentViewer(
    context,
    title: title,
    document: PrintableDocument(
      bytes: document.bytes,
      fileName: document.fileName,
      reference: document.documentNumber,
    ),
  );
}

/// La liste des anomalies ; rend la vente à ouvrir, s'il y en a une.
Future<String?> openShopAnomalies(
  BuildContext context,
  String academicYearId,
  ShopPeriod period,
) async {
  final cubit = ShopAnomaliesCubit(GetIt.instance<ShopDashboardRepository>());
  void load() => cubit.load(academicYearId, period);
  load();
  try {
    return await showKubaPopin<String>(
      context,
      BlocProvider.value(
        value: cubit,
        child: ShopAnomaliesPopin(onRetry: load),
      ),
    );
  } finally {
    await cubit.close();
  }
}
