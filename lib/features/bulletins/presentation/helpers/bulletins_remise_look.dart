import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'allure d'un état de remise : pastille de la liste, puce et segment de
/// barre du panneau scellé (spec B10, B13).
class BulletinsRemiseLook {
  final IconData icon;
  final String label;
  final Color ink;
  final Color soft;
  final Color bar;

  const BulletinsRemiseLook({
    required this.icon,
    required this.label,
    required this.ink,
    required this.soft,
    required this.bar,
  });

  static BulletinsRemiseLook of(AppLocalizations l10n, BulletinRemise r) =>
      switch (r) {
        BulletinRemise.remis => BulletinsRemiseLook(
          icon: Icons.check_circle_outline,
          label: l10n.bulletinsRemiseDelivered,
          ink: AppColors.vertSavane,
          soft: AppColors.rtbClosedSoft,
          bar: AppColors.vertSavane,
        ),
        BulletinRemise.envoye => BulletinsRemiseLook(
          icon: Icons.send_outlined,
          label: l10n.bulletinsRemiseSent,
          ink: AppColors.bulSentInk,
          soft: AppColors.bulSentSoft,
          bar: AppColors.bleuArdoise,
        ),
        BulletinRemise.nonRemis => BulletinsRemiseLook(
          icon: Icons.schedule,
          label: l10n.bulletinsRemisePending,
          ink: AppColors.bulPendingInk,
          soft: AppColors.bulPendingSoft,
          bar: AppColors.borderStrong,
        ),
      };
}
