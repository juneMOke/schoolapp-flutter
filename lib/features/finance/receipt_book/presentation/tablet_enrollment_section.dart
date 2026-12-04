import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_panel_card.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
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
    return EteeloPanelCard(
      title: l10n.tabletEnrollmentTitle,
      child: BlocBuilder<TabletEnrollmentCubit, TabletEnrollmentState>(
        builder: (context, state) {
          if (state.loading) return const SizedBox.shrink();
          final enrolled = state.enrollment;
          if (enrolled != null && !enrolled.isRevoked) {
            return Text(
              key: const ValueKey('tablet-enrolled'),
              l10n.tabletEnrollmentDone(enrolled.code, enrolled.label),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            );
          }
          final revokedAt = enrolled?.revokedAt;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                key: revokedAt == null
                    ? null
                    : const ValueKey('tablet-revoked'),
                revokedAt == null
                    ? l10n.tabletEnrollmentNotYet
                    : l10n.tabletEnrollmentRevoked(
                        enrolled!.code,
                        revokedAt.toLocal(),
                      ),
                style: AppTypography.bodySmall.copyWith(
                  color: revokedAt == null
                      ? AppColors.textSecondary
                      : AppColors.error,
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
      ),
      if (state.failure case final failure?) ...[
        const SizedBox(height: AppSpacing.sm),
        Text(
          key: const ValueKey('tablet-enrollment-failure'),
          tabletEnrollmentFailureMessage(l10n, failure),
          style: AppTypography.bodySmall.copyWith(color: AppColors.error),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: EteeloButton.primary(
          label: fresh
              ? l10n.tabletEnrollmentReenrollAction
              : l10n.tabletEnrollmentAction,
          icon: Icons.verified_user_outlined,
          onPressed: state.submitting
              ? null
              : () {
                  final cubit = context.read<TabletEnrollmentCubit>();
                  fresh
                      ? cubit.reenroll(_label.text)
                      : cubit.enroll(_label.text);
                },
          fullWidth: false,
        ),
      ),
    ],
  );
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
