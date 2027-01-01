import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';

/// Trois cartes par rangée au plus, de même hauteur dans une rangée. Une
/// rangée incomplète garde la largeur des autres.
class SchoolsGrid extends StatelessWidget {
  final int count;

  /// [fill] : la carte partage sa rangée, et doit en prendre la hauteur.
  final Widget Function(int index, bool fill) itemBuilder;

  const SchoolsGrid({
    super.key,
    required this.count,
    required this.itemBuilder,
  });

  static const int _maxColumns = 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = MySchoolsDimensions.cardGap;
      final columns =
          ((constraints.maxWidth + gap) / (MySchoolsDimensions.cardMin + gap))
              .floor()
              .clamp(1, _maxColumns);
      Widget item(int index) => EteeloEntrance(
        index: index,
        duration: AppMotion.cascade,
        child: itemBuilder(index, columns > 1),
      );
      return Column(
        children: [
          for (var row = 0; row < count; row += columns)
            Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : gap),
              child: columns == 1
                  ? item(row)
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = row; i < row + columns; i++) ...[
                            if (i > row) const SizedBox(width: gap),
                            Expanded(
                              child: i < math.min(count, row + columns)
                                  ? item(i)
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
        ],
      );
    },
  );
}
