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
          if (enrolled != null) {
            return Text(
              key: const ValueKey('tablet-enrolled'),
              l10n.tabletEnrollmentDone(enrolled.code, enrolled.label),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tabletEnrollmentNotYet,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              PermissionGate.access(
                kDeviceEnrollAccess,
                child: _form(context, l10n, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    TabletEnrollmentState state,
  ) => Column(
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
          label: l10n.tabletEnrollmentAction,
          icon: Icons.verified_user_outlined,
          onPressed: state.submitting
              ? null
              : () => context.read<TabletEnrollmentCubit>().enroll(_label.text),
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
