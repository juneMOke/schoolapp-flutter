import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/preview/bulletins_preview_seal.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/preview/bulletins_preview_footer.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/preview/bulletins_preview_courses.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_unite_view.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_head.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un bulletin (R13) : son sceau, sa remise et ses cours, avant
/// d'ouvrir le bulletin officiel. ‹ › et ← → suivent l'ordre du palmarès ;
/// vider l'aperçu ferme la fenêtre.
///
/// Rend la ligne dont on veut voir le bulletin.
class BulletinsPreviewDialog extends StatefulWidget {
  final String classe;
  final BulletinsGestures gestures;
  final BulletinsRights rights;

  const BulletinsPreviewDialog({
    super.key,
    required this.classe,
    required this.gestures,
    required this.rights,
  });

  static Future<BulletinRow?> show(
    BuildContext context, {
    required String classe,
    required BulletinsGestures gestures,
    required BulletinsRights rights,
  }) {
    final bulletins = context.read<BulletinsCubit>();
    final cible = context.read<BulletinsCibleCubit>();
    final preview = context.read<BulletinPreviewCubit>();
    final remise = context.read<BulletinsRemiseCubit>();
    return etShowPopin<BulletinRow>(
      context,
      (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bulletins),
          BlocProvider.value(value: cible),
          BlocProvider.value(value: preview),
          BlocProvider.value(value: remise),
        ],
        child: ResultsBoardText(
          child: BulletinsPreviewDialog(
            classe: classe,
            gestures: gestures,
            rights: rights,
          ),
        ),
      ),
      blurred: true,
      overShell: true,
    );
  }

  @override
  State<BulletinsPreviewDialog> createState() => _BulletinsPreviewDialogState();
}

class _BulletinsPreviewDialogState extends State<BulletinsPreviewDialog> {
  bool _back = false;
  bool _moved = false;

  void _go(BulletinRow row, {required bool back}) {
    setState(() {
      _back = back;
      _moved = true;
    });
    widget.gestures.previewRow(row);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<BulletinPreviewCubit, BulletinPreviewState>(
        listenWhen: (p, c) => p.key != null && c.key == null,
        listener: (context, _) => ResultsSheetFrame.close(context),
        child: BlocBuilder<BulletinPreviewCubit, BulletinPreviewState>(
          // Vidé, l'aperçu garde son contenu le temps de se fermer.
          buildWhen: (_, c) => c.key != null,
          builder: _sheet,
        ),
      );

  Widget _sheet(BuildContext context, BulletinPreviewState preview) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<BulletinsCubit>().state;
    final cible = context.watch<BulletinsCibleCubit>().state;
    final rows = BulletinsRows.of(state, cible);
    final unite = state.selected;
    final index = rows.indexWhere((r) => r.key == preview.key);
    final row = index < 0 ? null : rows[index];
    final seuil = cible.results?.entete.seuil ?? 50;
    final etape = unite == null ? '' : BulletinsFormat.unite(l10n, unite);
    final previous = index > 0 ? () => _go(rows[index - 1], back: true) : null;
    final next = index >= 0 && index < rows.length - 1
        ? () => _go(rows[index + 1], back: false)
        : null;
    return ResultsSheetFrame(
      width: AppDimensions.buPreview,
      bodyKey: preview.key,
      onPrevious: previous,
      onNext: next,
      head: ResultsSheetHead(
        eyebrow: l10n.bulletinsPreviewEyebrow(widget.classe, etape),
        studentKey: preview.key,
        student: row == null
            ? null
            : ResultsSheetStudent(
                avatar: (size) => BulletinAvatar(row: row, size: size),
                name: row.fullName,
                place: row.place,
                percent: row.pourcentage,
                seuil: seuil,
                pills: [
                  ResultsSheetPill(
                    text: row.classe
                        ? bulletinRank(l10n, row)
                        : l10n.bulletinsNotRanked,
                  ),
                  if (row.classe)
                    if (bulletinMention(l10n, row, seuil) case final mention
                        when mention.isNotEmpty)
                      ResultsSheetPill(
                        text: mention,
                        ink: AppColors.rcvMentionInk,
                        fill: AppColors.rcvMentionVeil,
                      ),
                ],
              ),
        index: index,
        count: rows.length,
        back: _back,
        moved: _moved,
        onPrevious: previous,
        onNext: next,
      ),
      body: row == null
          ? const EteeloBarRowsSkeleton(rows: 5)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                BulletinsPreviewSeal(row: row),
                BulletinsPreviewCourses(
                  state: preview,
                  etape: etape,
                  seuil: seuil,
                  onRetry: () => widget.gestures.previewRow(row),
                ),
              ],
            ),
      footer: row == null
          ? null
          : BulletinsPreviewFooter(
              row: row,
              today: BulletinsUniteView.today(cible),
              gestures: widget.gestures,
              canDeliver: widget.rights.deliver,
            ),
    );
  }
}
