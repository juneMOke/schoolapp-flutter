import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';

class ArticleSheetState extends Equatable {
  final bool loading;

  /// `null` après lecture : le serveur n'a pas répondu, la fiche garde les
  /// chiffres de la tablette et le dit.
  final ArticleSheet? sheet;

  const ArticleSheetState({this.loading = true, this.sheet});

  @override
  List<Object?> get props => [loading, sheet];
}

/// Ce que le serveur ajoute à la fiche : le reçu et les ventes de l'année.
class ArticleSheetCubit extends Cubit<ArticleSheetState> {
  final BoutiqueStockPageRepository _repository;

  ArticleSheetCubit(this._repository) : super(const ArticleSheetState());

  Future<void> load(String articleId) async {
    final result = await _repository.sheet(articleId);
    if (isClosed) return;
    emit(
      ArticleSheetState(
        loading: false,
        sheet: result.fold((_) => null, (sheet) => sheet),
      ),
    );
  }
}
