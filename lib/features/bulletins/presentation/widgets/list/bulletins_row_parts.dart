import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_remise_look.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève d'une ligne : avatar, « NOM POST-NOM Prénom », la mention en
/// couleur en dessous (spec B13).
class BulletinsStudentCell extends StatelessWidget {
  final BulletinRow row;

  /// Lignes du nom : deux en carte (téléphone), où la place manque.
  final int nameLines;

  const BulletinsStudentCell({
    super.key,
    required this.row,
    this.nameLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mention = row.mention;
    final second = !row.classe
        ? l10n.bulletinsNotRanked
        : mention == null
        ? null
        : ResultsMentionLook.label(l10n, mention);
    return Row(
      children: [
        PersonAvatar(
          firstName: row.prenom ?? '',
          lastName: row.nom,
          personId: row.studentId ?? row.key,
          studentPhotoOf: row.studentId,
          size: AppDimensions.rclAvatar,
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                [row.nom, ?row.prenom].join(' '),
                maxLines: nameLines,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (second != null)
                Text(
                  second,
                  maxLines: nameLines,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// La pastille d'état d'une ligne : la remise d'un bulletin scellé, ou ce
/// qui manque à un bulletin provisoire.
class BulletinsStatePill extends StatelessWidget {
  final BulletinRow row;

  const BulletinsStatePill({super.key, required this.row});

  (IconData, String, Color, Color) _look(AppLocalizations l10n) {
    if (row.scelle) {
      final look = BulletinsRemiseLook.of(l10n, row.remise);
      final remisLe = row.bulletin?.remisLe;
      final publieLe = row.bulletin?.publieLe;
      return (
        look.icon,
        remisLe != null
            ? l10n.bulletinsRemiseDeliveredOn(BulletinsFormat.day(remisLe))
            : publieLe != null
            ? l10n.bulletinsRemiseSentOn(BulletinsFormat.day(publieLe))
            : look.label,
        look.ink,
        look.soft,
      );
    }
    if (row.aucuneNote) {
      return (
        Icons.error_outline,
        l10n.bulletinsRowNoGrade,
        AppColors.rtbDownInk,
        AppColors.rtbDownSoft,
      );
    }
    if (row.manquantes > 0) {
      return (
        Icons.warning_amber_rounded,
        l10n.bulletinsRowMissing(row.manquantes),
        AppColors.rtbCurrentText,
        AppColors.rtbCurrentSoft,
      );
    }
    return (
      Icons.check_circle_outline,
      l10n.bulletinsRowComplete,
      AppColors.bulCompleteInk,
      AppColors.bulCompleteSoft,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, label, ink, soft) = _look(l10n);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.chipPaddingH,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDimensions.detailMiniIconSize, color: ink),
          const SizedBox(width: AppDimensions.spacingXS),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Le pourcentage, rouge sous le seuil de réussite ; « — » non classé.
class BulletinsPercentText extends StatelessWidget {
  final BulletinRow row;
  final int? seuil;
  final TextStyle? style;

  const BulletinsPercentText({
    super.key,
    required this.row,
    required this.seuil,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final pct = row.pourcentage;
    final seuil = this.seuil;
    final below = pct != null && seuil != null && pct < seuil;
    return Text(
      BulletinsFormat.percent(AppLocalizations.of(context)!, pct),
      maxLines: 1,
      style: (style ?? AppTextStyles.body).copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: pct == null
            ? AppColors.textMuted
            : below
            ? AppColors.rtbDownInk
            : AppColors.bleuProfond,
      ),
    );
  }
}

/// Le numéro imprimé du bulletin (« -R1 » d'un rectificatif compris).
class BulletinsNumberText extends StatelessWidget {
  final BulletinRow row;

  const BulletinsNumberText({super.key, required this.row});

  @override
  Widget build(BuildContext context) => Text(
    row.bulletin?.numeroImprime ?? BulletinsFormat.dash,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextStyles.codeMuted.copyWith(
      fontSize: AppTextStyles.caption.fontSize,
      color: AppColors.textSecondary,
    ),
  );
}
