import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les couleurs d'une mention à la proclamation (spec v2) : le trait et le
/// fond de son ruban, son encre. `null` : sous le seuil.
typedef PalmaresMentionLook = ({Color edge, Color ink, Color soft});

PalmaresMentionLook palmaresMentionLook(ResultsMention? mention) =>
    switch (mention) {
      ResultsMention.plusGrandeDistinction ||
      ResultsMention.grandeDistinction => (
        edge: AppColors.rpvGold,
        ink: AppColors.rpvGoldInk,
        soft: AppColors.rpvGoldSoft,
      ),
      ResultsMention.distinction => (
        edge: AppColors.rpvGreen,
        ink: AppColors.rpvGreenInk,
        soft: AppColors.rpvGreenSoft,
      ),
      ResultsMention.satisfaction => (
        edge: AppColors.rpvBlue,
        ink: AppColors.rpvBlueInk,
        soft: AppColors.rpvBlueSoft,
      ),
      ResultsMention.passable => (
        edge: AppColors.rpvSlate,
        ink: AppColors.rpvSlateInk,
        soft: AppColors.rpvSlateSoft,
      ),
      null => (
        edge: AppColors.rpvRed,
        ink: AppColors.rpvRedInk,
        soft: AppColors.rpvRedSoft,
      ),
    };
