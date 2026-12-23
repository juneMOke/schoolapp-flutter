import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Un poste piloté à la souris : les cibles prennent la taille de la
/// maquette. Ailleurs (tablette, téléphone), 48 dp au doigt.
bool isMousePlatform(BuildContext context) =>
    switch (Theme.of(context).platform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };

/// Le côté d'une cible : [compact] à la souris, 48 dp au moins au doigt.
double pointerTarget(BuildContext context, double compact) =>
    isMousePlatform(context) || compact > AppDimensions.minTouchTarget
    ? compact
    : AppDimensions.minTouchTarget;
