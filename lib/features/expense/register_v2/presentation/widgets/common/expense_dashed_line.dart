import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le filet en tirets qui sépare une carte de ses gestes.
class ExpenseDashedLine extends StatelessWidget {
  const ExpenseDashedLine({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: CustomPaint(painter: _Dashes(), size: Size(double.infinity, 1)),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  static const double _dash = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.borderStrong;
    for (var x = 0.0; x < size.width; x += 2 * _dash) {
      canvas.drawRect(Rect.fromLTWH(x, 0, _dash, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}
