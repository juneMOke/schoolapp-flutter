import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_panel.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_notice.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_book_refusal.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Carnet de reçus » sur la page de l'imprimante de tickets : la tablette
/// dit si elle est enregistrée, et la direction l'enregistre (audit FAC-01).
/// Révoquée (ou son id déjà pris), la direction la réenregistre : nouvelle
/// clé, nouveau code de caisse.
class TabletEnrollmentSection extends StatefulWidget {
  const TabletEnrollmentSection({super.key});

  @override
  State<TabletEnrollmentSection> createState() =>
      _TabletEnrollmentSectionState();
}

class _TabletEnrollmentSectionState extends State<TabletEnrollmentSection> {
  final _label = TextEditingController();

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FinFeesPanel(
      icon: Icons.receipt_long_outlined,
      title: l10n.tabletEnrollmentTitle,
      subtitle: l10n.finPrinterBookPanelHint,
      child: BlocBuilder<TabletEnrollmentCubit, TabletEnrollmentState>(
        builder: (context, state) {
          if (state.loading) {
            return const EteeloSkeletonBox(
              height: AppDimensions.minTouchTarget,
            );
          }
          final enrolled = state.enrollment;
          if (enrolled != null && !enrolled.isRevoked) {
            return TicketPrinterNotice(
              key: const ValueKey('tablet-enrolled'),
              tone: EtTone.ok,
              icon: Icons.verified_outlined,
              text: l10n.tabletEnrollmentDone(enrolled.code, enrolled.label),
            );
          }
          final revokedAt = enrolled?.revokedAt;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TicketPrinterNotice(
                key: revokedAt == null
                    ? null
                    : const ValueKey('tablet-revoked'),
                tone: revokedAt == null ? EtTone.info : EtTone.danger,
                icon: revokedAt == null
                    ? Icons.info_outline_rounded
                    : Icons.block_rounded,
                text: revokedAt == null
                    ? l10n.tabletEnrollmentNotYet
                    : l10n.tabletEnrollmentRevoked(
                        enrolled!.code,
                        revokedAt.toLocal(),
                      ),
              ),
              PermissionGate.access(
                kDeviceEnrollAccess,
                child: _form(
                  context,
                  l10n,
                  state,
                  fresh: revokedAt != null || _idTaken(state.failure),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// L'id de cette génération est déjà pris : seule une génération neuve
  /// peut s'enregistrer.
  static bool _idTaken(Failure? failure) =>
      failure is ReceiptBookRefusalFailure &&
      failure.refusal == ReceiptBookRefusal.deviceIdConflict;

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    TabletEnrollmentState state, {
    required bool fresh,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: AppSpacing.md),
      EteeloTextInput(
        controller: _label,
        label: l10n.tabletEnrollmentLabel,
        placeholder: l10n.tabletEnrollmentLabelHint,
        enabled: !state.submitting,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(state, fresh),
      ),
      if (state.failure case final failure?) ...[
        const SizedBox(height: AppSpacing.sm),
        EtShake(
          attempt: 0,
          child: TicketPrinterNotice(
            key: const ValueKey('tablet-enrollment-failure'),
            tone: EtTone.danger,
            icon: Icons.error_outline_rounded,
            text: tabletEnrollmentFailureMessage(l10n, failure),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      Align(
        alignment: AlignmentDirectional.centerStart,
        // Sans nom de caisse, il n'y a rien à enregistrer.
        child: ValueListenableBuilder(
          valueListenable: _label,
          builder: (context, value, _) => ReaderButton(
            label: fresh
                ? l10n.tabletEnrollmentReenrollAction
                : l10n.tabletEnrollmentAction,
            icon: Icons.verified_user_outlined,
            tone: ReaderButtonTone.primary,
            busy: state.submitting,
            onPressed: state.submitting || value.text.trim().isEmpty
                ? null
                : () => _submit(state, fresh),
          ),
        ),
      ),
    ],
  );

  void _submit(TabletEnrollmentState state, bool fresh) {
    if (state.submitting) return;
    final cubit = context.read<TabletEnrollmentCubit>();
    fresh ? cubit.reenroll(_label.text) : cubit.enroll(_label.text);
  }
}

/// Le refus, dans la langue de l'écran.
String tabletEnrollmentFailureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      ReceiptBookRefusalFailure(refusal: ReceiptBookRefusal.deviceIdConflict) =>
        l10n.tabletEnrollmentRefusedIdConflict,
      ReceiptBookRefusalFailure(refusal: ReceiptBookRefusal.publicKeyTaken) =>
        l10n.tabletEnrollmentRefusedKeyTaken,
      ReceiptBookRefusalFailure(refusal: ReceiptBookRefusal.invalidPublicKey) =>
        l10n.tabletEnrollmentRefusedInvalidKey,
      NetworkFailure() => l10n.tabletEnrollmentOffline,
      _ => l10n.tabletEnrollmentFailed,
    };
