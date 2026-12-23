import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bouton de fermeture d'un en-tête sombre : 38 à l'œil, 48 au doigt.
class ResultsBoardClose extends StatelessWidget {
  const ResultsBoardClose({super.key});

  @override
  Widget build(BuildContext context) {
    final side = pointerTarget(context, AppDimensions.rdDialogClose);
    return Transform.translate(
      offset: Offset(0, (AppDimensions.rdDialogClose - side) / 2),
      child: IconButton(
        tooltip: AppLocalizations.of(context)!.rdClose,
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.of(context).maybePop(),
        style: IconButton.styleFrom(
          fixedSize: Size.square(side),
          minimumSize: Size.square(side),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Container(
          width: AppDimensions.rdDialogClose,
          height: AppDimensions.rdDialogClose,
          decoration: const BoxDecoration(
            color: AppColors.kubaBannerTile,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.close_rounded,
            size: AppDimensions.rdTabIcon,
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
    );
  }
}
