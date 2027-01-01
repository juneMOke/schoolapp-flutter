import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rang en toutes lettres : « 1er », « 7e ex », « NC ».
String bulletinRank(AppLocalizations l10n, BulletinRow row) {
  final place = row.place;
  if (place == null) return l10n.bulletinsUnrankedShort;
  final rank = l10n.bulletinsRank(place);
  return row.exAequo ? l10n.bulletinsRankTied(rank) : rank;
}

/// Ce qu'on lit sous le nom : la mention, « Sous le seuil », « Non classé ».
String bulletinMention(AppLocalizations l10n, BulletinRow row, int? seuil) {
  final percent = row.pourcentage;
  if (!row.classe || percent == null) return l10n.bulletinsNotRanked;
  if (seuil != null && percent < seuil) return l10n.rclBelowThreshold;
  final mention = row.mention;
  return mention == null ? '' : ResultsMentionLook.label(l10n, mention);
}

/// L'avatar d'une ligne ou d'un aperçu.
class BulletinAvatar extends StatelessWidget {
  final BulletinRow row;
  final double size;

  const BulletinAvatar({
    super.key,
    required this.row,
    this.size = AppDimensions.buAvatar,
  });

  @override
  Widget build(BuildContext context) => PersonAvatar(
    firstName: row.prenom ?? '',
    lastName: row.nom,
    personId: row.studentId ?? row.key,
    studentPhotoOf: row.studentId,
    size: size,
  );
}

/// Le pourcentage, rouge sous le seuil ; « — » non classé.
class BulletinPercent extends StatelessWidget {
  final BulletinRow row;
  final int? seuil;

  const BulletinPercent({super.key, required this.row, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final value = row.pourcentage;
    final below = value != null && seuil != null && value < seuil!;
    return Text(
      value == null
          ? BulletinsFormat.dash
          : AppLocalizations.of(
              context,
            )!.rclPercent(ResultsFormat.rate(value, seuil ?? 0)),
      maxLines: 1,
      textAlign: TextAlign.end,
      style: AppTypography.titleMedium.copyWith(
        letterSpacing: 0,
        fontWeight: value == null ? FontWeight.w400 : FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: value == null
            ? AppColors.textMutedAa
            : below
            ? AppColors.rdLateInk
            : AppColors.bleuProfond,
      ),
    );
  }
}

/// Le numéro imprimé, ou « attribué au scellement ».
class BulletinNumber extends StatelessWidget {
  final BulletinRow row;
  final bool muted;

  const BulletinNumber({super.key, required this.row, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final number = row.bulletin?.numeroImprime;
    return Text(
      number ??
          (row.scelle
              ? BulletinsFormat.dash
              : AppLocalizations.of(context)!.bulletinsNumberPending),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.rdCardNote.copyWith(
        fontSize: muted ? AppTypography.rdMicro.fontSize : null,
        color: muted || number == null
            ? AppColors.textMutedAa
            : AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// La case à cocher d'une ligne : dessinée petite, touchée sur toute sa
/// colonne.
class BulletinCheck extends StatelessWidget {
  /// `null` : une partie seulement (l'en-tête).
  final bool? value;
  final String label;
  final VoidCallback onTap;

  const BulletinCheck({
    super.key,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    checked: value ?? false,
    mixed: value == null ? true : null,
    onTap: onTap,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: AppSpacing.xl,
      child: Center(
        child: AnimatedScale(
          scale: value ?? false ? 1 : 0.98,
          duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
          curve: Curves.easeOutBack,
          child: SizedBox.square(
            dimension: AppDimensions.buCheck,
            child: IgnorePointer(
              child: ExcludeFocus(
                child: Checkbox(
                  tristate: true,
                  value: value,
                  activeColor: AppColors.bleuProfond,
                  side: const BorderSide(
                    color: AppColors.textMutedAa,
                    width: 1,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// L'œil d'une ligne : la ligne entière ouvre l'aperçu.
class BulletinEye extends StatelessWidget {
  final bool hovered;

  const BulletinEye({super.key, required this.hovered});

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return AnimatedScale(
      scale: hovered && motion ? AppDimensions.rclHeatHoverScale : 1,
      duration: motion ? AppMotion.medium : Duration.zero,
      child: AnimatedContainer(
        duration: motion ? AppMotion.medium : Duration.zero,
        width: AppDimensions.rdRowEye,
        height: AppDimensions.rdRowEye,
        decoration: BoxDecoration(
          color: hovered ? AppColors.bleuArdoise : AppColors.rdEye,
          borderRadius: BorderRadius.circular(AppDimensions.rdRowEyeRadius),
        ),
        child: Icon(
          Icons.visibility_outlined,
          size: AppDimensions.rdRowEyeIcon,
          color: hovered ? AppColors.surfaceRaised : AppColors.bleuArdoise,
        ),
      ),
    );
  }
}
