import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_card_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'il faut au nom et à l'état pour se lire à côté des chiffres.
const double schoolNameWidth = 300;

/// Deux taux tiennent : « 63 % \$ · 71 % FC ».
const double schoolRecoveryWidth = 146;

/// Les colonnes que les droits du compte remplissent.
class SchoolsColumns {
  final bool students;
  final bool recovery;
  final bool usage;

  const SchoolsColumns({
    required this.students,
    required this.recovery,
    required this.usage,
  });

  double get width =>
      (students ? 70 : 0) +
      (recovery ? schoolRecoveryWidth : 0) +
      (usage ? 146 : 0) +
      224;
}

/// Une école dans la liste, large ou empilée au téléphone.
class SchoolsTableRow extends StatelessWidget {
  final SchoolLook look;
  final SchoolFigures? figures;
  final SchoolsColumns columns;
  final DateTime asOf;
  final double scale;
  final bool narrow;
  final bool isEntering;
  final VoidCallback onSheet;
  final VoidCallback? onEnter;

  const SchoolsTableRow({
    super.key,
    required this.look,
    required this.figures,
    required this.columns,
    required this.asOf,
    required this.scale,
    required this.narrow,
    required this.isEntering,
    required this.onSheet,
    required this.onEnter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tint = look.tint.start;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: tint, width: 4)),
        gradient: LinearGradient(
          colors: [tint.withValues(alpha: 0.07), tint.withValues(alpha: 0)],
          stops: const [0, 0.3],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
        child: narrow ? _narrow(context, l10n) : _wide(context, l10n),
      ),
    );
  }

  Widget _wide(BuildContext context, AppLocalizations l10n) => Row(
    children: [
      Expanded(child: _school(l10n)),
      if (columns.students)
        SizedBox(
          width: 70 * scale,
          child: Text(_students, textAlign: TextAlign.end, style: _number()),
        ),
      if (columns.recovery)
        SizedBox(
          width: schoolRecoveryWidth * scale,
          child: Text(
            _recovery,
            textAlign: TextAlign.end,
            style: _number(SchoolTone.ofLevel(figures?.recovery?.level).ink),
          ),
        ),
      if (columns.usage) ...[
        const SizedBox(width: AppSpacing.lg),
        SizedBox(width: 130 * scale, child: _lastEntry(l10n)),
      ],
      const SizedBox(width: AppSpacing.lg),
      SizedBox(
        width: 96 * scale,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _todo(l10n),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      SizedBox(width: 104 * scale, child: _enter(context, l10n)),
    ],
  );

  Widget _narrow(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      _school(l10n),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (figures?.students?.count != null)
            Text(l10n.msStudentCount(_students), style: _small),
          if (figures?.recovery?.lowest != null)
            Text(
              '· ${l10n.msRecoveredShare(_recovery)}',
              style: _small.copyWith(
                color: SchoolTone.ofLevel(figures?.recovery?.level).ink,
              ),
            ),
          if (figures?.usage case final usage? when usage.lastEntryAt != null)
            Text(
              '· ${l10n.msEntryWhen(SchoolTexts.since(usage.lastEntryAt, asOf, l10n))}',
              style: _small.copyWith(
                color: SchoolTone.ofLevel(usage.level).ink,
              ),
            ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: _todoPlain(l10n)),
          _enter(context, l10n),
        ],
      ),
    ],
  );

  String get _students => switch (figures?.students?.count) {
    final count? => formatCount(count),
    null => '—',
  };

  String get _recovery => switch (figures?.recovery) {
    final recovery? => SchoolTexts.rates(recovery),
    null => '—',
  };

  static final _small = AppTextStyles.body.copyWith(
    fontSize: 13,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  static TextStyle _number([Color color = AppColors.bleuProfond]) =>
      AppTextStyles.moneyTabular.copyWith(letterSpacing: 0, color: color);

  Widget _school(AppLocalizations l10n) => Semantics(
    button: true,
    label: '${look.school.name}, ${l10n.msSheet}',
    excludeSemantics: true,
    onTap: onSheet,
    child: InkWell(
      onTap: onSheet,
      borderRadius: AppRadius.brSm,
      child: Row(
        children: [
          SchoolBadge(look: look, size: 38),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  look.school.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.action.copyWith(
                    letterSpacing: 0,
                    color: AppColors.bleuProfond,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (look.place.isNotEmpty)
                      Text(
                        look.place,
                        style: _small.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.textMutedAa,
                        ),
                      ),
                    if (figures case final figures?)
                      SchoolStateChip(figures.state),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _lastEntry(AppLocalizations l10n) {
    final usage = figures?.usage;
    final tone = SchoolTone.ofLevel(usage?.level);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: tone.fill, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          child: Text(
            SchoolTexts.since(usage?.lastEntryAt, asOf, l10n),
            style: _small.copyWith(color: tone.ink),
          ),
        ),
      ],
    );
  }

  /// Au téléphone : « 6 à traiter », sans pastille.
  Widget _todoPlain(AppLocalizations l10n) {
    final issues = figures?.issues;
    if (issues == null) return const SizedBox.shrink();
    return Text(
      issues.isEmpty ? l10n.msNothingTodo : l10n.msTodoCount(issues.length),
      style: _small.copyWith(
        fontWeight: FontWeight.w600,
        color: SchoolTone.ofIssues(issues).ink,
      ),
    );
  }

  Widget _todo(AppLocalizations l10n) {
    final issues = figures?.issues;
    if (issues == null) return const Text('—');
    if (issues.isEmpty) return Text(l10n.msNothing, style: _small);
    final tone = SchoolTone.ofIssues(issues);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Text(
          l10n.msPoints(issues.length),
          style: AppTextStyles.caption.copyWith(
            letterSpacing: 0,
            fontWeight: FontWeight.w600,
            color: tone.ink,
          ),
        ),
      ),
    );
  }

  Widget _enter(BuildContext context, AppLocalizations l10n) => Semantics(
    button: true,
    enabled: onEnter != null,
    label: '${l10n.msEnter}, ${look.school.name}',
    excludeSemantics: true,
    onTap: onEnter,
    child: FilledButton(
      onPressed: onEnter,
      style: FilledButton.styleFrom(
        minimumSize: Size(92, pointerTarget(context, 34)),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: const StadiumBorder(),
        backgroundColor: look.tint.solid,
        foregroundColor: AppColors.textOnDark,
        textStyle: AppTextStyles.action.copyWith(
          fontFamily: AppTextStyles.moneyTabular.fontFamily,
          fontSize: 13.5,
          letterSpacing: 0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tight,
        children: [
          Text(isEntering ? l10n.msEntering : l10n.msEnter),
          if (narrow && !isEntering)
            const Icon(Icons.arrow_forward_rounded, size: 17),
        ],
      ),
    ),
  );
}
