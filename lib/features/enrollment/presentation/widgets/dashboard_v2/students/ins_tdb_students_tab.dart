import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_chips.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_export.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_chips_bar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_filters.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_results.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;

/// La requête de l'onglet : 12 par page, les plus récents d'abord, la
/// colonne Arriérés selon les données de l'an dernier (§4, §6).
const insTdbStudentsBase = StudentDirectoryQuery(
  sort: DirectorySort.newest,
  arrearsAuto: true,
  size: 12,
);

/// E · Liste nominative (onglet Élèves). Les filtres vivent dans l'adresse
/// ([filter]) ; l'onglet les applique et rend la main par [onFilter].
class InsTdbStudentsTab extends StatefulWidget {
  final InsTdbStudentFilter filter;

  /// `null` tant que la vue d'ensemble n'est pas lue.
  final bool? arrears;
  final List<InsTdbClassOption> classes;

  /// L'effectif de l'école : « 21 élèves sur 468 ».
  final int? total;
  final bool compact;
  final ValueChanged<InsTdbStudentFilter> onFilter;

  /// Une correction sans geste (filtre refusé) : elle remplace l'entrée
  /// d'historique au lieu d'en ajouter une. Par défaut, [onFilter].
  final ValueChanged<InsTdbStudentFilter>? onCorrect;

  const InsTdbStudentsTab({
    super.key,
    required this.filter,
    required this.arrears,
    required this.classes,
    required this.compact,
    required this.onFilter,
    this.onCorrect,
    this.total,
  });

  @override
  State<InsTdbStudentsTab> createState() => _InsTdbStudentsTabState();
}

class _InsTdbStudentsTabState extends State<InsTdbStudentsTab> {
  late final _search = TextEditingController(text: widget.filter.q);
  Timer? _debounce;
  String? _lit;
  int _litTrigger = 0;

  /// Sans arriérés à servir, le filtre Arriérés est refusé (422) : il ne
  /// part pas, et quitte l'adresse.
  InsTdbStudentFilter get _effective =>
      widget.arrears == true ? widget.filter : widget.filter.withoutArrears();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(InsTdbStudentsTab old) {
    super.didUpdateWidget(old);
    // L'adresse a changé de recherche (lien, Précédent) : le champ suit.
    // Une simple reconstruction du parent ne touche pas à la frappe.
    if (old.filter.q != widget.filter.q &&
        widget.filter.q != _search.text.trim()) {
      _debounce?.cancel();
      _search.text = widget.filter.q;
    }
    if (old.filter != widget.filter || old.arrears != widget.arrears) _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _load() {
    if (widget.arrears == false && widget.filter.arrears != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _correct(widget.filter.withoutArrears());
      });
    }
    final query = _effective.applyTo(insTdbStudentsBase);
    final cubit = context.read<StudentDirectoryCubit>();
    if (cubit.state.status != StudentDirectoryStatus.initial &&
        cubit.state.query == query) {
      return;
    }
    _lit = null;
    cubit.load(query);
  }

  /// Un filtre Arriérés refusé — 403 sans le droit `finance.charge.read`,
  /// 422 `ARREARS_NOT_AVAILABLE` quand la vue d'ensemble affichée est
  /// périmée — quitte l'adresse, et la liste se relit sans lui.
  void _dropForbiddenArrears(StudentDirectoryState state) {
    final failure = state.failure;
    if (state.status != StudentDirectoryStatus.failure ||
        (failure is! UnauthorizedFailure && failure is! ValidationFailure) ||
        state.query.arrears == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.filter.arrears != null) {
        _correct(widget.filter.withoutArrears());
      }
    });
  }

  void _correct(InsTdbStudentFilter filter) =>
      (widget.onCorrect ?? widget.onFilter)(filter);

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.enrollmentDirectorySearchDebounce, () {
      if (mounted) widget.onFilter(widget.filter.copyWith(q: value));
    });
  }

  Future<void> _open(StudentDirectoryRow row) async {
    final enrollmentId = row.enrollmentId;
    if (enrollmentId == null) return;
    await EnrollmentNavigationHelper.openStudentFile(
      context,
      enrollmentId: enrollmentId,
      studentId: row.studentId,
    );
    if (!mounted) return;
    setState(() {
      _lit = row.studentId;
      _litTrigger++;
    });
  }

  void _export(CashReportFormat format) {
    final l10n = AppLocalizations.of(context)!;
    final query = context.read<StudentDirectoryCubit>().state.query;
    openInsTdbExport(
      context,
      title: l10n.insTdbStudentsTitle,
      reference: l10n.insTdbStudentsExportRef,
      format: format,
      loader: (f) => getIt<EnrollmentDirectoryRepository>().export(query, f),
    );
  }

  String _subtitle(AppLocalizations l10n, StudentDirectoryPage? page) {
    final shown = page?.totalElements;
    final total = widget.total;
    if (shown == null) return l10n.insTdbStudentsHint;
    if (_effective.isEmpty || total == null || total == shown) {
      return l10n.insTdbStudentsSubtitle(shown, formatCount(shown));
    }
    return l10n.insTdbStudentsSubtitleOf(
      shown,
      formatCount(shown),
      formatCount(total),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<StudentDirectoryCubit>().state;
    _dropForbiddenArrears(state);
    final cubit = context.read<StudentDirectoryCubit>();
    final exportable = (state.page?.totalElements ?? 0) > 0;
    const tone = AppColors.bleuArdoise;
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        EteeloExportButton.pdf(
          onPressed: exportable ? () => _export(CashReportFormat.pdf) : null,
        ),
        EteeloExportButton.excel(
          onPressed: exportable ? () => _export(CashReportFormat.xlsx) : null,
        ),
      ],
    );
    final names = {for (final c in widget.classes) c.id: c.name};
    // Sans le droit de voir les arriérés, la colonne n'est pas servie :
    // le filtre Arriérés n'est pas proposé.
    final arrearsOffered =
        widget.arrears == true && (state.page?.arrearsServed ?? true);
    final chips = insTdbChips(_effective, l10n, className: (id) => names[id]);
    return ResultsPanel(
      icon: Icons.groups_outlined,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbStudentsTitle,
      subtitle: _subtitle(l10n, state.page),
      action: widget.compact ? null : actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.compact) ...[
            actions,
            const SizedBox(height: AppSpacing.md),
          ],
          InsTdbStudentsFilters(
            filter: widget.filter,
            classes: widget.classes,
            arrears: arrearsOffered,
            search: _search,
            onSearch: _onSearch,
            onChanged: widget.onFilter,
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            InsTdbStudentsChipsBar(chips: chips, onChanged: widget.onFilter),
          ],
          const SizedBox(height: AppSpacing.lg),
          InsTdbStudentsResults(
            state: state,
            lit: _lit,
            litTrigger: _litTrigger,
            onOpen: _open,
            onPage: cubit.goToPage,
            onRetry: cubit.retry,
            onClear: widget.filter.isEmpty
                ? null
                : () => widget.onFilter(InsTdbStudentFilter.none),
          ),
        ],
      ),
    );
  }
}
