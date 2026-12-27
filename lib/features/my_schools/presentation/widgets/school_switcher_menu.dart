import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/export/csv_writer.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'on a choisi ; [schoolId] à `null` = « Toutes mes écoles ».
class SchoolChoice {
  final String? schoolId;
  const SchoolChoice(this.schoolId);
}

/// La liste, sous le bouton qui l'ouvre. Une route sur le navigateur racine :
/// elle passe **au-dessus** de tout bandeau de page (Q9), et Échap ou un
/// toucher dehors la referme.
Future<SchoolChoice?> showSchoolSwitcherMenu(
  BuildContext context, {
  required String currentId,
}) {
  final box = context.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(context, rootNavigator: true);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  return navigator.push(
    _MenuRoute(
      anchor: anchor,
      cubit: context.read<MySchoolsCubit>(),
      currentId: currentId,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      duration: etDuration(context, AppMotion.standard),
    ),
  );
}

class _MenuRoute extends PopupRoute<SchoolChoice> {
  final Rect anchor;
  final MySchoolsCubit cubit;
  final String currentId;
  final Duration duration;

  _MenuRoute({
    required this.anchor,
    required this.cubit,
    required this.currentId,
    required this.barrierLabel,
    required this.duration,
  });

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final safe = MediaQuery.paddingOf(context);
      final insets = MediaQuery.viewInsetsOf(context).bottom;
      final width = math.min(
        MySchoolsDimensions.menuWidth,
        constraints.maxWidth - 2 * AppSpacing.sm,
      );
      final top = anchor.bottom + MySchoolsDimensions.menuGap;
      return Stack(
        children: [
          Positioned(
            left: (anchor.right - width).clamp(
              AppSpacing.sm,
              constraints.maxWidth - width - AppSpacing.sm,
            ),
            top: top,
            width: width,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.max(
                  3 * MySchoolsDimensions.menuRow,
                  math.min(
                    MySchoolsDimensions.menuMaxHeight,
                    constraints.maxHeight -
                        top -
                        insets -
                        safe.bottom -
                        AppSpacing.sm,
                  ),
                ),
              ),
              child: BlocBuilder<MySchoolsCubit, MySchoolsState>(
                bloc: cubit,
                builder: (context, state) =>
                    _Menu(state: state, currentId: currentId),
              ),
            ),
          ),
        ],
      );
    },
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final t = CurvedAnimation(
      parent: animation,
      curve: AppMotion.outCurve,
      reverseCurve: AppMotion.inCurve,
    );
    return FadeTransition(
      opacity: t,
      child: AnimatedBuilder(
        animation: t,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -MySchoolsDimensions.menuDrop * (1 - t.value)),
          child: Transform.scale(
            alignment: Alignment.topRight,
            scale: 0.97 + 0.03 * t.value,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatefulWidget {
  final MySchoolsState state;
  final String currentId;

  const _Menu({required this.state, required this.currentId});

  @override
  State<_Menu> createState() => _MenuState();
}

class _MenuState extends State<_Menu> {
  String _query = '';

  static String _fold(String text) =>
      CsvWriter.removeDiacritics(text).toLowerCase().trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schools = widget.state.schools?.value;
    final all = schools?.schools ?? const <MySchool>[];
    final looks = SchoolLook.of(all);
    final query = _fold(_query);
    final shown = [
      for (final school in all)
        if (query.isEmpty ||
            _fold('${school.name} ${school.municipality}').contains(query))
          school,
    ];
    final radius = BorderRadius.circular(MySchoolsDimensions.menuRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppElevation.shadowPop,
      ),
      child: Material(
        color: AppColors.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, AppSpacing.sm),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.msSwitchSchool.toUpperCase(),
                  style: AppTextStyles.tableHeader.copyWith(
                    color: AppColors.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            if (all.length > MySchoolsDimensions.searchFrom)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  0,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: TextField(
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.msSearchSchool,
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  ),
                ),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm - 1,
                  0,
                  AppSpacing.sm - 1,
                  AppSpacing.sm,
                ),
                children: [
                  for (final school in shown)
                    _Row(
                      look: looks[school.id]!,
                      isCurrent: school.id == widget.currentId,
                      todo: widget.state.todoOf(school.id),
                    ),
                ],
              ),
            ),
            _AllSchools(isPlatform: schools?.isPlatform ?? false),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final SchoolLook look;
  final bool isCurrent;
  final int? todo;

  const _Row({required this.look, required this.isCurrent, required this.todo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final todo = this.todo ?? 0;
    return Semantics(
      button: true,
      selected: isCurrent,
      inMutuallyExclusiveGroup: true,
      label: [
        look.school.name,
        if (look.site.isNotEmpty) look.site,
        if (isCurrent) l10n.msCurrentSchool,
        if (todo > 0) l10n.msTodo(todo),
      ].join(', '),
      excludeSemantics: true,
      onTap: () => _choose(context),
      child: Material(
        color: isCurrent ? AppColors.bleuArdoiseSoft : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: () => _choose(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MySchoolsDimensions.menuRow,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.tight,
              ),
              child: Row(
                children: [
                  SchoolBadge(
                    look: look,
                    size: MySchoolsDimensions.switcherBadge,
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(child: _names()),
                  if (isCurrent)
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: AppColors.bleuArdoise,
                    )
                  else if (todo > 0)
                    _TodoCount(todo),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _choose(BuildContext context) =>
      Navigator.of(context).pop(SchoolChoice(look.school.id));

  Widget _names() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        look.shortName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.action.copyWith(
          letterSpacing: 0,
          fontSize: 13.5,
          height: 1.2,
          color: AppColors.bleuProfond,
        ),
      ),
      if (look.site.isNotEmpty)
        Text(
          look.site,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            letterSpacing: 0,
            height: 1.25,
            color: AppColors.textMuted,
          ),
        ),
    ],
  );
}

class _TodoCount extends StatelessWidget {
  final int count;
  const _TodoCount(this.count);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.gestureWarnSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      child: Text(
        '$count',
        style: AppTextStyles.badge.copyWith(color: AppColors.warningInk),
      ),
    ),
  );
}

class _AllSchools extends StatelessWidget {
  final bool isPlatform;
  const _AllSchools({required this.isPlatform});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AppColors.finCollectNextWash,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(const SchoolChoice(null)),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: MySchoolsDimensions.menuRow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.grid_view_rounded,
                size: 16,
                color: AppColors.bleuArdoise,
              ),
              const SizedBox(width: AppSpacing.sm + 1),
              Expanded(
                child: Text(
                  isPlatform ? l10n.msAllClients : l10n.msAllMine,
                  style: AppTextStyles.action.copyWith(
                    letterSpacing: 0,
                    fontSize: 13.5,
                    color: AppColors.bleuArdoise,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.bleuArdoise,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
