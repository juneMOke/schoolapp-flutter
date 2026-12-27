import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Entre dans [schoolId], sur [landing] ou sur son accueil. Rien ne change tant
/// que l'école n'est pas prête : en cas de refus, on reste où l'on est et le
/// motif se dit.
Future<void> openSchool(
  BuildContext context,
  String schoolId, {
  String? landing,
}) async {
  final auth = context.read<AuthBloc>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final result = await context.read<MySchoolsCubit>().prepareEntry(schoolId);
  result?.fold(
    (failure) => messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(openFailureText(failure, l10n)))),
    (entry) => auth.add(AuthSchoolEntered(entry, landing: landing)),
  );
}

String openFailureText(Failure failure, AppLocalizations l10n) =>
    switch (failure) {
      SchoolNotOnDeviceFailure() => l10n.msOpenNotOnDevice,
      SchoolAccessRevokedFailure() => l10n.msOpenRevoked,
      _ => l10n.msOpenFailed,
    };

/// Peut-on quitter l'école ouverte ? Une saisie en cours pose sa question
/// (l'annuler la garde) ; puis les envois en attente tentent de partir, et ceux
/// qui restent s'annoncent : ils attendront le retour dans l'école.
Future<bool> mayLeaveSchool(BuildContext context) async {
  if (!await RouteExitGuard.mayLeave(context) || !context.mounted) return false;
  final left = await context.read<MySchoolsCubit>().sendPending();
  if (!context.mounted) return false;
  if (left == 0) return true;
  final l10n = AppLocalizations.of(context)!;
  return showAppConfirmationDialog(
    context: context,
    title: l10n.msPendingTitle,
    message: l10n.msPendingBody(left),
    confirmLabel: l10n.msPendingLeave,
    cancelLabel: l10n.msPendingStay,
    headerIcon: Icons.cloud_upload_outlined,
  );
}
