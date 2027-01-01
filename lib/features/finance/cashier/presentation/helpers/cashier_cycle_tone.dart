import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';

/// La teinte d'un cycle dans tout Finances, lue sur son nom.
///
/// Le code est libre (« PRIM », « CTEB ») et peut n'être reconnu par aucune
/// famille ; le nom, lui, l'est. La fiche du reçu ne reçoit d'ailleurs que le
/// nom : lire le code ici donnait deux couleurs au même cycle.
Color financeCycleTone({String? name, String? code}) => cycleColorForCode(
  name != null && name.trim().isNotEmpty ? name : code ?? '',
);
