import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_error_type.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Rendu de l'aperçu — couture de test : le vrai aperçu rasterise par canal
/// de plateforme et ne se monte pas en test widget.
typedef DossierSheetPreview =
    Widget Function(BuildContext context, EditiqueDocument document);

/// I6, R13 : la fiche d'inscription composée par le serveur (Q9 : ses
/// manques sont ceux du dossier, rien n'est calculé ici). En-tête « Fiche
/// d'inscription · {référence} » + nom ; bandeau photo AU-DESSUS de la page
/// (Q12) ; états du §5 ; pied commun des sorties papier. Plein écran sous le
/// seuil des modales (aperçu à la largeur sur téléphone).
Future<void> showDossierSheetDialog(
  BuildContext context, {
  required EditiqueDocumentEvent request,
  required String studentName,
  required bool hasPhoto,
  VoidCallback? onAddPhoto,
  EditiqueDocumentBloc? bloc,
  DossierSheetPreview? preview,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (_) => DossierSheetView(
      request: request,
      studentName: studentName,
      hasPhoto: hasPhoto,
      onAddPhoto: onAddPhoto,
      bloc: bloc,
      preview: preview,
    ),
  );
}

class DossierSheetView extends StatefulWidget {
  /// L'émission (en ligne) ou la restitution d'une fiche gardée (hors ligne).
  final EditiqueDocumentEvent request;
  final String studentName;
  final bool hasPhoto;

  /// « Ajouter une photo » : la fenêtre se ferme, puis la prise de vue
  /// s'ouvre (`null` sans le droit : le bandeau se lit seulement).
  final VoidCallback? onAddPhoto;

  /// Le BLoC imposé (tests) ; sinon celui du conteneur, fermé avec la vue.
  final EditiqueDocumentBloc? bloc;
  final DossierSheetPreview? preview;

  const DossierSheetView({
    super.key,
    required this.request,
    required this.studentName,
    required this.hasPhoto,
    this.onAddPhoto,
    this.bloc,
    this.preview,
  });

  @override
  State<DossierSheetView> createState() => _DossierSheetViewState();
}

class _DossierSheetViewState extends State<DossierSheetView> {
  late final EditiqueDocumentBloc _bloc =
      widget.bloc ?? getIt<EditiqueDocumentBloc>();

  @override
  void initState() {
    super.initState();
    // Posté une seule fois : un second envoi re-servirait la fiche, mais
    // rien ne justifie un aller-retour de plus.
    _bloc.add(widget.request);
  }

  @override
  void dispose() {
    if (widget.bloc == null) _bloc.close();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  void _addPhoto() {
    _close();
    widget.onAddPhoto?.call();
  }

  void _reconnect() {
    _close();
    PermissionGate.maybeBlocOf(context)?.add(const AuthLogoutRequested());
  }

  /// Imprimer et partager passent par un canal natif qui peut ne pas
  /// répondre : l'échec se dit, la fiche reste à l'écran.
  Future<void> _platform(Future<Object?> Function() action) async {
    final message = AppLocalizations.of(context)!.documentViewerActionFailed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await action();
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screen = MediaQuery.sizeOf(context);
    final maxWidth = (screen.width * AppDimensions.documentViewerWidthRatio)
        .clamp(
          AppDimensions.documentViewerMaxWidth,
          AppDimensions.documentViewerWideMaxWidth,
        )
        .toDouble();
    return BlocBuilder<EditiqueDocumentBloc, EditiqueDocumentState>(
      bloc: _bloc,
      builder: (context, state) {
        final document = state.status == EditiqueDocumentStatus.success
            ? state.document
            : null;
        final number = document?.documentNumber;
        Future<void> print() {
          final d = document!;
          return _platform(
            () =>
                Printing.layoutPdf(onLayout: (_) => d.bytes, name: d.fileName),
          );
        }

        Future<void> share() {
          final d = document!;
          return _platform(
            () => Printing.sharePdf(bytes: d.bytes, filename: d.fileName),
          );
        }

        return PageActionShortcut(
          action: PageAction.print,
          onInvoke: document == null ? null : print,
          child: EteeloAdaptiveDialog(
            clipBehavior: Clip.antiAlias,
            insetPadding: const EdgeInsets.all(AppSpacing.lg),
            maxWidth: maxWidth,
            maxHeight: screen.height * AppDimensions.dialogMaxHeightRatio,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DocumentViewerHeader(
                  eyebrow: number == null || number.trim().isEmpty
                      ? l10n.pdSheet
                      : l10n.pdSheetEyebrow(number),
                  title: widget.studentName,
                  onClose: _close,
                ),
                const Divider(height: 1, color: AppColors.border),
                if (document != null && !widget.hasPhoto)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: DossierSheetPhotoBanner(
                      onAddPhoto: widget.onAddPhoto == null ? null : _addPhoto,
                    ),
                  ),
                Flexible(child: _body(state, document)),
                const Divider(height: 1, color: AppColors.border),
                DocumentViewerFooter(
                  onPrint: document == null ? null : print,
                  onShare: document == null ? null : share,
                  onClose: _close,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(EditiqueDocumentState state, EditiqueDocument? document) {
    if (document != null) {
      return widget.preview?.call(context, document) ??
          EteeloPdfPreview(bytes: document.bytes, fileName: document.fileName);
    }
    if (state.status != EditiqueDocumentStatus.failure) {
      return const DossierSheetGhostPage();
    }
    return DossierSheetError(
      type: state.errorType ?? EditiqueErrorType.server,
      canRetry: state.canRetry,
      // Rejoue la MÊME demande ; seul `canRetry` l'autorise (une issue
      // inconnue ne se rejoue pas).
      onRetry: () => _bloc.add(widget.request),
      onReconnect: _reconnect,
      serverDetail: state.serverDetail,
    );
  }
}
