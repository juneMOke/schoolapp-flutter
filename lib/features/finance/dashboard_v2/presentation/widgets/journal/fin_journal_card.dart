import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom de l'élève, barré si le reçu est annulé.
class FinLineName extends StatelessWidget {
  final FinJournalLine line;

  const FinLineName({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    final cancelled = line.isCancelled;
    return Text(
      line.displayName,
      style: AppTypography.labelLarge.copyWith(
        color: cancelled ? AppColors.textMuted : AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        decoration: cancelled ? TextDecoration.lineThrough : null,
      ),
    );
  }
}

/// L'heure de perception, une petite horloge devant (maquette 14).
class FinLineTime extends StatelessWidget {
  final FinJournalLine line;

  const FinLineTime({super.key, required this.line});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.schedule_rounded,
        size: AppDimensions.finDashMethodIcon,
        color: AppColors.textMuted,
      ),
      const SizedBox(width: AppSpacing.xs),
      Text(
        FinDashLabels.time(line.paidAt),
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textMuted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

/// « FA-2026-0139 », en bleu, chiffres tabulaires.
class FinReceiptNumber extends StatelessWidget {
  final FinJournalLine line;

  const FinReceiptNumber({super.key, required this.line});

  static final TextStyle style = AppTypography.bodyMedium.copyWith(
    color: AppColors.bleuProfond,
    fontWeight: FontWeight.w600,
    letterSpacing: AppDimensions.finDashReceiptTracking,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      line.receiptNumber ?? l10n.finDashNoReceiptNumber,
      style: style,
    );
  }
}

/// Une ligne du journal sous 760 (maquette 22) : l'avatar, le nom, la classe
/// et l'encaisseur, le reçu et l'instant ; le montant en haut à droite ; les
/// étiquettes « Réglé » et l'œil en bas.
class FinJournalCard extends StatelessWidget {
  final FinJournalLine line;
  final Map<String, Color> feeColors;
  final VoidCallback onOpen;

  const FinJournalCard({
    super.key,
    required this.line,
    required this.onOpen,
    this.feeColors = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(color: AppColors.textMuted);
    final by = line.collectedBy;
    final sub = [
      ?line.classroom,
      if (by != null) l10n.finDashCollectedByShort(by),
    ].join(' · ');
    final paid = l10n.finDashCardPaidAt(
      FinDashLabels.shortDay(line.paidAt),
      FinDashLabels.time(line.paidAt),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinLineAvatar(line: line),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: AppDimensions.finDashCardInfoFlex,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FinLineName(line: line),
                        if (sub.isNotEmpty) Text(sub, style: muted),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    line.receiptNumber ??
                                    l10n.finDashNoReceiptNumber,
                                style: FinReceiptNumber.style.copyWith(
                                  fontSize: muted.fontSize,
                                ),
                              ),
                              TextSpan(text: ' · $paid'),
                            ],
                          ),
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    flex: AppDimensions.finDashCardAmountFlex,
                    child: FinLineAmount(line: line),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FinFeePills(line: line, colors: feeColors),
                  ),
                  EteeloRowEyeButton(
                    tooltip: l10n.finDashOpenReceipt(line.receiptNumber ?? ''),
                    onPressed: onOpen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
