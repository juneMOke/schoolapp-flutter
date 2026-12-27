import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/helpers/initials_helper.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_links.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_money.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/totals_panel.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/month_bars.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/sheet_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Le contenu de la fiche. Une rubrique que ce compte n'a pas le droit de voir
/// n'existe pas ; une valeur inconnue se lit « — ».
class SchoolSheetBody extends StatelessWidget {
  final SchoolLook look;
  final SchoolFigures figures;
  final SchoolsDashboard? dashboard;
  final CollectionPeriod period;
  final DateTime asOf;
  final ValueChanged<String?>? onOpen;

  const SchoolSheetBody({
    super.key,
    required this.look,
    required this.figures,
    required this.dashboard,
    required this.period,
    required this.asOf,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final money = _money(l10n);
    final pedagogy = _pedagogy(l10n);
    final sections = [
      if (figures.principal != null || figures.phone != null)
        _principal(context, l10n),
      _issues(context, l10n),
      if (figures.students?.count != null || figures.staff != null)
        _people(l10n),
      if (money.isNotEmpty)
        SheetSection(
          icon: Icons.account_balance_outlined,
          color: SchoolTint.green.start,
          title: l10n.msThemeMoney,
          child: SheetCard(children: money),
        ),
      if (pedagogy.isNotEmpty)
        SheetSection(
          icon: Icons.school_outlined,
          color: SchoolTint.plum.start,
          title: l10n.msThemePedagogy,
          child: SheetCard(children: pedagogy),
        ),
      if (figures.usage case final usage?)
        SheetSection(
          icon: Icons.smartphone_rounded,
          color: SchoolTint.bronze.start,
          title: l10n.msSheetUsage,
          child: SheetCard(
            children: [
              SheetRow(
                label: l10n.msLastEntry,
                value: SchoolTexts.since(usage.lastEntryAt, asOf, l10n),
                level: usage.level,
              ),
            ],
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, section) in sections.indexed) ...[
          if (index > 0) const SizedBox(height: 18),
          section,
        ],
      ],
    );
  }

  VoidCallback? _to(String link) {
    final onOpen = this.onOpen;
    return onOpen == null ? null : () => onOpen(link);
  }

  static String? _amounts(List<MoneyAmount>? amounts) =>
      SchoolMoney.joined(amounts, fullDollars: true);

