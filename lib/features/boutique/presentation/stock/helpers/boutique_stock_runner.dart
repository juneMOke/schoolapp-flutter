import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_level_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_sheet_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_rights.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/article_editor_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/article_sheet_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/inventory_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/price_leave_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/price_review_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/reception_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'article touché par un geste, et la teinte de son éclat.
typedef StockGestureOutcome = (String articleId, EtTone tone);

/// Ouvre les fenêtres de la page et rend ce qu'elles ont fait.
abstract final class BoutiqueStockRunner {
  static const _defaultCurrency = 'USD';

  static String? _author(BuildContext context) {
    final user = PermissionGate.maybeBlocOf(context)?.state.user;
    if (user == null) return null;
    final name = '${user.lastName} ${user.firstName}'.trim();
    return name.isEmpty ? null : name;
  }

  static StockGestureCubit _gesture(StockGestureRequest request) =>
      getIt<StockGestureCubit>(param1: request)..loadSuppliers();

  static Future<StockGestureOutcome?> receive(
    BuildContext context,
    StockShelf shelf, {
    BoutiqueArticle? article,
    required bool online,
  }) async {
    final request = StockGestureRequest(
      shelf: shelf,
      reception: true,
      articleId: article?.id,
      canAdjust: false,
      authorName: _author(context),
    );
    final id = await showStockForm<String>(
      context,
      BlocProvider(
        create: (_) => _gesture(request),
        child: ReceptionPopin(online: online),
      ),
    );
    return id == null ? null : (id, EtTone.ok);
  }

  static Future<StockGestureOutcome?> count(
    BuildContext context,
    StockShelf shelf, {
    BoutiqueArticle? article,
    required bool canAdjust,
    required bool online,
  }) async {
    final request = StockGestureRequest(
      shelf: shelf,
      reception: false,
      articleId: article?.id,
      canAdjust: canAdjust,
      authorName: _author(context),
    );
    final done = await showStockForm<(String, bool)>(
      context,
      BlocProvider(
        create: (_) => _gesture(request),
        child: InventoryPopin(online: online),
      ),
    );
    return done == null ? null : (done.$1, done.$2 ? EtTone.warn : EtTone.ok);
  }

  static Future<StockGestureOutcome?> edit(
    BuildContext context,
    StockShelf shelf,
    AcademicYearContext year, {
    BoutiqueArticle? article,
  }) async {
    final request = ArticleEditorRequest(
      article: article,
      academicYearId: year.academicYear.id,
      // Une école vend dans une devise : celle de son catalogue.
      currency:
          article?.currency ??
          shelf.articles.firstOrNull?.currency ??
          _defaultCurrency,
      levelIds: [
        for (final c in year.schoolLevelGroups)
          for (final l in c.levels) l.id,
      ],
      settingsLocked: article != null && shelf.settingsLocked(article),
    );
    final id = await showStockForm<String>(
      context,
      BlocProvider(
        create: (_) => getIt<ArticleEditorCubit>(param1: request)..loadSales(),
        child: ArticleEditorPopin(year: year),
      ),
    );
    return id == null ? null : (id, EtTone.ok);
  }

  /// La fiche (I2), puis le geste qu'elle demande. Fermée sans geste, la
  /// carte s'éclaire en bleu.
  static Future<StockGestureOutcome?> open(
    BuildContext context,
    StockShelf shelf,
    AcademicYearContext year,
    BoutiqueArticle article, {
    required BoutiqueStockRights rights,
    required bool online,
  }) async {
    final movable = rights.canReceive && article.stockTracked && article.active;
    final action = await showKubaPopin<ArticleSheetAction>(
      context,
      BlocProvider(
        create: (_) => getIt<ArticleSheetCubit>()..load(article.id),
        child: ArticleSheetPopin(
          article: article,
          shelf: shelf,
          year: year,
          online: online,
          canReceive: movable,
          canCount:
              movable && (rights.canAdjust || !shelf.needsOpening(article)),
          canManage: rights.canManage,
        ),
      ),
    );
    if (!context.mounted) return null;
    return switch (action) {
      ArticleSheetAction.receive => receive(
        context,
        shelf,
        article: article,
        online: online,
      ),
      ArticleSheetAction.count => count(
        context,
        shelf,
        article: article,
        canAdjust: rights.canAdjust,
        online: online,
      ),
      ArticleSheetAction.edit => edit(context, shelf, year, article: article),
      null => (article.id, EtTone.info),
    };
  }

  /// « Vérifier et enregistrer » : vrai si les prix sont enregistrés.
  static Future<bool> reviewPrices(
    BuildContext context,
    PriceGridCubit grid,
    StockShelf shelf,
    AcademicYearContext year,
  ) async =>
      await showStockForm<bool>(
        context,
        BlocProvider.value(
          value: grid,
          child: PriceReviewPopin(
            shelf: shelf,
            levelNames: boutiqueLevelLabels(year),
            academicYearId: year.academicYear.id,
          ),
        ),
      ) ??
      false;

  /// Vrai si la saisie des prix peut se fermer (rien à perdre, ou perte
  /// acceptée).
  static Future<bool> leavePrices(
    BuildContext context,
    PriceGridCubit grid,
  ) async {
    if (!grid.state.isDirty) return true;
    return await showKubaPopin<bool>(
          context,
          PriceLeavePopin(changes: grid.state.changes.length),
        ) ??
        false;
  }

  /// « Catalogue des prix » (I8).
  static Future<void> print(
    BuildContext context,
    AcademicYearContext year,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await getIt<BoutiqueStockPageRepository>().catalogPdf(
      year.academicYear.id,
    );
    if (!context.mounted) return;
    await result.fold(
      (failure) async => AppSnackBar.showError(context, switch (failure) {
        NetworkFailure() => l10n.boutiqueStockNeedsNetwork,
        UnauthorizedFailure() => l10n.boutiqueStockErrForbidden,
        TooManyRequestsFailure() => l10n.boutiqueStockErrBusy,
        _ => l10n.boutiqueStockErrCatalog,
      }),
      (document) => showDocumentReader(
        context,
        title: l10n.boutiqueStockActionCatalog,
        subtitle: [?document.reference, year.academicYear.name].join(' · '),
        document: document,
      ),
    );
  }
}
