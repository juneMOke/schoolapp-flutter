import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les bulletins scellés d'une étape, dans l'ordre du palmarès : place,
/// élève, pourcentage, numéro, date, et « Ouvrir ». En cartes sur téléphone.
class BulletinsTable extends StatelessWidget {
  final List<BulletinScelle> bulletins;

  const BulletinsTable({super.key, required this.bulletins});

  static const _widths = <double?>[
    AppDimensions.bulletinsColPlace,
    null,
    AppDimensions.bulletinsColPercent,
    AppDimensions.bulletinsColNumber,
    AppDimensions.bulletinsColSealedOn,
    AppDimensions.bulletinsColAction,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    return BlocBuilder<BulletinPrintCubit, BulletinPrintState>(
      buildWhen: (previous, current) => previous.busy != current.busy,
      builder: (context, print) => EteeloColumnTable(
        minWidth: AppDimensions.bulletinsTableMinWidth,
        widths: _widths,
        tone: ListingTones.tableTone(AppColors.terreCuite),
        cardsBelow: AppBreakpoints.dataTableCardsMax,
        endAligned: const {2},
        headers: [
          l10n.bulletinsColPlace,
          l10n.bulletinsColStudent,
          l10n.bulletinsColPercent,
          l10n.bulletinsColNumber,
          l10n.bulletinsColSealedOn,
          '',
        ],
        rowCount: bulletins.length,
        row: (context, index) =>
            _row(context, l10n, dates, bulletins[index], print),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    MaterialLocalizations dates,
    BulletinScelle b,
    BulletinPrintState print,
  ) {
    final ranked = b.classe;
    final ink = ranked ? AppColors.bleuProfond : AppColors.textMutedAa;
    final busy = print.busy == BulletinPrintRequest.eleve(b.id);
    return EteeloColumnTableRow(
      widths: _widths,
      cells: [
        _RankBadge(bulletin: b),
        _Name(bulletin: b),
        EteeloOverflowText(
          BulletinsFormat.percent(l10n, b),
          textAlign: TextAlign.end,
          style: EteeloColumnTableRow.figures(color: ink, strong: true),
        ),
        EteeloOverflowText(
          b.numero ?? '',
          style: AppTypography.bodySmall.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        EteeloOverflowText(
          BulletinsFormat.date(dates, b.scelleLe),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Semantics(
            label: l10n.bulletinsOpenA11y(BulletinsFormat.fullName(b)),
            excludeSemantics: true,
            button: true,
            child: EteeloButton.secondary(
              label: l10n.bulletinsOpenBulletin,
              icon: Icons.picture_as_pdf_outlined,
              fullWidth: false,
              isLoading: busy,
              onPressed: print.busy != null
                  ? null
                  : () => context.read<BulletinPrintCubit>().request(
                      BulletinPrintRequest.eleve(b.id),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Name extends StatelessWidget {
  final BulletinScelle bulletin;

  const _Name({required this.bulletin});

  @override
  Widget build(BuildContext context) {
    final others = BulletinsFormat.autresNoms(bulletin);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        EteeloOverflowText(
          BulletinsFormat.nom(bulletin),
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (others != null)
          EteeloOverflowText(
            others,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
      ],
    );
  }
}

class _RankBadge extends StatelessWidget {
  final BulletinScelle bulletin;

  const _RankBadge({required this.bulletin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rang = bulletin.rang;
    final podium = rang != null && rang <= 3;
    final (soft, ink) = rang == null
        ? (AppColors.bulletinUnrankedSoft, AppColors.textSecondary)
        : podium
        ? (AppColors.bulletinPodium, AppColors.blancCasse)
        : (AppColors.bulletinRankSoft, AppColors.bleuProfond);
    return Center(
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.bulletinsRankBadgeMinWidth,
          minHeight: AppDimensions.bulletinsRankBadgeHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
        // Sans `alignment` : un Container aligné prend toute la largeur.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            BulletinsFormat.place(l10n, bulletin),
            style: AppTypography.labelMedium.copyWith(
              color: ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
