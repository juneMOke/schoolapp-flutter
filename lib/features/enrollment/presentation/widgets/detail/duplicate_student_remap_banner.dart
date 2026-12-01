import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/student_remap_repository.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dossier saisi hors ligne, refusé `DUPLICATE_STUDENT` : le serveur a
/// reconnu un élève existant. L'agent rattache le dossier à cet élève ; la
/// tablette réécrit tout ce qu'elle avait sous l'élève refusé, puis renvoie.
class DuplicateStudentRemapBanner extends StatefulWidget {
  final String enrollmentId;

  /// Appelé après un rattachement réussi (relire le dossier).
  final VoidCallback? onRemapped;

  const DuplicateStudentRemapBanner({
    super.key,
    required this.enrollmentId,
    this.onRemapped,
  });

  @override
  State<DuplicateStudentRemapBanner> createState() =>
      _DuplicateStudentRemapBannerState();
}

class _DuplicateStudentRemapBannerState
    extends State<DuplicateStudentRemapBanner> {
  List<ReviewNoteItem> _matches = const [];
  bool _busy = false;

  StudentRemapRepository? get _repository =>
      GetIt.I.isRegistered<StudentRemapRepository>()
      ? GetIt.I<StudentRemapRepository>()
      : null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = _repository;
    if (repository == null || widget.enrollmentId.isEmpty) return;
    final result = await repository.duplicateMatchesOf(widget.enrollmentId);
    if (!mounted) return;
    result.fold((_) {}, (matches) => setState(() => _matches = matches));
  }

  Future<void> _remap(ReviewNoteItem match) async {
    final repository = _repository;
    if (repository == null || _busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final result = await repository.remap(
      enrollmentId: widget.enrollmentId,
      toStudentId: match.studentId!,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold((_) => AppSnackBar.showError(context, l10n.remapFailed), (r) {
      switch (r) {
        case StudentRemapResult.remapped:
          setState(() => _matches = const []);
          AppSnackBar.showSuccess(context, l10n.remapDone);
          widget.onRemapped?.call();
        case StudentRemapResult.targetAlreadyEnrolled:
          AppSnackBar.showError(context, l10n.remapAlreadyEnrolled);
        case StudentRemapResult.notFound:
          AppSnackBar.showError(context, l10n.remapFailed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_matches.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final match = _matches.first;
    final number = match.matriculationNumber;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.feeStatusDueSoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.remapTitle,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.remapBody(number == null ? '' : l10n.remapMatricule(number)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SessionWriteGate(
            child: EteeloButton.primary(
              label: l10n.remapAction,
              icon: Icons.link_rounded,
              fullWidth: false,
              onPressed: _busy ? null : () => _remap(match),
            ),
          ),
        ],
      ),
    );
  }
}
