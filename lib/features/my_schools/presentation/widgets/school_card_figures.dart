import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres d'une carte. Une rubrique que le compte n'a pas le droit de
/// voir n'a pas de case ; les autres se partagent la largeur.
class SchoolCardFigures extends StatelessWidget {
  final SchoolFigures figures;

  /// Le jour des chiffres, pour dire « hier ».
  final DateTime asOf;

  const SchoolCardFigures({
    super.key,
    required this.figures,
    required this.asOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.1;
    final cells = [
      if (figures.students case final students? when students.count != null)
        _students(students, l10n),
      if (figures.recovery case final recovery?) _recovery(recovery, l10n),
      // L'équipe ETEELO suit l'usage ; le promoteur, sa caisse. Le serveur
      // n'envoie l'usage qu'à l'équipe.
      if (figures.usage case final usage?)
        _status(
          label: l10n.msLastEntry,
          text: SchoolTexts.since(usage.lastEntryAt, asOf, l10n),
          icon: Icons.edit_outlined,
          tone: SchoolTone.ofLevel(usage.level),
          largeText: largeText,
        )
      else if (figures.registers case final registers?)
        _status(
          label: l10n.msRegister,
          text: SchoolTexts.register(registers, asOf, l10n),
          icon: registers.isOpen
              ? Icons.lock_outline_rounded
              : Icons.check_circle_outline_rounded,
          tone: SchoolTone.ofLevel(registers.level),
          largeText: largeText,
        ),
    ];
    if (cells.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, cell) in cells.indexed) ...[
              if (index > 0)
                const VerticalDivider(width: 1, color: AppColors.border),
              Expanded(
                // « Clôturée » avec son icône demande plus que « 612 ».
                flex: index == cells.length - 1 ? 12 : 10,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 9, 6, 9),
                  child: cell,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _students(StudentFigures students, AppLocalizations l10n) {
    final delta = students.sinceStart;
    return _Cell(
      label: l10n.msStudents,
      children: [
        Text(formatCount(students.count!), style: _big(AppColors.bleuProfond)),
        if (delta != null)
          Text(
            l10n.msSinceStart(SchoolTexts.signed(delta)),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: switch (delta) {
                > 0 => SchoolTone.good.ink,
                < 0 => SchoolTone.alert.ink,
                _ => AppColors.textMutedAa,
              },
            ),
          ),
      ],
    );
  }

  /// Un taux PAR monnaie : une moyenne entre francs et dollars n'existe pas.
  Widget _recovery(RecoveryFigures recovery, AppLocalizations l10n) {
    final rates = recovery.byCurrency;
    final tone = SchoolTone.ofLevel(recovery.level);
    final lowest = recovery.lowest;
    return _Cell(
      label: l10n.msRecovered,
      children: [
        if (lowest == null)
          Text('—', style: _big(AppColors.bleuProfond))
        else ...[
          if (rates.length == 1)
            Text('$lowest %', style: _big(tone.ink))
          else
            for (final rate in rates)
              Text(
                '${rate.percent} % ${MoneyFormat.symbolOf(rate.currency)}',
                style: AppTextStyles.sectionTitle.copyWith(
                  height: 1.3,
                  // La couleur du serveur est celle de la monnaie la plus basse.
                  color: rate.percent == lowest
                      ? tone.ink
                      : AppColors.bleuProfond,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
          const SizedBox(height: 5),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadius.brPill,
              child: LinearProgressIndicator(
                value: lowest.clamp(0, 100) / 100,
                minHeight: MySchoolsDimensions.gauge,
                color: tone.fill,
                backgroundColor: AppColors.schoolRoleSoft,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _status({
    required String label,
    required String text,
    required IconData icon,
    required SchoolTone tone,
    required bool largeText,
  }) {
    return _Cell(
      label: label,
      children: [
        const SizedBox(height: 3),
        if (text == '—')
          Text(text, style: _big(AppColors.bleuProfond))
        else
          // Au grand texte, l'icône passe au-dessus : à côté, elle couperait
          // « Clôturée » en deux.
          Flex(
            direction: largeText ? Axis.vertical : Axis.horizontal,
            mainAxisSize: largeText ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: largeText
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: tone.ink),
              const SizedBox(width: 5),
              if (largeText)
                _statusText(text, tone)
              else
                Expanded(child: _statusText(text, tone)),
            ],
          ),
      ],
    );
  }

  Widget _statusText(String text, SchoolTone tone) => Text(
    text,
    style: AppTextStyles.action.copyWith(
      fontSize: 13,
      height: 1.25,
      color: tone.ink,
    ),
  );

  static TextStyle _big(Color color) => AppTextStyles.sidebarTitle.copyWith(
    fontFamily: AppTextStyles.moneyTabular.fontFamily,
    fontSize: 22,
    height: 1.25,
    color: color,
    fontFeatures: AppTextStyles.tabularFigures,
  );
}

class _Cell extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _Cell({required this.label, required this.children});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: AppColors.textMutedAa,
        ),
      ),
      ...children,
    ],
  );
}
