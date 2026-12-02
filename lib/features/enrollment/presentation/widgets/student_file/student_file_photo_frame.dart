import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/avatars/person_photo_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_photo_source.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/student_photo/presentation/edit/student_photo_launcher.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_capture_support.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Cadre photo d'identité du bandeau (V13) : 3:4, bord blanc. Sans photo,
/// les initiales et « Photo d'identité » ; la pastille appareil photo dit
/// qu'un appui la prend (ou la recadre). Seul le secrétariat le peut : sans
/// le droit, sur une session gelée ou sans prise de vue, le cadre se lit.
class StudentFilePhotoFrame extends StatelessWidget {
  final String studentId;
  final String studentName;
  final String initials;
  final bool compact;

  const StudentFilePhotoFrame({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.initials,
    this.compact = false,
  });

  double get _width => compact
      ? AppDimensions.dossierPhotoCompactWidth
      : AppDimensions.dossierPhotoWidth;
  double get _height => compact
      ? AppDimensions.dossierPhotoCompactHeight
      : AppDimensions.dossierPhotoHeight;

  @override
  Widget build(BuildContext context) {
    final frame = _frame(context, editable: false);
    if (!photoCaptureSupported) return frame;
    return PermissionGate.access(
      kStudentPhotoWriteAccess,
      fallback: frame,
      child: SessionWriteGate.builder(
        builder: (context, blocksWrites) =>
            blocksWrites ? frame : _editable(context),
      ),
    );
  }

  Widget _editable(BuildContext context) {
    final key = PersonPhotoScope.maybeOf(context)?.photoKeyOf(studentId);
    if (key == null) return _tappable(context, hasPhoto: false);
    return ValueListenableBuilder<String?>(
      valueListenable: key,
      builder: (context, value, _) =>
          _tappable(context, hasPhoto: value != null),
    );
  }

  Widget _tappable(BuildContext context, {required bool hasPhoto}) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: hasPhoto ? l10n.studentFilePhotoChange : l10n.studentFilePhotoAdd,
      excludeSemantics: true,
      child: Tooltip(
        message: hasPhoto
            ? l10n.studentFilePhotoChange
            : l10n.studentFilePhotoAdd,
        child: InkWell(
          onTap: () => hasPhoto
              ? StudentPhotoLauncher.recrop(
                  context,
                  studentId: studentId,
                  studentName: studentName,
                )
              : StudentPhotoLauncher.capture(
                  context,
                  studentId: studentId,
                  studentName: studentName,
                ),
          child: _frame(context, editable: true),
        ),
      ),
    );
  }

  Widget _frame(BuildContext context, {required bool editable}) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppDimensions.dossierPhotoRadius);
    final empty = Container(
      width: _width,
      height: _height,
      alignment: Alignment.center,
      color: AppColors.surfaceAlt,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            initials,
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.studentFilePhotoLabel.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMuted,
                letterSpacing: AppDimensions.dossierLabelLetterSpacing,
              ),
            ),
          ],
        ],
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: AppColors.surface,
              width: AppDimensions.dossierPhotoBorder,
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: PersonPhotoOr(
              personId: studentId,
              size: _width,
              frameHeight: _height,
              frameRadius: radius,
              fallback: empty,
            ),
          ),
        ),
        if (editable)
          Positioned(
            right: AppSpacing.sm,
            bottom: AppSpacing.sm,
            child: Container(
              width: AppDimensions.dossierCameraBadge,
              height: AppDimensions.dossierCameraBadge,
              decoration: const BoxDecoration(
                color: AppColors.terreCuite,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_camera_outlined,
                size: AppDimensions.dossierCameraIcon,
                color: AppColors.textOnDark,
              ),
            ),
          ),
      ],
    );
  }
}
