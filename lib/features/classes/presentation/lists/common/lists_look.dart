import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les couleurs et l'icône d'un cycle.
class CycleLook {
  final Color color;
  final Color ink;
  final Color soft;
  final IconData icon;

  const CycleLook(this.color, this.ink, this.soft, this.icon);

  static CycleLook of(CycleFamily family) => switch (family) {
    CycleFamily.maternelle => const CycleLook(
      AppColors.clsListMaternelle,
      AppColors.clsListMaternelle,
      AppColors.clsListMaternelleSoft,
      Icons.auto_awesome_outlined,
    ),
    CycleFamily.primaire => const CycleLook(
      AppColors.clsListPrimaire,
      AppColors.clsListPrimaire,
      AppColors.clsListPrimaireSoft,
      Icons.menu_book_outlined,
    ),
    CycleFamily.cteb => const CycleLook(
      AppColors.clsListCteb,
      AppColors.clsListCteb,
      AppColors.clsListCtebSoft,
      Icons.layers_outlined,
    ),
    CycleFamily.humanites => const CycleLook(
      AppColors.clsListHumanites,
      AppColors.clsListHumanitesInk,
      AppColors.clsListHumanitesSoft,
      Icons.school_outlined,
    ),
    CycleFamily.other => const CycleLook(
      AppColors.bleuArdoise,
      AppColors.bleuArdoise,
      AppColors.bleuArdoiseSoft,
      Icons.category_outlined,
    ),
  };
}

/// Les mots de l'écran : personnes, cycles, dates.
abstract final class ListsText {
  static String cycle(AppLocalizations l10n, BoardCycle cycle) =>
      cycle.family == CycleFamily.humanites
      ? l10n.clsListCycleHumanities
      : cycle.name;

  /// Deux cycles peuvent être de la même famille : c'est l'identifiant du
  /// référentiel qui les distingue.
  static String cycleId(BoardCycle cycle) =>
      cycle.levels.firstOrNull?.cycleId ?? cycle.name;

  static String cycleShort(AppLocalizations l10n, BoardCycle cycle) =>
      switch (cycle.family) {
        CycleFamily.maternelle => l10n.clsListCycleShortMat,
        CycleFamily.primaire => l10n.clsListCycleShortPrim,
        CycleFamily.cteb => l10n.clsListCycleShortCteb,
        CycleFamily.humanites => l10n.clsListCycleShortHum,
        CycleFamily.other => cycle.name,
      };

  static String student(BoardStudent s) => PersonNameFormat.full(
    lastName: s.lastName,
    surname: s.surname,
    firstName: s.firstName,
  );

  /// « M. KASONGO Mwamba » ; sans fiche d'agent, le nom seul.
  static String teacher(AppLocalizations l10n, BoardTeacher t) {
    final name = PersonNameFormat.full(
      lastName: t.lastName,
      surname: t.surname,
      firstName: t.firstName,
    );
    return switch (t.gender) {
      ClassGender.female => l10n.clsListMrs(name),
      ClassGender.male => l10n.clsListMr(name),
      ClassGender.other => name,
    };
  }

  static String guardian(BoardGuardian g) => PersonNameFormat.full(
    lastName: g.lastName,
    surname: g.surname,
    firstName: g.firstName,
  );

  static String? relationship(AppLocalizations l10n, BoardGuardian g) {
    final raw = g.relationship;
    if (raw == null || raw.isEmpty) return null;
    return EnrollmentSummaryUtils.relationshipLabel(
      RelationshipType.fromString(raw),
      l10n,
    );
  }

  static String? phone(BoardGuardian? g) {
    final raw = g?.phone?.trim() ?? '';
    return raw.isEmpty ? null : PhoneNumberFormat.display(raw);
  }

  static String? gender(AppLocalizations l10n, ClassGender gender) =>
      switch (gender) {
        ClassGender.female => l10n.clsListGirl,
        ClassGender.male => l10n.clsListBoy,
        ClassGender.other => null,
      };

  /// Dans un tableau et dans le document : `jj/mm/aaaa`.
  static String day(DateTime date) => formatLocalDay(date);

  /// Dans une phrase et une fiche : « 5 avril 2020 ».
  static String longDay(AppLocalizations l10n, DateTime date) =>
      formatLongDay(date, l10n);

  /// Une décimale, à la virgule en français.
  static String decimal(AppLocalizations l10n, num value) {
    final text = value.toStringAsFixed(1);
    return l10n.localeName.startsWith('fr') ? text.replaceAll('.', ',') : text;
  }
}
