import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Ce que les trois bandeaux de la Boutique ajoutent à la marge du socle hors
/// du téléphone, pour retrouver les 28 dp de la maquette.
abstract final class BoutiqueBannerInset {
  static const wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );
}
