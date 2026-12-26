import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_touch_density.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/capture/camera/camera_viewfinder_gateway.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_gateway.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/capture/document_capture_service.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_scan_stage.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/camera_opener.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/widgets/camera_lifecycle_guard.dart';
import 'package:school_app_flutter/features/student_photo/presentation/capture/widgets/photo_dark_controls.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Numériser » une pièce : la caméra plein écran, un cadre A4, la photo
/// relue avant d'être jointe. Une caméra absente ou refusée laisse toujours
/// l'import d'un fichier.
class StaffScanPage extends StatefulWidget {
  /// La pièce attendue, telle que le socle la nomme.
  final String title;

  const StaffScanPage({super.key, required this.title});

  /// Rend la pièce jointe, ou `null` si l'on renonce.
  static Future<CapturedDocument?> open(BuildContext context, String title) =>
      Navigator.of(context, rootNavigator: true).push<CapturedDocument>(
        // M5 : la caméra s'ouvre et se ferme en fondu, sans glisser.
        PageRouteBuilder(
          fullscreenDialog: true,
          transitionDuration: etDuration(context, AppMotion.windowVeil),
          reverseTransitionDuration: etDuration(context, AppMotion.windowVeil),
          pageBuilder: (_, _, _) =>
              StaffTouchDensity(child: StaffScanPage(title: title)),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );

  @override
  State<StaffScanPage> createState() => _StaffScanPageState();
}

class _StaffScanPageState extends State<StaffScanPage> {
  late final CameraOpener _camera = CameraOpener(
    getIt<CameraViewfinderGateway>(),
    isTouch: !expectsPhysicalKeyboard,
  );
  CameraOpening? _opening;
  CapturedDocument? _shot;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void dispose() {
    unawaited(_camera.release());
    super.dispose();
  }

  Future<void> _open() async {
    if (_opening != null) setState(() => _opening = null);
    final opening = await _camera.open();
    if (!mounted || opening is CameraSuperseded) return;
    setState(() => _opening = opening);
  }

  /// La photo passe par les mêmes contrôles qu'un fichier : type lu à ses
  /// octets, position retirée, poids, empreinte.
  Future<void> _shoot(CameraSession session) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    CapturedDocument? shot;
    String? error;
    try {
      final result = await DocumentCaptureService(
        _ShotGateway(await session.capture()),
      ).capture(DocumentCaptureMode.scan);
      result.fold(
        (failure) => error = DocumentCaptureFlow.messageOf(
          l10n,
          failure,
          DocumentCapturePolicy.staffDocument,
        ),
        (document) => shot = document,
      );
    } catch (_) {
      error = l10n.hrAgentCameraFailed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _shot = shot;
    });
    if (shot != null) {
      await _camera.release();
    } else {
      AppSnackBar.showError(context, error ?? l10n.hrAgentCameraFailed);
    }
  }

  /// L'aperçu part avant son flux : il ne se dessine plus une fois refermé.
  void _suspend() {
    if (_shot == null) setState(() => _opening = null);
    unawaited(_camera.release());
  }

  void _retake() {
    setState(() => _shot = null);
    unawaited(_open());
  }

  Future<void> _import() async {
    if (_busy) return;
    setState(() => _busy = true);
    final picked = await getIt<DocumentCaptureFlow>().run(
      context,
      title: widget.title,
      policy: DocumentCapturePolicy.staffDocument,
      directMode: DocumentCaptureMode.importPdf,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (picked != null) Navigator.of(context).pop(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shot = _shot;
    return CameraLifecycleGuard(
      onSuspend: _suspend,
      onResume: () {
        if (_shot == null) unawaited(_open());
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).pop(),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: AppColors.photoViewfinder,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.hrAgentCamera} · ${widget.title}',
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.onPhotoCapture,
                            ),
                          ),
                        ),
                        PhotoDarkCloseButton(
                          tooltip: l10n.hrAgentClose,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: shot == null
                          ? StaffScanLive(
                              opening: _opening,
                              busy: _busy,
                              onShoot: _shoot,
                              onImport: () => unawaited(_import()),
                              onRetry: () => unawaited(_open()),
                            )
                          : StaffScanReview(
                              shot: shot,
                              onRetake: _retake,
                              onAttach: () => Navigator.of(context).pop(shot),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La photo déjà prise, présentée au service de capture comme une source.
class _ShotGateway implements DocumentCaptureGateway {
  final Uint8List bytes;

  const _ShotGateway(this.bytes);

  @override
  Future<RawCapture?> acquire(
    DocumentCaptureMode mode, {
    DocumentCapturePolicy policy = DocumentCapturePolicy.staffDocument,
  }) async => RawCapture(bytes: bytes);
}
