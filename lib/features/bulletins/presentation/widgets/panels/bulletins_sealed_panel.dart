import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_rich_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Bulletins scellés » (R7) : la remise aux familles, la plage des numéros,
/// et comment on corrige une note.
class BulletinsSealedPanel extends StatelessWidget {
  final BulletinUnite unite;
  final List<BulletinScelle> bulletins;
  final VoidCallback onDashboard;

  const BulletinsSealedPanel({
    super.key,
    required this.unite,
    required this.bulletins,
    required this.onDashboard,
  });

  /// La plage « N° premier à dernier », dans l'ordre des numéros.
  static (String, String)? range(List<BulletinScelle> bulletins) {
    final numbers = bulletins.map((b) => b.numero).whereType<String>().toList()
      ..sort();
    return numbers.isEmpty ? null : (numbers.first, numbers.last);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = unite.scelleLe ?? bulletins.firstOrNull?.scelleLe;
    final delivery = _delivery(l10n);
    final help = _help(l10n);
    return ResultsBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            icon: Icons.lock_outline_rounded,
            ink: AppColors.vertSavane,
            soft: AppColors.rtbClosedSoft,
            line: AppColors.rdReadyLine,
            title: l10n.bulletinsSealedTitle(
              BulletinsFormat.unite(l10n, unite),
            ),
            subtitle: l10n.bulletinsSealedSubtitle(
              BulletinsFormat.day(date),
              bulletins.length,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth < AppBreakpoints.bulletinsTableMin
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppDimensions.rdTabPad,
                    children: [delivery, help],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimensions.rdTabPad,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.tight),
                          child: delivery,
                        ),
                      ),
                      Expanded(flex: 5, child: help),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _delivery(AppLocalizations l10n) {
    final total = bulletins.length;
    final delivered = bulletins.where((b) => b.remis).length;
    final visible = bulletins.where((b) => b.visibleParents).length;
    final span = range(bulletins);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.rdFriseGap,
          runSpacing: AppSpacing.sm,
          children: [
            BulletinsPill.delivered(
              label: '${l10n.bulletinsRemiseDelivered} · $delivered',
            ),
            BulletinsPill.visible(label: '${l10n.bulletinsVisible} · $visible'),
            BulletinsPill.pending(
              label: '${l10n.bulletinsRemisePending} · ${total - delivered}',
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.rdFriseGap),
        ResultsGauge(
          percent: total == 0 ? null : 100 * delivered / total,
          color: AppColors.rdReady,
          track: AppColors.rdNeutralSoft,
          height: AppDimensions.buGauge,
          roundEnd: true,
        ),
        if (span != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            span.$1 == span.$2
                ? l10n.bulletinsSealedNumber(span.$1)
                : l10n.bulletinsSealedRange(span.$1, span.$2),
            style: AppTypography.rdCardNote.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ],
    );
  }

  Widget _help(AppLocalizations l10n) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.bulHelpSurface,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppDimensions.rdFriseGap,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: AppSpacing.lg,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppDimensions.rdTabGap),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.bulletinsSealedHelpLead),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: Semantics(
                      link: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onDashboard,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          // Le paragraphe agrandit déjà ce texte.
                          child: Text(
                            l10n.bulletinsSealedHelpLink,
                            textScaler: TextScaler.noScaling,
                            style: AppTypography.rdCardNote.copyWith(
                              color: AppColors.bleuArdoise,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...BulletinsRichText.spans(l10n.bulletinsSealedHelpTail),
                ],
              ),
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
