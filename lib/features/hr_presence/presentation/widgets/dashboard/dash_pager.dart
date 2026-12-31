import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une liste d'agents page par page, dix lignes d'abord. Une question neuve
/// ([question]) revient à la première page.
class DashPager extends StatefulWidget {
  final int total;
  final Object? question;

  /// « 1–10 sur 24 paiements » ; `null` : la liste compte des agents.
  final String Function(AppLocalizations l10n, int from, int to, int total)?
  range;

  /// Les lignes `[from, to[`.
  final Widget Function(int from, int to) builder;

  const DashPager({
    super.key,
    required this.total,
    required this.question,
    required this.builder,
    this.range,
  });

  @override
  State<DashPager> createState() => _DashPagerState();
}

class _DashPagerState extends State<DashPager> {
  int _size = HrPageSizePicker.sizes.first;
  int _page = 1;

  @override
  void didUpdateWidget(DashPager old) {
    super.didUpdateWidget(old);
    if (old.question != widget.question) _page = 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = widget.total;
    final pages = (total / _size).ceil().clamp(1, total + 1);
    final page = _page.clamp(1, pages);
    final from = (page - 1) * _size;
    final to = (from + _size).clamp(from, total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.builder(from, to),
        const SizedBox(height: AppSpacing.md),
        RegisterListFooter(
          range:
              widget.range?.call(l10n, total == 0 ? 0 : from + 1, to, total) ??
              l10n.hrDashRange(total == 0 ? 0 : from + 1, to, total),
          size: _size,
          page: page,
          pages: pages,
          onSize: (size) => setState(() {
            _size = size;
            _page = 1;
          }),
          onPage: (page) => setState(() => _page = page),
        ),
      ],
    );
  }
}
