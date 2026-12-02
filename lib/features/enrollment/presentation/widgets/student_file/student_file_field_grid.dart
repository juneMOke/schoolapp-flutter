import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';

/// Un champ de la grille : libellé et valeur (texte ou widget).
class StudentFileField {
  final String label;
  final String? text;
  final Widget? value;

  const StudentFileField(this.label, this.text) : value = null;
  const StudentFileField.widget(this.label, Widget this.value) : text = null;
}

/// Grille des champs : trois colonnes, deux en mise en page étroite.
class StudentFileFieldGrid extends StatelessWidget {
  final List<StudentFileField> fields;

  const StudentFileFieldGrid({super.key, required this.fields});

  @override
  Widget build(BuildContext context) {
    final columns = studentFileIsNarrow(context) ? 2 : 3;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpacing.lg) / columns;
        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          children: [
            for (final field in fields)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.label.toUpperCase(),
                      style: studentFileLabelStyle(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    field.value ??
                        Text(field.text ?? '—', style: studentFileValueStyle()),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
