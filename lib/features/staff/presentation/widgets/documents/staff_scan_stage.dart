import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/camera/camera_viewfinder_gateway.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/camera_opener.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/widgets/capture_camera_body.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/widgets/photo_dark_controls.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/widgets/photo_viewfinder.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le viseur en direct : le flux dans un cadre A4, la consigne, le
/// déclencheur et l'import. Sans caméra, l'import seul.
class StaffScanLive extends StatelessWidget {
  /// `null` pendant l'ouverture.
  final CameraOpening? opening;
  final bool busy;
  final ValueChanged<CameraSession> onShoot;
  final VoidCallback onImport;
  final VoidCallback onRetry;

  const StaffScanLive({
    super.key,
    required this.opening,
    required this.busy,
    required this.onShoot,
    required this.onImport,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opening = this.opening;
    if (opening is CameraUnavailable) {
      final cause = cameraBlockTexts(l10n, opening.reason).message;
      return CaptureProblemCard(
        icon: Icons.videocam_off_rounded,
        title: l10n.hrAgentCameraOff,
        message: '$cause ${l10n.hrAgentCameraOffMessage}',
        actionLabel: l10n.hrAgentDocumentImport,
        onAction: onImport,
        onRetry: opening.reason.canRetry ? onRetry : null,
      );
    }
    final session = opening is CameraOpened ? opening.session : null;
    return Column(
      children: [
        Expanded(
          child: StaffScanFrame(
            child: session == null
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.orDoux),
                  )
                : _preview(context, session),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.hrAgentCameraTip,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.onPhotoCaptureMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: PhotoDarkPillButton(
                  label: l10n.photoImport,
                  icon: Icons.upload_rounded,
                  onPressed: busy ? null : onImport,
                ),
              ),
            ),
            PhotoShutterButton(
              semanticLabel: l10n.hrAgentCameraShoot,
              onPressed: session == null || busy
                  ? null
                  : () => onShoot(session),
            ),
            const Spacer(),
          ],
        ),
      ],
    );
  }

  Widget _preview(BuildContext context, CameraSession session) {
    final portrait =
        PhotoViewfinder.streamFollowsDevice() &&
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final ratio = session.previewAspectRatio;
    const reference = AppDimensions.photoViewfinderReference;
    // Tout le champ de la caméra se voit : ce que le cadre rognerait serait
    // pourtant sur la photo.
    return FittedBox(
      child: SizedBox(
        width: reference * (portrait ? 1 : ratio),
        height: reference * (portrait ? ratio : 1),
        child: session.buildPreview(),
      ),
    );
  }
}

/// La photo prise : la reprendre, ou la joindre.
class StaffScanReview extends StatelessWidget {
  final CapturedDocument shot;
  final VoidCallback onRetake;
  final VoidCallback onAttach;

  const StaffScanReview({
    super.key,
    required this.shot,
    required this.onRetake,
    required this.onAttach,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: StaffScanFrame(
            child: InteractiveViewer(
              child: Image.memory(
                shot.bytes,
                fit: BoxFit.contain,
                semanticLabel: l10n.hrAgentCameraPreview,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            PhotoDarkPillButton(
              label: l10n.hrAgentCameraRetake,
              icon: Icons.refresh,
              onPressed: onRetake,
            ),
            PhotoDarkPillButton(
              label: l10n.hrAgentCameraAttach,
              icon: Icons.check,
              primary: true,
              onPressed: onAttach,
            ),
          ],
        ),
      ],
    );
  }
}

/// Le cadre doré d'une feuille A4, qui rétrécit avec la hauteur laissée.
class StaffScanFrame extends StatelessWidget {
  final Widget child;

  const StaffScanFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.staffScanMaxWidth,
      ),
      child: AspectRatio(
        aspectRatio: AppDimensions.staffScanAspect,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.orDoux, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    ),
  );
}
