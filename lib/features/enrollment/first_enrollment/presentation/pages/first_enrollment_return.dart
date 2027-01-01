import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le retour de l'assistant vers la liste.
///
/// L'assistant se pose au-dessus de la liste, qui reste montée : en sortir
/// (quel que soit le chemin) relit la liste — un brouillon créé ou une
/// inscription confirmée y apparaît aussitôt. Après une confirmation (I19),
/// la liste dit quelle classe elle montre et éclaire l'élève (M6), une fois.
class FirstEnrollmentReturn {
  final State<StatefulWidget> _owner;
  final FirstEnrollmentListCubit Function() cubit;
  final FirstEnrollmentHighlight highlight;
  GoRouter? _router;
  bool _inAssistant = false;

  FirstEnrollmentReturn(
    this._owner, {
    required this.cubit,
    required this.highlight,
  });

  void attach(GoRouter? router) =>
      _router = router?..routerDelegate.addListener(_onRouteChanged);

  void detach() => _router?.routerDelegate.removeListener(_onRouteChanged);

  void _onRouteChanged() {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    final inAssistant = path == AppRoutesNames.premiereInscriptionAssistant;
    if (_inAssistant && !inAssistant && _owner.mounted) {
      cubit().refresh().then((_) => arrive());
    }
    _inAssistant = inAssistant;
  }

  /// Le message « Classe {classe} affichée, triée par nom. », s'il est
  /// demandé ; puis il est oublié.
  void arrive() {
    if (!_owner.mounted) return;
    final arrival = EnrollmentListLaunch.maybe?.takeFirstEnrollmentArrival();
    if (arrival == null) return;
    final context = _owner.context;
    final l10n = AppLocalizations.of(context)!;
    AppSnackBar.showSuccess(context, l10n.feLevelShown(arrival.levelName));
    final id = arrival.enrollmentId;
    if (id != null) highlight.light([id]);
  }
}
