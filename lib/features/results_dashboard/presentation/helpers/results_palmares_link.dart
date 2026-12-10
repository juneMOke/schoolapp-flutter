import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ouvre la page Palmarès sur [question] (I12) : même périmètre, même
/// période que le tableau de bord.
void openPalmaresPage(BuildContext context, ResultsQuestion question) {
  final params = PalmaresPageAddress(question: question).toParams();
  context.go(
    Uri(
      path: AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsPalmaresId),
      queryParameters: {
        for (final e in params.entries)
          if (e.value != null) e.key: e.value,
      },
    ).toString(),
  );
}
