import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_money.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/sheet_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les encaissements de l'école, mois par mois, dans sa première monnaie. Le
/// mois en cours est hachuré : il n'est pas fini.
class MonthBars extends StatelessWidget {
  static const double _height = 70;

  final List<MonthlyCollection> monthly;
  final Color color;

  const MonthBars({super.key, required this.monthly, required this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Les dollars, sauf si l'école n'encaisse qu'en francs.
    final currency = SchoolMoney.currencies.firstWhere(
      (c) => monthly.any((m) => m.amount.currency == c && m.amount.cents != 0),
      orElse: () => SchoolMoney.currencies.first,
    );
    final months = [
      for (final m in monthly)
        if (m.amount.currency == currency) m,
    ]..sort((a, b) => a.month.compareTo(b.month));
    final highest = months.fold(0, (h, m) => math.max(h, m.amount.cents));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 6),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final m in months)
                Expanded(child: _bar(context, m, highest, l10n)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.msSheetBars(
              (currency == 'USD' ? l10n.msDollars : l10n.msFrancs)
                  .toLowerCase(),
            ),
            textAlign: TextAlign.center,
            style: SheetStyles.note.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    MonthlyCollection m,
    int highest,
    AppLocalizations l10n,
  ) {
    final share = highest == 0 ? 0.0 : m.amount.cents / highest;
    final name = l10n.presenceMonthShort('${m.month.month}');
    return MergeSemantics(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              SchoolMoney.short(m.amount),
              style: AppTextStyles.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.bleuProfond,
              ),
            ),
          ),
          const SizedBox(height: 3),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: share),
            duration: etDuration(context, AppMotion.dashBars),
            curve: AppMotion.outCurve,
            builder: (context, value, _) => ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
              child: CustomPaint(
                size: Size(46, math.max(2, _height * value)),
                painter: _BarPainter(color, hatched: m.isCurrent),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            name[0].toUpperCase() + name.substring(1),
            style: SheetStyles.note.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final Color color;
  final bool hatched;

  const _BarPainter(this.color, {required this.hatched});

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    if (!hatched) {
      canvas.drawRect(area, Paint()..color = color);
      return;
    }
    canvas
      ..clipRect(area)
      ..drawRect(area, Paint()..color = color.withValues(alpha: 0.45));
    final stripe = Paint()
      ..color = color
      ..strokeWidth = 5;
    for (var x = -size.height; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.color != color || old.hatched != hatched;
}
