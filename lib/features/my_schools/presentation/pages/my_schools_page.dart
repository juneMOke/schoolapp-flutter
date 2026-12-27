import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/initials_helper.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/open_school.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_list_query.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/schools_dashboard_view.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/list/schools_browser.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/new_school_popin.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_card.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_banner.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_states.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_tabs.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_top_bar.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/school_sheet.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/sheet/school_sheet_layer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Mes écoles » : choisir où entrer, et voir où en est chaque école. Hors de
/// toute école — rien ici ne lit la base d'une école.
class MySchoolsPage extends StatefulWidget {
  final SchoolsAddress address;

  /// Réécrit l'adresse : l'onglet, la période, les filtres, la fiche.
  final ValueChanged<SchoolsAddress> onAddress;
  final DateTime Function() now;

  const MySchoolsPage({
    super.key,
    this.address = const SchoolsAddress(),
    required this.onAddress,
    this.now = DateTime.now,
  });

  @override
  State<MySchoolsPage> createState() => _MySchoolsPageState();
}

class _MySchoolsPageState extends State<MySchoolsPage> {
  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(MySchoolsPage old) {
    super.didUpdateWidget(old);
    _follow();
  }

  /// Demande les chiffres que nomme l'adresse. La province est un choix de
  /// l'équipe : pour un autre compte elle ne fait que filtrer la liste.
  void _follow({bool again = false}) {
    final cubit = context.read<MySchoolsCubit>();
    final period = widget.address.period;
    final province = (cubit.state.schools?.value.isPlatform ?? false)
        ? widget.address.list.province
        : null;
    if (again ||
        cubit.state.period != period ||
        cubit.state.province != province) {
      cubit.showPeriod(period, province: province);
    }
  }

  void _openSheet(String id) =>
      widget.onAddress(widget.address.copyWith(sheetId: () => id));

