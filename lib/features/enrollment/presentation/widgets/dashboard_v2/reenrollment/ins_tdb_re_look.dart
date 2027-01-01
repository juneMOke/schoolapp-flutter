import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';

/// Vert dès 80 %, ocre entre 60 et 80, rouge sous 60 (§5, couleurs
/// décidées par le front).
const int insTdbReGoodPercent = 80;
const int insTdbReBadPercent = 60;

Color insTdbReRateColor(int percent) => percent >= insTdbReGoodPercent
    ? AppColors.vertSavane
    : percent < insTdbReBadPercent
    ? AppColors.error
    : AppColors.insOcre;

/// Le remplissage d'une barre : l'ambre de surface ([AppColors.warning])
/// tient la place de l'ocre, réservé aux chiffres qu'il doit rendre lisibles.
Color insTdbReBarColor(Color ink) =>
    ink == AppColors.insOcre ? AppColors.warning : ink;
