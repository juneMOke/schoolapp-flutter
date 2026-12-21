import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';

/// « Même classe que … » : la saisie neuve lancée depuis l'écran de fin
/// (capture R16). Le nom et la classe en gras ; la croix le referme.
class AssistantSameClassBanner extends StatefulWidget {
  final String text;

  /// Les passages de [text] à mettre en gras (nom, classe).
  final List<String> bold;

  const AssistantSameClassBanner({
    super.key,
    required this.text,
    this.bold = const [],
  });

  @override
  State<AssistantSameClassBanner> createState() =>
      _AssistantSameClassBannerState();
}

class _AssistantSameClassBannerState extends State<AssistantSameClassBanner> {
  bool _closed = false;

  List<TextSpan> _spans() {
    final spans = <TextSpan>[];
    var rest = widget.text;
    for (final b in widget.bold.where((b) => b.isNotEmpty)) {
      final at = rest.indexOf(b);
      if (at < 0) continue;
      spans
        ..add(TextSpan(text: rest.substring(0, at)))
        ..add(
          TextSpan(
            text: b,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      rest = rest.substring(at + b.length);
    }
    return spans..add(TextSpan(text: rest));
  }

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    return AssistantRise(
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.school_outlined,
              size: AppDimensions.asstStepGlyph,
              color: AppColors.bleuArdoise,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text.rich(
                TextSpan(children: _spans()),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => setState(() => _closed = true),
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
