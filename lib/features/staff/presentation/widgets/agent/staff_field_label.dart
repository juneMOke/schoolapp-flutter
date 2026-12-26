import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/labels/field_requirement_tag.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/form_field_typography.dart';

/// Le libellé d'un champ propre à la fiche (choix, matières, valeur lue), au
/// style des champs du socle — et qui grandit comme eux avec le texte.
class StaffFieldLabel extends StatelessWidget {
  final String label;
  final bool required;
  final Color color;

  const StaffFieldLabel(
    this.label, {
    super.key,
    this.required = false,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) => FieldRequirementLabel(
    label: label,
    requiredField: required,
    style: FormFieldTypography.label(
      context,
    ).copyWith(color: color, height: 1.3),
  );
}
