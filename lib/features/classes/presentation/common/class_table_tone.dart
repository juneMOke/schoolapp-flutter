import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';

/// Les tableaux des classes : en-tête terre cuite, lignes sans zébrure.
const kClassTableTone = DataTableTone(
  header: AppColors.terreCuite,
  headerInk: AppColors.textOnDark,
  headerInkSorted: AppColors.textOnDark,
  zebra: Colors.transparent,
  border: AppColors.border,
);