  void _closeSheet() =>
      widget.onAddress(widget.address.copyWith(sheetId: () => null));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = context.select<AuthBloc, AuthenticatedUser?>(
      (bloc) => bloc.state.user,
    );
    return BlocConsumer<MySchoolsCubit, MySchoolsState>(
      // On ne sait qu'on est de l'équipe qu'une fois la liste lue.
      listenWhen: (before, after) =>
          before.schools?.value.isPlatform != after.schools?.value.isPlatform,
      listener: (_, _) => _follow(),
      builder: (context, state) {
        final schools = state.schools?.value;
        final isTeam = schools?.isPlatform ?? false;
        final looks = SchoolLook.of(schools?.schools ?? const []);
        return SchoolSheetLayer(
          // Une adresse qui nomme une école fermée à ce compte n'ouvre rien.
          sheetId: looks.containsKey(widget.address.sheetId)
              ? widget.address.sheetId
              : null,
          onClose: _closeSheet,
          sheet: (id) => _sheet(state, looks[id], id),
          child: AppPageBackground(
            appBar: SchoolsTopBar(
              title: isTeam ? l10n.msClientSchools : l10n.msTitle,
              userInitials: user == null
                  ? ''
                  : InitialsHelper.initialsFrom(user.firstName, user.lastName),
              isTeam: isTeam,
            ),
            width: PageContentWidth.wide,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: MySchoolsDimensions.pageMax,
                ),
                // Le thème espace un peu les lettres ; la maquette, non.
                child: DefaultTextStyle.merge(
                  style: const TextStyle(letterSpacing: 0),
                  child: _body(
                    context,
                    state,
                    user?.firstName ?? '',
                    looks,
                    l10n,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    MySchoolsState state,
    String firstName,
    Map<String, SchoolLook> looks,
    AppLocalizations l10n,
  ) {
    final dated = state.schools;
    if (dated == null) {
      final failure = state.failure;
      return failure == null
          ? const SchoolsSkeleton()
          : SchoolsResultsErrorState(
              failure: failure,
              onRetry: context.read<MySchoolsCubit>().load,
            );
    }
    final schools = dated.value;
    if (schools.schools.isEmpty) {
      return SchoolsEmpty(
        isPlatform: schools.isPlatform,
        action: const NewSchoolButton(),
      );
    }
    final address = widget.address;
    final onDashboard = address.tab == SchoolsTab.dashboard;
    final figures = onDashboard ? state.figures : state.dashboard;
    void select(SchoolsTab tab) => widget.onAddress(address.copyWith(tab: tab));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SchoolsBanner(
          firstName: firstName,
          schools: schools,
          looks: looks,
          dashboard: state.dashboard?.value,
          now: SchoolTime.wallClock(widget.now()),
          onTodo: onDashboard
              ? null
              : () => widget.onAddress(
                  address.copyWith(
                    tab: SchoolsTab.dashboard,
                    theme: () => null,
                  ),
                ),
          action: schools.isPlatform ? const NewSchoolButton() : null,
          tabs: LayoutBuilder(
            builder: (context, constraints) => SchoolsTabs(
              selected: address.tab,
              count: schools.schools.length,
              isTeam: schools.isPlatform,
              shortLabel: constraints.maxWidth < MySchoolsDimensions.narrowMax,
              onSelected: select,
            ),
          ),
        ),
        const SizedBox(height: MySchoolsDimensions.cardGap),
        if (figures?.savedAt != null) ...[
          DashboardOfflineNote(
            message: l10n.msFiguresOn(
              '${formatLongDay(SchoolTime.wallClock(figures!.value.computedAt), l10n)} '
              '${DashLabels.time(figures.value.computedAt)}',
            ),
          ),
          const SizedBox(height: MySchoolsDimensions.cardGap),
        ],
        if (onDashboard)
          _dashboard(state, looks, isTeam: schools.isPlatform)
        else
          SchoolsBrowser(
            listing: SchoolsListing(schools, figures?.value, address.list),
            looks: looks,
            asOf: SchoolTime.wallClock(
              figures?.value.computedAt ?? widget.now(),
            ),
            enteringId: state.enteringId,
            onQuery: (query) => widget.onAddress(address.copyWith(list: query)),
            onSheet: _openSheet,
            onEnter: state.enteringId == null
                ? (id) => openSchool(context, id)
                : null,
            card: (look, fill) =>
                _card(context, state, look, schools, figures?.value, fill),
          ),
        const SizedBox(height: AppSpacing.xxl),
        ExcludeSemantics(
          child: Text(
            l10n.msMotto,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontFamily: AppTypography.serifTitle.fontFamily,
              fontSize: 13,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _dashboard(
    MySchoolsState state,
    Map<String, SchoolLook> looks, {
    required bool isTeam,
  }) {
    final failure = state.figures == null ? state.figuresFailure : null;
    if (failure != null) {
      return SchoolsResultsErrorState(
        failure: failure,
        onRetry: () => _follow(again: true),
      );
    }
    // Une autre période arrive : les chiffres d'avant restent lisibles, sous
    // leur propre titre, le temps de la réponse.
    final figures = (state.figures ?? state.dashboard)?.value;
    if (figures == null) return const SchoolsSkeleton();
    return AnimatedOpacity(
      duration: etDuration(context, AppMotion.fast),
      opacity: state.figures == null ? 0.55 : 1,
      child: SchoolsDashboardView(
        dashboard: figures,
        looks: looks,
        isTeam: isTeam,
        provinces: SchoolsListing(
          state.schools!.value,
          null,
          widget.address.list,
        ).provinces,
        asOf: SchoolTime.wallClock(figures.computedAt),
        address: widget.address,
        onAddress: widget.onAddress,
        onOpen: state.enteringId == null
            ? (id, landing) => openSchool(context, id, landing: landing)
            : null,
      ),
    );
  }

  Widget _sheet(MySchoolsState state, SchoolLook? look, String id) {
    if (look == null) return const SizedBox.shrink();
    final shown = state.figures?.value;
    // Une école hors de la province choisie se lit dans les chiffres du mois.
    final dashboard = shown?.byId(id) == null ? state.dashboard?.value : shown;
    return SchoolSheet(
      look: look,
      dashboard: dashboard,
      period: widget.address.period,
      asOf: SchoolTime.wallClock(dashboard?.computedAt ?? widget.now()),
      isEntering: state.enteringId == id,
      canAdminister:
          (state.schools?.value.isPlatform ?? false) || look.isPromoter,
      onClose: _closeSheet,
      onOpen: state.enteringId == null
          ? (landing) => openSchool(context, id, landing: landing)
          : null,
    );
  }

  Widget _card(
    BuildContext context,
    MySchoolsState state,
    SchoolLook look,
    MySchools schools,
    SchoolsDashboard? dashboard,
    bool fill,
  ) {
    final id = look.school.id;
    return SchoolCard(
      key: ValueKey(id),
      look: look,
      figures: dashboard?.byId(id),
      figuresDate: SchoolTime.wallClock(dashboard?.computedAt ?? widget.now()),
      isLastOpened: schools.lastOpenedId == id,
      isEntering: state.enteringId == id,
      fillHeight: fill,
      onEnter: state.enteringId == null ? () => openSchool(context, id) : null,
      onSheet: () => _openSheet(id),
    );
  }
}
