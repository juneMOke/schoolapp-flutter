import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';

/// Ce que l'écran Frais et échéances lit sur la tablette pour une année :
/// l'année, ses cycles et niveaux, les frais et leurs échéances, et les
/// natures proposées à la saisie.
class FeeScheduleData extends Equatable {
  final AcademicYear year;

  /// Cycles dans l'ordre de l'école, chacun avec ses niveaux rangés.
  final List<SchoolLevelGroupBundle> cycles;

  /// Frais vivants de l'année, dans l'ordre de l'école.
  final List<FeeItem> items;

  final List<FeeNature> natures;

  const FeeScheduleData({
    required this.year,
    required this.cycles,
    required this.items,
    required this.natures,
  });

  SchoolLevelGroupBundle? cycleOfLevel(String levelId) {
    for (final c in cycles) {
      if (c.levels.any((l) => l.id == levelId)) return c;
    }
    return null;
  }

  String? levelName(String levelId) {
    for (final c in cycles) {
      for (final l in c.levels) {
        if (l.id == levelId) return l.name;
      }
    }
    return null;
  }

  FeeItem? item(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  @override
  List<Object?> get props => [year, cycles, items, natures];
}
