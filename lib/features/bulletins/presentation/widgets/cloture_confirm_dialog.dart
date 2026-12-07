import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_month_close_dialog.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Confirmer une clôture : ce qu'elle émet, ce qu'elle fige, qu'elle ne
/// s'annule pas et combien de temps elle prend. Rend `true` pour clôturer.
Future<bool?> showClotureConfirmDialog(
  BuildContext context, {
  required BulletinUnite unite,
  required String classe,
  required int effectif,
  required bool resume,
}) {
  final l10n = AppLocalizations.of(context)!;
  final label = BulletinsFormat.unite(l10n, unite);
  final title = resume
      ? l10n.bulletinsDialogTitleResume(label, classe)
      : unite.etape
      ? l10n.bulletinsDialogTitleStage(unite.numero, classe)
      : l10n.bulletinsDialogTitlePeriod(label, classe);
  final action = resume
      ? l10n.bulletinsResumeAction
      : unite.etape
      ? l10n.bulletinsCloseStage(unite.numero)
      : l10n.bulletinsClosePeriod(label);
  return showDialog<bool>(
    context: context,
    builder: (_) => PresenceMonthCloseDialog(
      title: title,
      confirmLabel: action,
      irreversibleMessage: l10n.bulletinsDialogIrreversible,
      consequences: [
        (
          text: resume
              ? l10n.bulletinsDialogEmitResume
              : effectif > 0
              ? l10n.bulletinsDialogEmit(effectif)
              : l10n.bulletinsDialogEmitAll,
          icon: Icons.verified_outlined,
        ),
        (
          text: unite.etape
              ? l10n.bulletinsDialogFreezeStages(unite.numero)
              : l10n.bulletinsDialogFreezePeriod(label),
          icon: Icons.edit_off_outlined,
        ),
        (text: l10n.bulletinsDialogWait, icon: Icons.hourglass_bottom),
      ],
    ),
  );
}
