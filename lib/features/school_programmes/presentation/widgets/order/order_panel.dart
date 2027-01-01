import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/services/chapter_order.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/order/order_row.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/order_confirm_popin.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Changer l'ordre des chapitres, aux flèches ou en les faisant glisser. Rien
/// ne part avant la confirmation.
class OrderPanel extends StatefulWidget {
  final ProgrammeDetail programme;
  final bool online;

  final Future<GestureResult> Function(ChapterOrder order, String? message)
  save;

  /// Le programme enregistré, et les chapitres déplacés.
  final void Function(ProgrammeDetail programme, Set<String> moved) onSaved;

  /// L'écran montrait une version dépassée.
  final VoidCallback onOutdated;
  final VoidCallback onCancel;

  const OrderPanel({
    super.key,
    required this.programme,
    required this.online,
    required this.save,
    required this.onSaved,
    required this.onOutdated,
    required this.onCancel,
  });

  @override
  State<OrderPanel> createState() => _OrderPanelState();
}

class _OrderPanelState extends State<OrderPanel> {
  late ChapterOrder _order = ChapterOrder.of(widget.programme);

  ProgrammeDetail get _programme => widget.programme;

  void _apply(ChapterOrder? next, ProgrammeChapter chapter) {
    if (next == null) return;
    setState(() => _order = next);
    final l10n = AppLocalizations.of(context)!;
    final at = next.indexOf(chapter.id);
    SemanticsService.sendAnnouncement(
      View.of(context),
      l10n.opgMovedTo(
        chapter.title,
        at + 1,
        ProgrammeLabels.period(
          l10n,
          _programme.period(next.slots[at].periodId),
        ),
      ),
      Directionality.of(context),
    );
  }

  /// Les lignes de la liste : le titre d'une période, puis ses chapitres.
  List<({String? periodId, ProgrammeChapter? chapter})> get _lines => [
    for (final (period, _) in _programme.byPeriod) ...[
      (periodId: period?.id, chapter: null),
      for (final c in _order.chaptersOf(period?.id))
        (periodId: period?.id, chapter: c),
    ],
  ];

  void _drop(int from, int to) {
    final lines = _lines;
    final moved = lines.removeAt(from);
    final target = to > from ? to - 1 : to;
    final chapter = moved.chapter;
    if (chapter == null) return;
    // Lâché au-dessus de la première période : en tête de celle-ci.
    var head = target - 1;
    while (head > 0 && lines[head].chapter != null) {
      head--;
    }
    if (head < 0) head = 0;
    _apply(
      _order.place(
        chapter.id,
        lines[head].periodId,
        target <= head ? 0 : target - head - 1,
      ),
      chapter,
    );
  }

  Future<void> _confirm() async {
    final order = _order;
    final done = await showKubaPopin<GestureResult>(
      context,
      OrderConfirmPopin(order: order, save: (m) => widget.save(order, m)),
    );
    if (done == null || !mounted) return;
    switch (done) {
      case GestureDone(:final programme):
        widget.onSaved(programme, {for (final m in order.moves) m.chapter.id});
      case GestureOutdated():
        widget.onOutdated();
      case GestureFailed():
        break;
    }
  }

  Future<void> _cancel() async {
    if (_order.dirty && !await confirmDiscardChanges(context)) return;
    if (mounted) widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = _lines;
    return RouteExitGuard(
      hasUnsavedWork: () => _order.dirty,
      confirmExit: () => confirmDiscardChanges(context),
      child: ResultsPanel(
        icon: Icons.layers_outlined,
        tone: AppColors.bleuArdoise,
        toneSoft: AppColors.bleuArdoiseSoft,
        title: l10n.opgChangeOrder,
        subtitle: l10n.opgOrderHint,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReorderableListView.builder(
              // La page défile, pas la liste.
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: lines.length,
              onReorder: _drop,
              itemBuilder: (context, i) {
                final (:periodId, :chapter) = lines[i];
                return chapter == null
                    ? _period(l10n, periodId, first: i == 0)
                    : OrderRow(
                        key: ValueKey(chapter.id),
                        order: _order,
                        chapter: chapter,
                        line: i,
                        onMove: (next) => _apply(next, chapter),
                      );
              },
            ),
            const Divider(height: AppSpacing.xl),
            _foot(l10n),
          ],
        ),
      ),
    );
  }

  Widget _period(
    AppLocalizations l10n,
    String? periodId, {
    bool first = false,
  }) {
    final period = _programme.period(periodId);
    final chapters = _order.chaptersOf(periodId);
    final lessons = chapters.fold(0, (sum, c) => sum + c.lessons.length);
    return Padding(
      key: ValueKey('period-$periodId'),
      padding: EdgeInsets.only(
        top: first ? 0 : AppSpacing.md,
        bottom: AppSpacing.sm,
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              ProgrammeLabels.period(l10n, period),
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
          ),
          Text(
            [
              if (period?.closed ?? false) l10n.opgPeriodClosed,
              l10n.opgChapters(chapters.length),
              if (chapters.isNotEmpty) l10n.opgLessons(lessons),
            ].join(', '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    );
  }

  Widget _foot(AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.md,
    children: [
      Semantics(
        liveRegion: true,
        child: Text(
          l10n.opgMoved(_order.dirty ? _order.moves.length : 0),
          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          KubaButton(
            label: l10n.cancel,
            tone: KubaButtonTone.outline,
            onPressed: _cancel,
          ),
          KubaButton(
            label: l10n.opgSave,
            icon: Icons.check_rounded,
            onPressed: _order.dirty && widget.online ? _confirm : null,
          ),
        ],
      ),
    ],
  );
}
