import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/deliveries/student_deliveries_cubit.dart';
import 'package:school_app_flutter/features/communication/presentation/helpers/announcement_labels.dart';
import 'package:school_app_flutter/features/communication/presentation/helpers/communication_failure_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un élève a reçu de l'école (Recouvrement v3, § 3.2), du plus récent
/// au plus ancien : les relances d'abord marquées comme telles, et pour chaque
/// tuteur, ce que WhatsApp en a fait. En ligne seulement.
///
/// [cubit] est passé tel quel : la fiche s'ouvre en modale, hors de portée
/// des blocs de la page.
class StudentDeliveriesBlock extends StatelessWidget {
  final StudentDeliveriesCubit cubit;

  const StudentDeliveriesBlock({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: const ValueKey('student-deliveries'),
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingM),
      child: BlocBuilder<StudentDeliveriesCubit, StudentDeliveriesState>(
        bloc: cubit,
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.spacingXS,
          children: [
            Text(
              l10n.communicationDeliveriesTitle,
              style: AppTextStyles.bodyStrong,
            ),
            ...switch (state.status) {
              StudentDeliveriesStatus.idle ||
              StudentDeliveriesStatus.loading => const [
                EteeloSkeletonBox(height: AppDimensions.spacingL),
                EteeloSkeletonBox(height: AppDimensions.spacingL),
              ],
              StudentDeliveriesStatus.failure => [
                _Failure(state: state, onRetry: cubit.retry),
              ],
              StudentDeliveriesStatus.success when state.items.isEmpty => [
                Text(
                  l10n.communicationDeliveriesEmpty,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
              StudentDeliveriesStatus.success => [
                for (final item in state.items) _DeliveryLine(item: item),
                if (state.failure != null)
                  _Failure(state: state, onRetry: cubit.retry)
                else if (state.hasMore)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: EteeloButton.ghost(
                      label: l10n.communicationDeliveriesMore,
                      onPressed: state.loadingMore ? null : cubit.more,
                      isLoading: state.loadingMore,
                      fullWidth: false,
                      size: EteeloButtonSize.compact,
                    ),
                  ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class _DeliveryLine extends StatelessWidget {
  final StudentDelivery item;

  const _DeliveryLine({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.spacingS,
      children: [
        Icon(
          item.reminder ? Icons.payments_outlined : Icons.campaign_outlined,
          size: AppDimensions.communicationInlineIconSize,
          color: item.reminder ? AppColors.error : AppColors.textSecondary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: AppTextStyles.body),
              Text(
                [
                  formatLocalDateTime(item.sentAt),
                  item.reminder
                      ? l10n.communicationDeliveriesReminder
                      : l10n.categoryLabel(item.category),
                ].join(' · '),
                style: muted,
              ),
              for (final g in item.guardians)
                Text(
                  [
                    g.guardianName ?? l10n.communicationDeliveriesParent,
                    switch (g.whatsappStatus) {
                      DeliveryWhatsappStatus.pending =>
                        l10n.communicationDeliveriesWhatsappPending,
                      DeliveryWhatsappStatus.accepted =>
                        l10n.communicationDeliveriesWhatsappAccepted,
                      DeliveryWhatsappStatus.failed =>
                        l10n.communicationDeliveriesWhatsappFailed,
                      null => l10n.communicationDeliveriesPortal,
                    },
                  ].join(' · '),
                  style: muted.copyWith(
                    color: g.whatsappStatus == DeliveryWhatsappStatus.failed
                        ? AppColors.error
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Un échec en une ligne ; jamais « Réessayer » sur un refus de droit.
class _Failure extends StatelessWidget {
  final StudentDeliveriesState state;
  final VoidCallback onRetry;

  const _Failure({required this.state, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.failure;
    if (failure == null) return const SizedBox.shrink();
    final forbidden =
        EteeloErrorType.fromFailure(failure) == EteeloErrorType.forbidden;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppDimensions.spacingS,
      children: [
        Text(
          l10n.failureReason(failure),
          style: AppTextStyles.caption.copyWith(color: AppColors.error),
        ),
        if (!forbidden)
          EteeloButton.ghost(
            label: l10n.communicationRetry,
            onPressed: onRetry,
            fullWidth: false,
            size: EteeloButtonSize.compact,
          ),
      ],
    );
  }
}
