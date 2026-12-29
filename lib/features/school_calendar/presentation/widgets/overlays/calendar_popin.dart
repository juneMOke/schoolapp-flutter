import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_overlay_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une fenêtre de la liste des calendriers : en-tête sombre, corps défilant,
/// gestes à droite ; feuille du bas sous 760. L'envoi se fait dedans : elle
/// se verrouille, dit l'échec, puis la réussite ([done]) avant de se fermer.
class CalendarPopin extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget body;
  final List<Widget> actions;
  final double maxWidth;

  /// Ctrl+Entrée ; `null` : inactif, comme son bouton.
  final VoidCallback? onSubmit;

  /// Un envoi part : la fenêtre ne se ferme pas.
  final bool busy;

  /// L'envoi a échoué : la raison, au-dessus des gestes.
  final String? error;

  /// La réussite, montrée un instant avant la fermeture.
  final EtConfirmOverlay? done;

  const CalendarPopin({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.actions,
    required this.maxWidth,
    this.onSubmit,
    this.busy = false,
    this.error,
    this.done,
  });

  static Future<T?> show<T>(BuildContext context, Widget popin) =>
      etShowPopin<T>(context, (_) => popin);

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final sheet = window.width < AppBreakpoints.adaptiveSheetDialogMin;
    final locked = busy || done != null;
    final pad = sheet ? AppSpacing.lg : AppSpacing.stepCardHeaderV;
    final radius = sheet
        ? const BorderRadius.vertical(top: AppRadius.card)
        : AppRadius.brLg;
    final content = EteeloDialogBody(
      minPinnedHeight: AppDimensions.agdCalPopinPinnedMin,
      header: CalendarOverlayHeader(
        eyebrow: eyebrow,
        title: title,
        sheet: sheet,
        onClose: () {
          if (!locked) Navigator.of(context).pop();
        },
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
        child: body,
      ),
      footer: [
        if (error case final message?)
          Padding(
            padding: EdgeInsets.fromLTRB(pad, AppSpacing.md, pad, 0),
            child: Semantics(
              liveRegion: true,
              child: EteeloNotice.tinted(
                message: message,
                icon: Icons.error_outline_rounded,
                ink: AppColors.error,
                background: AppColors.feeStatusDueSoft,
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.all(pad),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: actions,
            ),
          ),
        ),
      ],
    );
    return PopScope(
      canPop: !locked,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: sheet ? Alignment.bottomCenter : Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: sheet ? double.infinity : maxWidth,
              maxHeight: window.height * AppDimensions.agdCalPopinMaxPart,
            ),
            child: Material(
              color: AppColors.surface,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FocusScope(
                    autofocus: true,
                    child: EteeloSubmitShortcut(
                      onSubmit: locked ? null : onSubmit,
                      child: content,
                    ),
                  ),
                  if (done case final overlay?) Positioned.fill(child: overlay),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Annuler » d'une fenêtre, éteint pendant l'envoi.
class CalendarPopinCancel extends StatelessWidget {
  final bool enabled;
  final String? label;

  const CalendarPopinCancel({super.key, this.enabled = true, this.label});

  @override
  Widget build(BuildContext context) => EteeloButton.ghost(
    label: label ?? AppLocalizations.of(context)!.schoolCalendarFormCancel,
    fullWidth: false,
    size: EteeloButtonSize.regular,
    onPressed: enabled ? () => Navigator.of(context).pop() : null,
  );
}

/// Pourquoi un geste en ligne a échoué : le refus du serveur, sinon le
/// réseau, la session, le droit, ou une panne.
String calendarGestureFailure(AppLocalizations l10n, Failure failure) {
  if (failure is CalendarRefusalFailure) {
    return CalendarLabels.failure(l10n, failure);
  }
  return switch (EteeloErrorType.fromFailure(failure)) {
    EteeloErrorType.network => l10n.agdCalFailNetwork,
    EteeloErrorType.unauthorized => l10n.agdCalFailSession,
    EteeloErrorType.forbidden => l10n.agdCalFailForbidden,
    _ => l10n.agdCalFailServer,
  };
}
