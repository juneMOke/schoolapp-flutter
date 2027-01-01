import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Les places gagnées (▲) ou perdues (▼) depuis l'étape précédente ; « = »
/// sans mouvement si [showSame]. Rien pour un élève sans rang d'avant.
class ClassRankMove extends StatelessWidget {
  final ClassResultsStudent student;
  final bool showSame;

  const ClassRankMove({
    super.key,
    required this.student,
    this.showSame = false,
  });

  @override
  Widget build(BuildContext context) {
    final delta = student.nonClasse ? null : student.evolution?.deltaPlaces;
    if (delta == null || (delta == 0 && !showSame)) {
      return const SizedBox.shrink();
    }
    return Text(
      switch (delta) {
        0 => '=',
        > 0 => '▲$delta',
        _ => '▼${-delta}',
      },
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      style: AppTypography.rdMicro.copyWith(
        fontWeight: delta == 0 ? FontWeight.w400 : FontWeight.w700,
        color: switch (delta) {
          0 => AppColors.textMutedAa,
          > 0 => AppColors.rdReadyInk,
          _ => AppColors.rdLateInk,
        },
      ),
    );
  }
}

/// La place vide d'un élève non classé : un rond en pointillés.
class DottedMedal extends StatelessWidget {
  final double size;

  const DottedMedal({super.key, required this.size});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _DottedCircle(),
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          '—',
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textMutedAa,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _DottedCircle extends CustomPainter {
  const _DottedCircle();

  static const _dashes = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.rdNeutral
      ..style = PaintingStyle.stroke;
    final arc = (Offset.zero & size).deflate(0.5);
    const step = 2 * math.pi / _dashes;
    for (var i = 0; i < _dashes; i++) {
      canvas.drawArc(arc, i * step, step / 2, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedCircle old) => false;
}
