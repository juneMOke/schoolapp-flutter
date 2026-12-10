import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';

/// Les réglages de la cérémonie (P17).
class PalmaresCeremonySettings {
  /// Du premier au dernier (sinon du dernier au premier).
  final bool firstToLast;

  /// Un écran par élève (sinon un écran par mention avec ses élèves).
  final bool perStudent;

  /// Citer aussi les élèves sous le seuil. Coché par défaut : toute la
  /// classe est citée (décision du 2026-12-10, la spec proposait l'inverse
  /// en Q3).
  final bool includeBelow;

  const PalmaresCeremonySettings({
    this.firstToLast = true,
    this.perStudent = true,
    this.includeBelow = true,
  });

  PalmaresCeremonySettings copyWith({
    bool? firstToLast,
    bool? perStudent,
    bool? includeBelow,
  }) => PalmaresCeremonySettings(
    firstToLast: firstToLast ?? this.firstToLast,
    perStudent: perStudent ?? this.perStudent,
    includeBelow: includeBelow ?? this.includeBelow,
  );
}

/// Un écran de la cérémonie.
sealed class PalmaresSlide {
  const PalmaresSlide();
}

/// « Proclamation · Classe 7e A ».
class PalmaresTitleSlide extends PalmaresSlide {
  const PalmaresTitleSlide();
}

/// Le titre d'une mention, « Distinction · 1 élève ».
class PalmaresMentionSlide extends PalmaresSlide {
  final ResultsMention? mention;
  final int count;
  const PalmaresMentionSlide(this.mention, this.count);
}

/// Un élève : place, nom, %, mention.
class PalmaresStudentSlide extends PalmaresSlide {
  final PalmaresLine line;

  /// Son rang dans la proclamation, pour le compteur « 3 / 10 ».
  final int index;
  final int total;
  const PalmaresStudentSlide(this.line, this.index, this.total);
}

/// Une mention et tous ses élèves.
class PalmaresGroupSlide extends PalmaresSlide {
  final ResultsMention? mention;
  final List<PalmaresLine> lines;
  const PalmaresGroupSlide(this.mention, this.lines);
}

/// « Félicitations aux lauréats ».
class PalmaresEndSlide extends PalmaresSlide {
  const PalmaresEndSlide();
}

/// Le déroulé : le front ne calcule rien, il ordonne les groupes déjà
/// rangés par le serveur. Les non classés ne sont jamais cités.
abstract final class PalmaresCeremonyScript {
  static List<PalmaresSlide> of(
    PalmaresClassBlock block,
    PalmaresCeremonySettings settings,
  ) {
    var groups = PalmaresText.groups(
      block.classes,
    ).where((g) => settings.includeBelow || g.mention != null).toList();
    if (!settings.firstToLast) {
      groups = [
        for (final g in groups.reversed)
          (mention: g.mention, lines: g.lines.reversed.toList()),
      ];
    }
    final total = groups.fold(0, (n, g) => n + g.lines.length);
    var index = 0;
    return [
      const PalmaresTitleSlide(),
      for (final g in groups)
        if (settings.perStudent) ...[
          PalmaresMentionSlide(g.mention, g.lines.length),
          for (final line in g.lines)
            PalmaresStudentSlide(line, ++index, total),
        ] else
          PalmaresGroupSlide(g.mention, g.lines),
      const PalmaresEndSlide(),
    ];
  }
}