  Widget _principal(BuildContext context, AppLocalizations l10n) {
    final name = figures.principal;
    final phone = figures.phone;
    final words = (name ?? '').trim().split(RegExp(r'\s+'));
    return SheetCard(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 400;
              return Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: look.tint.solid,
                    child: name == null
                        ? const Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: AppColors.textOnDark,
                          )
                        : Text(
                            InitialsHelper.initialsFrom(
                              // « Nom Prénom », l'ordre des écoles.
                              words.length > 1 ? words.last : '',
                              words.first,
                            ),
                            style: AppTextStyles.action.copyWith(
                              color: AppColors.textOnDark,
                            ),
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (name != null)
                          Text(
                            name,
                            style: AppTextStyles.action.copyWith(
                              color: AppColors.bleuProfond,
                            ),
                          ),
                        Text(l10n.msSheetPrincipal, style: SheetStyles.note),
                      ],
                    ),
                  ),
                  if (phone != null)
                    _button(
                      context,
                      // Étroit, le numéro ne tient pas : le geste seul.
                      narrow
                          ? l10n.msCallShort
                          : PhoneNumberFormat.display(phone),
                      semantics: l10n.msCall(phone),
                      icon: Icons.phone_outlined,
                      onTap: () => launchUrl(
                        Uri(
                          scheme: 'tel',
                          path: phone.replaceAll(RegExp(r'[^\d+]'), ''),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _issues(BuildContext context, AppLocalizations l10n) {
    final issues = [
      for (final severity in IssueSeverity.values)
        ...figures.issues.where((i) => i.severity == severity),
    ];
    return SheetSection(
      icon: Icons.checklist_rounded,
      color: issues.isEmpty ? SchoolTone.good.ink : SchoolTone.alert.ink,
      title: issues.isEmpty ? l10n.msNothingTodo : l10n.msTodo(issues.length),
      child: SheetCard(
        children: [
          if (issues.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(l10n.msSheetNothing, style: SheetStyles.note),
            ),
          for (final issue in issues) _issue(context, issue, l10n),
        ],
      ),
    );
  }

  Widget _issue(
    BuildContext context,
    SchoolIssue issue,
    AppLocalizations l10n,
  ) {
    final title = SchoolTexts.issue(issue, l10n);
    final body = SchoolTexts.issueBody(issue, dashboard, l10n);
    final link = SchoolLinks.issue(issue);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(
            SchoolTexts.issueIcon(issue.code),
            size: 18,
            color: SchoolTone.ofSeverity(issue.severity).ink,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.action.copyWith(
                    fontSize: 13.5,
                    color: AppColors.bleuProfond,
                  ),
                ),
                if (body.isNotEmpty) Text(body, style: SheetStyles.note),
              ],
            ),
          ),
          if (link != null) ...[
            const SizedBox(width: AppSpacing.sm),
            _button(
              context,
              l10n.msOpen,
              semantics: l10n.msOpenIn(title, look.school.name),
              onTap: _to(link),
            ),
          ],
        ],
      ),
    );
  }

  Widget _button(
    BuildContext context,
    String label, {
    required String semantics,
    IconData? icon,
    required VoidCallback? onTap,
  }) => Semantics(
    button: true,
    enabled: onTap != null,
    label: semantics,
    excludeSemantics: true,
    onTap: onTap,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, pointerTarget(context, 34)),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: const StadiumBorder(),
        foregroundColor: AppColors.bleuProfond,
        side: const BorderSide(color: AppColors.finCollectFieldBorder),
        textStyle: AppTextStyles.action.copyWith(
          fontFamily: AppTextStyles.moneyTabular.fontFamily,
          fontSize: 13,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16),
            const SizedBox(width: AppSpacing.sm),
          ],
          Text(label),
        ],
      ),
    ),
  );

  Widget _people(AppLocalizations l10n) {
    final students = figures.students;
    final staff = figures.staff;
    return SheetSection(
      icon: Icons.group_outlined,
      color: SchoolTint.blue.start,
      title: l10n.msSheetPeople,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (students?.count case final count?)
              Expanded(
                child: SheetFigure(
                  label: l10n.msStudents,
                  value: formatCount(count),
                  note: students!.sinceStart == null
                      ? null
                      : l10n.msSinceStart(
                          SchoolTexts.signed(students.sinceStart!),
                        ),
                  onTap: _to(SchoolLinks.students),
                ),
              ),
            if (students?.count != null && staff != null)
              const SizedBox(width: 10),
            if (staff != null)
              Expanded(
                child: SheetFigure(
                  label: l10n.msThemeStaff,
                  value: staff.count == null ? '—' : formatCount(staff.count!),
                  note: staff.presencePercent == null
                      ? null
                      : l10n.msSheetPresence('${staff.presencePercent!}'),
                  level: staff.level,
                  onTap: _to(SchoolLinks.staff),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _money(AppLocalizations l10n) {
    final monthly = figures.monthly;
    final sinceStart = monthly == null
        ? null
        : [
            for (final currency in SchoolMoney.currencies)
              MoneyAmount(
                currency,
                monthly
                    .where((m) => m.amount.currency == currency)
                    .fold(0, (sum, m) => sum + m.amount.cents),
              ),
          ];
    final due = _amounts(figures.outstanding);
    return [
      if (monthly != null && monthly.isNotEmpty)
        MonthBars(monthly: monthly, color: look.tint.solid),
      if (figures.collected case final collected?)
        SheetRow(
          label: TotalsPanel.collectedTitle(period, asOf, l10n),
          value: _amounts(collected) ?? '0',
          onTap: _to(SchoolLinks.collected),
        ),
      if (sinceStart != null && period != CollectionPeriod.sinceStart)
        SheetRow(
          label: l10n.msCollectedSinceStart,
          value: _amounts(sinceStart) ?? '0',
          onTap: _to(SchoolLinks.collected),
        ),
      if (figures.recovery case final recovery?)
        SheetRow(
          label: l10n.msRecovered,
          note: due == null ? null : l10n.msSheetDue(due),
          value: SchoolTexts.rates(recovery),
          level: recovery.level,
          onTap: _to(SchoolLinks.recovery),
        ),
      if (figures.registers case final register?)
        SheetRow(
          label: l10n.msTills,
          note: SchoolTexts.register(register, asOf, l10n),
          value: _amounts(register.balances) ?? '0',
          level: register.level,
          onTap: _to(SchoolLinks.registers),
        ),
      if (figures.expenses case final expenses?)
        SheetRow(
          label: l10n.msSheetExpenses,
          value: _amounts(expenses) ?? '0',
          onTap: _to(SchoolLinks.expenses),
        ),
      if (figures.payroll case final payroll?)
        SheetRow(
          label: payroll.month == null
              ? l10n.msColPayroll
              : l10n.msColPayrollOf(CompareGrid.month(payroll.month!, l10n)),
          note: payroll.isPaid ? null : l10n.msUnpaidStaff(payroll.unpaidStaff),
          value: payroll.isPaid ? l10n.msPaid : l10n.msUnpaid,
          level: payroll.level,
          onTap: _to(SchoolLinks.payroll),
        ),
    ];
  }

  List<Widget> _pedagogy(AppLocalizations l10n) {
    final students = figures.students;
    final results = figures.results;
    String percent(int? value) => value == null ? '—' : '$value %';
    return [
      if (students?.attendancePercent case final attendance?)
        SheetRow(
          label: l10n.msSheetAttendance,
          value: '$attendance %',
          level: students!.level,
          onTap: _to(SchoolLinks.attendance),
        ),
      if (results != null) ...[
        SheetRow(
          label: results.stage == null
              ? l10n.msSheetGradesPlain
              : l10n.msSheetGrades(results.stage!),
          value: results.gradesPercent == null
              ? '—'
              : l10n.msSheetEntered('${results.gradesPercent!}'),
          level: results.gradesLevel,
          onTap: _to(SchoolLinks.grades),
        ),
        SheetRow(
          label: l10n.msSheetSealed,
          value: results.lastSealedStage ?? '—',
          onTap: _to(SchoolLinks.grades),
        ),
        SheetRow(
          label: l10n.msColSuccess,
          value: percent(results.successPercent),
          level: results.successLevel,
          onTap: _to(SchoolLinks.grades),
        ),
      ],
      if (figures.incidents case final incidents?)
        SheetRow(
          label: l10n.msSheetIncidents,
          note: incidents.open == 0
              ? null
              : l10n.msOpenIncidents(incidents.open),
          value: '${incidents.month}',
          level: incidents.level,
          onTap: _to(SchoolLinks.incidents),
        ),
    ];
  }
}
