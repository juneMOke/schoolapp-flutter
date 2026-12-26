import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';

/// Validations telle qu'elle vit dans l'adresse : F5 et Précédent rouvrent la
/// même file.
abstract final class ExpenseQueueAddress {
  static const tabParam = 'onglet';
  static const sortParam = 'tri';
  static const visaParam = 'visa';
  static const recentParam = 'recent';
  static const pageParam = 'page';

  static const keys = [tabParam, sortParam, visaParam, recentParam, pageParam];
  static const quietKeys = {pageParam};

  static Map<String, String?> toParams(ExpenseQueueQuestion q, int page) {
    final visa = q.tab == ExpenseQueueTab.visa;
    return {
      tabParam: q.tab.name,
      sortParam: visa || q.sort == ExpenseQueueV2Sort.oldest
          ? null
          : q.sort.name,
      visaParam: visa && q.visa != ExpenseVisaList.toVisa ? q.visa.name : null,
      recentParam: visa && q.recent ? '1' : null,
      pageParam: page > 0 ? '${page + 1}' : null,
    };
  }

  static ExpenseQueueQuestion questionOf(Map<String, String?> v) =>
      ExpenseQueueQuestion(
        tab:
            ExpenseQueueTab.values.asNameMap()[v[tabParam]] ??
            ExpenseQueueTab.requests,
        sort:
            ExpenseQueueV2Sort.values.asNameMap()[v[sortParam]] ??
            ExpenseQueueV2Sort.oldest,
        visa:
            ExpenseVisaList.values.asNameMap()[v[visaParam]] ??
            ExpenseVisaList.toVisa,
        recent: v[recentParam] == '1',
      );

  static int pageOf(Map<String, String?> v) {
    final page = int.tryParse(v[pageParam] ?? '');
    return page != null && page > 1 ? page - 1 : 0;
  }
}
