import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';

/// Un ton de la trésorerie : l'encre, le fond clair, la bordure.
typedef TreasuryTone = ({Color ink, Color soft, Color border});

/// Les couleurs de la trésorerie, composées une fois (spec §05). La colonne
/// « Usage » de la spec dit quand chacune s'applique : une caisse en dollars
/// est bleue partout, l'ouverture terre cuite partout, les entrées vertes,
/// les sorties rouges.
abstract final class TreasuryTones {
  static const TreasuryTone opening = (
    ink: AppColors.treasuryOpeningInk,
    soft: AppColors.treasuryOpeningSoft,
    border: AppColors.treasuryOpeningBorder,
  );
  static const TreasuryTone inflow = (
    ink: AppColors.treasuryCdfInk,
    soft: AppColors.treasuryCdfSoft,
    border: AppColors.treasuryCdfBorder,
  );
  static const TreasuryTone outflow = (
    ink: AppColors.treasuryOutflowInk,
    soft: AppColors.treasuryOutflowSoft,
    border: AppColors.treasuryOutflowBorder,
  );
  static const TreasuryTone pending = (
    ink: AppColors.treasuryPendingInk,
    soft: AppColors.treasuryPendingSoft,
    border: AppColors.treasuryPendingBorder,
  );
  static const TreasuryTone neutral = (
    ink: AppColors.textSecondary,
    soft: AppColors.surfaceAlt,
    border: AppColors.border,
  );

  /// Ce qui est propre à une caisse : sa courbe, son encadré, sa pastille.
  static TreasuryTone currency(TreasuryCurrency currency) => switch (currency) {
    TreasuryCurrency.usd => (
      ink: AppColors.treasuryUsdInk,
      soft: AppColors.treasuryUsdSoft,
      border: AppColors.treasuryUsdBorder,
    ),
    TreasuryCurrency.cdf => (
      ink: AppColors.treasuryCdfInk,
      soft: AppColors.treasuryCdfSoft,
      border: AppColors.treasuryCdfBorder,
    ),
  };

  /// Le fond des cartes de caisse et des boîtes d'icône de devise : 125°,
  /// arrêts à 0, 70 et 100 %.
  static LinearGradient gradient(TreasuryCurrency currency) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: const [0, 0.7, 1],
    colors: switch (currency) {
      TreasuryCurrency.usd => const [
        AppColors.treasuryUsdDeep,
        AppColors.treasuryUsdMid,
        AppColors.treasuryUsdEnd,
      ],
      TreasuryCurrency.cdf => const [
        AppColors.treasuryCdfDeep,
        AppColors.treasuryCdfMid,
        AppColors.treasuryCdfEnd,
      ],
    },
  );

  /// Les tableaux (rapports, jour par jour) : l'en-tête clair des écrans de
  /// la v2, zébrure à peine posée.
  static DataTableTone get table => ListingTones.financeTable;

  /// Le même contrôle sur téléphone : les cinq périodes tiennent de front.
  static SegmentedTabFilterStyle filterOf({required bool short}) =>
      short ? _filterShort : filter;

  /// Le contrôle segmenté des périodes, des rapports et des vues : rail gris,
  /// choix actif en blanc, icône terre cuite (v2.1).
  static const SegmentedTabFilterStyle filter = SegmentedTabFilterStyle(
    backgroundColor: AppColors.finFeesDateSoft,
    borderColor: AppColors.finFeesDateSoft,
    borderRadius: AppDimensions.treasuryFilterRadius,
    containerHeight: null,
    itemHeight: AppDimensions.treasuryFilterItemHeight,
    itemBorderRadius: AppDimensions.treasuryFilterItemRadius,
    itemPadding: EdgeInsets.symmetric(
      horizontal: AppDimensions.treasuryFilterItemPaddingH,
    ),
    itemContentGap: AppSpacing.tight,
    selectedBackgroundColor: AppColors.surfaceRaised,
    selectedForegroundColor: AppColors.financeInk,
    selectedIconColor: AppColors.terreCuite,
    selectedShadow: AppElevation.shadowKpi,
    minimumTapTarget: AppDimensions.minTouchTarget,
  );

  static const SegmentedTabFilterStyle _filterShort = SegmentedTabFilterStyle(
    backgroundColor: AppColors.finFeesDateSoft,
    borderColor: AppColors.finFeesDateSoft,
    borderRadius: AppDimensions.treasuryFilterRadius,
    containerHeight: null,
    itemHeight: AppDimensions.treasuryFilterItemHeight,
    itemBorderRadius: AppDimensions.treasuryFilterItemRadius,
    itemPadding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    itemContentGap: AppSpacing.tight,
    selectedBackgroundColor: AppColors.surfaceRaised,
    selectedForegroundColor: AppColors.financeInk,
    selectedIconColor: AppColors.terreCuite,
    selectedShadow: AppElevation.shadowKpi,
    minimumTapTarget: AppDimensions.minTouchTarget,
  );

  /// L'ombre des cartes et panneaux blancs.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: AppColors.treasuryCardShadow,
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
  ];

  /// L'ombre des cartes de caisse.
  static const List<BoxShadow> registerShadow = [
    BoxShadow(
      color: AppColors.treasuryRegisterShadow,
      offset: Offset(0, 14),
      blurRadius: 30,
      spreadRadius: -20,
    ),
  ];
}
