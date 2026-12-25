import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ouvre le Registre depuis une autre page du module. Ce qu'il doit montrer
/// passe par `ExpenseRegisterMemory`, pas par la route.
void openExpenseRegister(BuildContext context, {required String title}) =>
    _open(
      context,
      subMenuId: MenuConstants.expenseRegisterId,
      route: AppRoutesNames.expenseRegister,
      title: title,
    );

/// Ouvre Validations, sur l'onglet retenu par `ExpenseRegisterMemory`.
void openExpenseQueue(BuildContext context, {required String title}) => _open(
  context,
  subMenuId: MenuConstants.expenseQueueId,
  route: AppRoutesNames.expenseQueue,
  title: title,
);

void openExpenseSalaries(BuildContext context, {required String title}) =>
    _open(
      context,
      subMenuId: MenuConstants.expenseSalariesId,
      route: AppRoutesNames.expenseSalaries,
      title: title,
    );

/// Dans la coquille, par la navigation interne ; hors coquille (route
/// directe), par l'adresse.
void _open(
  BuildContext context, {
  required String subMenuId,
  required String route,
  required String title,
}) {
  NavigationBloc? navigation;
  try {
    navigation = context.read<NavigationBloc>();
  } on ProviderNotFoundException {
    navigation = null;
  }
  if (navigation != null) {
    navigation.add(
      SubMenuItemSelected(
        menuId: MenuConstants.expenseMenuId,
        subMenuId: subMenuId,
        title: title,
      ),
    );
    return;
  }
  GoRouter.maybeOf(context)?.go(route);
}
