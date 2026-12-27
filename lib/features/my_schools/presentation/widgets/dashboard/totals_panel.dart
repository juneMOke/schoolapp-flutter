import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_money.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_series.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les totaux. Dollars et francs sur deux lignes, jamais une somme. Un total
/// que le compte n'a pas le droit de voir n'a pas de case.
class TotalsPanel extends StatelessWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;
  final DateTime asOf;

  /// L'équipe ETEELO compte ses écoles, par état.
  final bool isTeam;

  const TotalsPanel({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.asOf,
    this.isTeam = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totals = dashboard.totals;
    final students = totals.students;
    final top = [
      if (students != null) _students(context, students, l10n),
      if (isTeam)
        _Tile(
          icon: Icons.domain_rounded,
          tint: SchoolTint.plum,
          title: l10n.msClientSchools,
          note: l10n.msTeamStates(
            _inState(SchoolState.active),
            _inState(SchoolState.watch),
            _inState(SchoolState.stopped),
          ),
          child: _Count(dashboard.schools.length, size: 30),
        ),
      if (totals.staff case final staff?)
        _Tile(
          icon: Icons.work_outline_rounded,
          tint: isTeam ? SchoolTint.lake : SchoolTint.plum,
          title: l10n.msThemeStaff,
          note: l10n.msAgentsIn(
            dashboard.schools.where((s) => s.staff != null).length,
          ),
          child: _Count(staff, size: 30),
        ),
    ];
    final money = [
      if (totals.money.any((m) => m.collected != null))
        _Tile(
          icon: Icons.trending_up_rounded,
          tint: SchoolTint.green,
          title: collectedTitle(dashboard.period, asOf, l10n),
          note: l10n.msCollectedNote,
          child: _amounts((m) => m.collected),
        ),
      if (totals.money.any((m) => m.outstanding != null))
        _Tile(
          icon: Icons.handshake_outlined,
          tint: SchoolTint.terracotta,
          title: l10n.msOutstanding,
          note: l10n.msOutstandingNote,
          child: _amounts((m) => m.outstanding),
        ),
      if (totals.money.any((m) => m.balance != null))
        _Tile(
          icon: Icons.toll_outlined,
          tint: SchoolTint.bronze,
          title: l10n.msTills,
          note: totals.openRegisters == null
              ? null
              : l10n.msTillsOpen(totals.openRegisters!),
          child: _amounts((m) => m.balance),
        ),
    ];
    if (top.isEmpty && money.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < MySchoolsDimensions.narrowMax;
            if (!narrow) {
              return Column(
                children: [
                  if (top.isNotEmpty)
                    _TileRow(
                      top,
                      flexes: students == null || top.length < 2
                          ? null
                          : [2, for (final _ in top.skip(1)) 1],
                    ),
                  if (money.isNotEmpty) _TileRow(money),
                ],
              );
            }
            // Au téléphone : les élèves seuls, puis deux par deux.
            final rest = [...top.skip(students == null ? 0 : 1), ...money];
            return Column(
              children: [
                if (students != null) _TileRow([top.first]),
                for (var i = 0; i < rest.length; i += 2)
                  _TileRow(rest.skip(i).take(2).toList()),
              ],
            );
          },
        ),
      ),
    );
  }

  int _inState(SchoolState state) =>
      dashboard.schools.where((s) => s.state == state).length;

  /// « Encaissé en décembre (au 11) », « … en novembre », « … depuis la
  /// rentrée ».
  static String collectedTitle(
    CollectionPeriod period,
    DateTime asOf,
    AppLocalizations l10n,
  ) => switch (period) {
    CollectionPeriod.currentMonth => l10n.msCollectedIn(
      l10n.msUpTo(CompareGrid.month(asOf, l10n), '${asOf.day}'),
    ),
    CollectionPeriod.previousMonth => l10n.msCollectedIn(
      CompareGrid.month(asOf, l10n, back: 1),
    ),
    CollectionPeriod.sinceStart => l10n.msCollectedSinceStart,
  };

  Widget _amounts(int? Function(MoneyTotals) read) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, currency) in SchoolMoney.currencies.indexed)
        for (final m in dashboard.totals.money)
          if (m.currency == currency && read(m) != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                SchoolMoney.full(MoneyAmount(currency, read(m)!)),
                style: AppTextStyles.moneyTabular.copyWith(
                  fontSize: index == 0 ? 21 : 17,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  letterSpacing: 0,
                  color: index == 0
                      ? AppColors.bleuArdoise
                      : AppColors.vertSavane,
                ),
              ),
            ),
    ],
  );

  Widget _students(BuildContext context, int total, AppLocalizations l10n) {
    final delta = dashboard.totals.studentsSinceStart;
    final series = [
      for (final s in SchoolSeries.of(dashboard.schools, looks, l10n))
        if (s.students > 0) s,
    ];
    final tone = (delta ?? 0) < 0 ? SchoolTone.alert : SchoolTone.good;
    return _Tile(
      icon: Icons.group_outlined,
      tint: SchoolTint.blue,
      title: l10n.msEnrolled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Count(total, size: 34),
              if (delta != null && delta != 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.soft,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    child: Text(
                      l10n.msVsStart(SchoolTexts.signed(delta)),
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: tone.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadius.brPill,
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    for (final (index, s) in series.indexed) ...[
                      if (index > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: s.students,
                        child: ColoredBox(
                          color: s.color,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 14,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in series)
                SeriesKey(
                  color: s.color,
                  label: s.label,
                  value: formatCount(s.students),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// « ■ Gombe 612 ».
class SeriesKey extends StatelessWidget {
  final Color color;
  final String label;
  final String? value;

  const SeriesKey({
    super.key,
    required this.color,
    required this.label,
    this.value,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: AppSpacing.tight),
      Flexible(
        child: Text.rich(
          TextSpan(
            text: label,
            children: [
              if (value != null)
                TextSpan(
                  text: '  $value',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.bleuProfond,
                  ),
                ),
            ],
          ),
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}

class _Count extends StatelessWidget {
  final int value;
  final double size;

  const _Count(this.value, {required this.size});

  @override
  Widget build(BuildContext context) => EtCountUp(
    value: value.toDouble(),
    format: formatCount,
    style: AppTextStyles.moneyTabular.copyWith(
      fontSize: size,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
      color: AppColors.bleuProfond,
    ),
  );
}

class _TileRow extends StatelessWidget {
  final List<Widget> tiles;
  final List<int>? flexes;

  const _TileRow(this.tiles, {this.flexes});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, tile) in tiles.indexed) ...[
          if (index > 0) const VerticalDivider(width: 1),
          Expanded(flex: flexes?[index] ?? 1, child: tile),
        ],
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final SchoolTint tint;
  final String title;
  final String? note;
  final Widget child;

  const _Tile({
    required this.icon,
    required this.tint,
    required this.title,
    this.note,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: tint.start, width: 3)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          tint.start.withValues(alpha: 0.08),
          tint.start.withValues(alpha: 0),
        ],
        stops: const [0, 0.6],
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: tint.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 16, color: AppColors.textOnDark),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.tight),
            Align(alignment: Alignment.centerLeft, child: child),
            if (note != null) ...[
              const SizedBox(height: AppSpacing.tight),
              Text(
                note!,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
