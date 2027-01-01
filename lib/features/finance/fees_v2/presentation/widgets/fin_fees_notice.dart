import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_currency_order.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le message vert en haut de la page après un enregistrement (M6) : il
/// monte de 10 px, s'annonce, puis disparaît d'un coup. Il dit ce que le
/// serveur a fait aux créances des élèves (U1, U2, U6).
class FinFeesNotice extends StatelessWidget {
  final FeeEditorResult result;

  const FinFeesNotice({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final o = result.outcome;
    final lines = <String>[
      if (result.deleted)
        l10n.finFeesDeleted(result.feeName, result.levelName ?? '')
      else if (result.mode == FeeEditorMode.create)
        l10n.finFeesCreated(result.feeName)
      else
        l10n.finFeesSaved(result.feeName),
      if (o.archived) l10n.finFeesArchived,
      if (o.createdCharges > 0) l10n.finFeesIssued(o.createdCharges),
      if (o.updatedCharges > 0) l10n.finFeesTouched(o.updatedCharges),
      if (FeeCurrencyOrder.entries(o.carriedOver).isNotEmpty)
        l10n.finFeesCarried(FinFeesText.bag(o.carriedOver)),
      if (FeeCurrencyOrder.entries(o.refundsDue).isNotEmpty)
        l10n.finFeesRefunds(FinFeesText.bag(o.refundsDue)),
      if (o.stale) l10n.finFeesNotReread,
    ];
    return EtRiseIn(
      duration: AppMotion.tabContent,
      offset: const Offset(0, AppDimensions.finFeesNoticeRise),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.gestureOkSoft,
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.gestureOk),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.gestureOk,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, line) in lines.indexed)
                      Text(
                        line,
                        style:
                            (i == 0
                                    ? AppTypography.labelLarge
                                    : AppTypography.bodySmall)
                                .copyWith(color: AppColors.vertSavane),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
