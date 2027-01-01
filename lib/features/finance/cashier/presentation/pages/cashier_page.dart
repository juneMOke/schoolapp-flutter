import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/navigation/cashier_account_transition.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_address.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/pages/cashier_body.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/hero/cashier_suggest_field.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Finances ▸ Encaissement (v2) : retrouver l'élève (R1, R2), lu sur la
/// tablette. Cycle, classe, recherche et page vivent dans l'adresse ; F5,
/// Ctrl+R, la page tirée ou la fin d'une synchro relisent en les gardant.
class CashierPage extends StatelessWidget {
  const CashierPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CashierSearchCubit>(),
    child: const TightTextTheme(child: _CashierView()),
  );
}

class _CashierView extends StatefulWidget {
  const _CashierView();

  @override
  State<_CashierView> createState() => _CashierViewState();
}

class _CashierViewState extends State<_CashierView> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _started = false;
  String? _flashId;
  int _flashes = 0;
  int _returns = 0;

  CashierSearchCubit get _cubit => context.read<CashierSearchCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      _apply(
        CashierAddress.fromParams({
          for (final key in CashierAddress.keys)
            key: LocationQuery.read(router, key),
        }),
      );
    }
    // Chaque page demande son année : l'ancienne Facturation la supposait.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
    });
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year != null) await _cubit.load(year);
  }

  void _apply(CashierQuery query) {
    if (_text.text != query.text) _text.text = query.text;
    _cubit.apply(query);
  }

  List<CashierStudent> _suggest(String text) {
    final students = _cubit.state.snapshot?.students ?? const [];
    return CashierSearch.matching(students, _cubit.state.query.withText(text));
  }

  String _metaOf(CashierStudent s) => [?s.levelName, ?s.matricule].join(' · ');

  /// Le compte de l'élève ; au retour, la liste se relit et sa ligne
  /// clignote (R10).
  Future<void> _open(CashierStudent student) async {
    await context.push(AppRoutesNames.cashierAccountPath(student.studentId));
    if (!mounted) return;
    // M5 : la liste revient de la gauche, à la même position.
    setState(() => _returns++);
    await _cubit.refresh();
    if (!mounted) return;
    setState(() {
      _flashId = student.studentId;
      _flashes++;
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (p, c) =>
            p.context?.academicYear.id != c.context?.academicYear.id,
        listener: (_, _) => _load(),
        child: BlocBuilder<CashierSearchCubit, CashierSearchState>(
          builder: (context, state) => LocationParamsSync(
            current: CashierAddress.toParams(state.query),
            quietKeys: CashierAddress.quietKeys,
            onLocation: (values) => _apply(CashierAddress.fromParams(values)),
            child: PageActionShortcut(
              action: PageAction.find,
              onInvoke: _focus.requestFocus,
              child: PageRefreshScope(
                onRefresh: _cubit.refresh,
                refreshOnSynced: true,
                refreshOnPulled: true,
                child: AppPageBackground(
                  width: PageContentWidth.wide,
                  scrollable: true,
                  child: CashierReturnGlide(
                    trigger: _returns,
                    child: CashierBody(
                      state: state,
                      yearName: context
                          .select<AcademicYearContextBloc, String?>(
                            (b) => b.state.context?.academicYear.name,
                          ),
                      studentField: CashierSuggestField(
                        controller: _text,
                        focusNode: _focus,
                        suggest: _suggest,
                        metaOf: _metaOf,
                        onChanged: (text) =>
                            _cubit.apply(_cubit.state.query.withText(text)),
                        onOpen: _open,
                      ),
                      onQuery: _apply,
                      onOpen: _open,
                      onRetry: _cubit.refresh,
                      flashId: _flashId,
                      flashTrigger: _flashes,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
