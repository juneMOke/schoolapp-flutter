import 'dart:async';

import 'package:school_app_flutter/core/components/popins/kuba_popin_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_fly_to_cart.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/presentation/bloc/sale_receipt_watch_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_level_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_navigation.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_student_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_ticket.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/pages/pos_body.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_add_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cart_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_done_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_student_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/widgets/boutique_academic_year_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Boutique ▸ Point de vente.
class BoutiquePosPage extends StatelessWidget {
  const BoutiquePosPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<PosCubit>(),
    child: TightTextTheme(
      child: BoutiqueAcademicYearGate(
        builder: (context, year) => _PosView(
          academicYearId: year?.academicYear.id ?? '',
          levelLabels: boutiqueLevelLabels(year),
        ),
      ),
    ),
  );
}

class _PosView extends StatefulWidget {
  final String academicYearId;
  final Map<String, String> levelLabels;

  const _PosView({required this.academicYearId, required this.levelLabels});

  @override
  State<_PosView> createState() => _PosViewState();
}

class _PosViewState extends State<_PosView> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _body = GlobalKey<PosBodyState>();
  int _arrivals = 0;

  /// La feuille panier ouverte ; se termine quand elle a fini de sortir.
  Future<void>? _sheet;

  late final PosCubit _cubit = context.read<PosCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.open(widget.academicYearId));
  }

  @override
  void didUpdateWidget(_PosView old) {
    super.didUpdateWidget(old);
    if (old.academicYearId != widget.academicYearId) {
      unawaited(_cubit.open(widget.academicYearId));
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<CartBeneficiary?> _pickStudent(BuildContext context) =>
      showKubaPopin<CartBeneficiary>(
        context,
        BlocProvider(
          create: (_) =>
              getIt<PosStudentCubit>(param1: widget.academicYearId)..load(),
          child: const TightTextTheme(child: PosStudentPopin()),
        ),
      );

  Future<void> _add(BoutiqueArticle article) async {
    final l10n = AppLocalizations.of(context)!;
    final added = await showKubaPopin<PosAddition>(
      context,
      TightTextTheme(
        child: PosAddPopin(
          article: article,
          state: _cubit.state,
          pickStudent: _pickStudent,
        ),
      ),
    );
    if (!mounted || added == null) return;
    _cubit.add(
      article,
      quantities: added.quantities,
      beneficiary: added.student,
    );
    final count = added.quantities.values.fold(0, (sum, n) => sum + n);
    _announce(
      l10n.boutiquePosAdded(
        article.label,
        count,
        PosText.due(_cubit.state.checkout),
      ),
    );
    final target = _body.currentState?.cartTarget();
    if (target == null) return;
    unawaited(
      etFlyToCart(
        context: context,
        from: added.from,
        to: target,
        color: BoutiqueFamilyStyle.accentOf(article.family),
        count: count,
        onArrive: () {
          if (mounted) setState(() => _arrivals++);
        },
      ),
    );
  }

  void _announce(String text) => unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    ),
  );

  void _openSheet() {
    if (_sheet != null) return;
    final cubit = _cubit;
    _sheet = showKubaPopin<void>(
      context,
      BlocBuilder<PosCubit, PosState>(
        bloc: cubit,
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;
          return TightTextTheme(
            child: KubaPopin(
              overtitle: l10n.boutiquePosTitle,
              title: l10n.boutiquePosCart,
              locked: state.collecting,
              body: _panel(state),
            ),
          );
        },
      ),
    ).whenComplete(() => _sheet = null);
  }

  Widget _panel(PosState state) => PosCartPanel(
    state: state,
    cubit: _cubit,
    levelLabels: widget.levelLabels,
    pickStudent: _pickStudent,
    arrivals: _arrivals,
    onCollect: _collect,
  );

  String? _cashier() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return null;
    final name = PersonNameFormat.full(
      lastName: user.lastName,
      firstName: user.firstName,
    );
    return name.isEmpty ? null : name;
  }

  void _collect() => unawaited(_cubit.collect(cashierName: _cashier()));

  /// La feuille sort d'abord, puis « Vente encaissée » entre (M12).
  Future<void> _showDone(PosDone done) async {
    final l10n = AppLocalizations.of(context)!;
    final sheet = _sheet;
    if (sheet != null) {
      Navigator.of(context, rootNavigator: true).pop();
      await sheet;
      await Future<void>.delayed(
        mounted ? etDuration(context, AppMotion.standard) : Duration.zero,
      );
      if (!mounted) return;
    }
    final exit = await showKubaPopin<PosDoneExit>(
      context,
      BlocProvider(
        create: (_) => getIt<SaleReceiptWatchCubit>()..watch(done.sale),
        child: TightTextTheme(
          child: KubaPopinMessages(
            child: PosDonePopin(
              done: done,
              ticketOf: (sale) => posTicketOf(l10n, sale, widget.levelLabels),
              onPrint: (context, sale) =>
                  posPrintTicket(context, sale, widget.levelLabels),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    _cubit.closeDone();
    if (exit == PosDoneExit.journal) {
      openBoutiqueJournal(context);
    } else {
      _body.currentState?.backToTop();
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<PosCubit, PosState>(
    listenWhen: (p, c) => p.done != c.done && c.done != null,
    listener: (_, state) => unawaited(_showDone(state.done!)),
    builder: (context, state) => PageActionShortcut(
      action: PageAction.find,
      onInvoke: _searchFocus.requestFocus,
      child: PageRefreshScope(
        onRefresh: _cubit.refresh,
        refreshOnSynced: true,
        child: PosBody(
          key: _body,
          state: state,
          cashierName: _cashier(),
          searchController: _search,
          searchFocus: _searchFocus,
          arrivals: _arrivals,
          onSearch: _cubit.search,
          onFamily: _cubit.showFamily,
          onArticle: _add,
          onRetry: _cubit.refresh,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onOpenSheet: _openSheet,
          panel: _panel(state),
        ),
      ),
    ),
  );
}
