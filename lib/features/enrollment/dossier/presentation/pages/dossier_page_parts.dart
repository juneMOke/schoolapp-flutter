import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_edit_flow.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_edit_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre basse de la modification : sombre pour « Modifier le dossier »
/// (R6), compacte pour une section seule sous 976 (ses boutons y vivent).
class DossierPageEditBar extends StatelessWidget {
  final DossierEditState edit;
  final DossierLayout layout;
  final DossierEditFlow flow;
  final bool all;

  const DossierPageEditBar({
    super.key,
    required this.edit,
    required this.layout,
    required this.flow,
    required this.all,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final single = edit.single;
    return DossierEditBar(
      key: ValueKey(all),
      label: all ? l10n.pdEditBarCount(edit.open.length) : null,
      saveLabel: all && !layout.phone ? l10n.pdSaveAll : null,
      compact: layout.phone || !all,
      saving: edit.saving,
      retry: edit.error?.kind == DossierEditErrorKind.failed,
      onCancel: all || single == null
          ? flow.cancelAll
          : () => flow.cancel(single),
      onSave: all || single == null ? flow.saveAll : () => flow.save(single),
    );
  }
}

/// La frappe ne reconstruit pas la page : seuls l'ouverture, le « modifié »,
/// l'enregistrement et ses refus la touchent.
bool dossierPageRebuilds(DossierEditState a, DossierEditState b) =>
    a.open != b.open ||
    a.all != b.all ||
    a.status != b.status ||
    a.error != b.error ||
    a.savedTick != b.savedTick;

/// La sortie gardée (R8, I8), y compris Précédent du navigateur et, sur le
/// web, la fermeture de l'onglet ou F5 : relue à chaque « modifié », pour
/// que la confirmation du navigateur s'arme dès la première frappe.
class DossierExitGuard extends StatelessWidget {
  final DossierEditCubit edit;
  final Future<bool> Function() confirmExit;
  final Widget child;

  const DossierExitGuard({
    super.key,
    required this.edit,
    required this.confirmExit,
    required this.child,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DossierEditCubit, DossierEditState>(
        bloc: edit,
        buildWhen: (a, b) =>
            a.hasChanges != b.hasChanges || a.saving != b.saving,
        builder: (context, _) => RouteExitGuard(
          isBusy: () => edit.state.saving,
          hasUnsavedWork: () => edit.state.hasChanges,
          confirmExit: confirmExit,
          child: child,
        ),
      );
}
