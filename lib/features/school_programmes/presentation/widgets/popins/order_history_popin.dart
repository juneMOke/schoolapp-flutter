import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/async_popin_body.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui a changé l'ordre, quand, et le mot laissé aux enseignants.
class OrderHistoryPopin extends StatelessWidget {
  final ProgrammeDetail programme;
  final Future<Either<Failure, List<OrderChange>>> Function() read;

  const OrderHistoryPopin({
    super.key,
    required this.programme,
    required this.read,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      overtitle: '${programme.summary.subject}, ${programme.levelName}',
      title: l10n.opgHistory,
      body: AsyncPopinBody(
        read: read,
        builder: (context, changes) => changes.isEmpty
            ? ProgrammeEmptyLine(l10n.opgHistoryEmpty)
            : KubaPopinCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, change) in changes.indexed) ...[
                      if (i > 0) const Divider(height: AppSpacing.xl),
                      Text(
                        change.by == null
                            ? ProgrammeLabels.day(context, change.at)
                            : l10n.opgHistoryBy(
                                ProgrammeLabels.day(context, change.at),
                                change.by!,
                              ),
                        style: AppTypography.titleSmall,
                      ),
                      if (change.message case final message?)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            message,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        KubaButton(
          label: l10n.opgClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
