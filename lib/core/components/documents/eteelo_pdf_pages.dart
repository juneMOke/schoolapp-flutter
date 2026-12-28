import 'dart:collection';

// `printing` n'exporte ni ce widget ni ses pages ; `PdfPreview`, sa version
// publique, ne laisse pas corriger l'erreur décrite plus bas.
// ignore: implementation_imports
import 'package:printing/src/preview/custom.dart';
// ignore: implementation_imports
import 'package:printing/src/preview/page.dart';

/// Les pages d'un PDF : l'aperçu de `printing`, sans sa barre d'actions, et
/// sans son erreur à la fermeture.
///
/// `printing` 5.14.3 vide sa liste de pages en se fermant. Un second rendu
/// encore en vol (fenêtre redimensionnée, zoom) y range ensuite sa page à un
/// rang qui n'existe plus : `RangeError`, remontée à chaque fermeture trop
/// rapide. La liste d'ici laisse tomber cette page, que personne ne verra.
///
/// À retirer quand `printing` vérifiera `mounted` après `toPng()`.
class EteeloPdfPages extends PdfPreviewCustom {
  const EteeloPdfPages({
    super.key,
    required super.build,
    super.maxPageWidth,
    super.onError,
    super.scrollViewDecoration,
    super.pdfPreviewPageDecoration,
    super.previewPageMargin,
    super.loadingWidget,
  });

  @override
  PdfPreviewCustomState createState() => _EteeloPdfPagesState();
}

class _EteeloPdfPagesState extends PdfPreviewCustomState {
  late final _pages = _PageList(isOpen: () => mounted);

  @override
  List<PdfPreviewPageData> get pages => _pages;
}

class _PageList extends ListBase<PdfPreviewPageData> {
  _PageList({required this.isOpen});

  final bool Function() isOpen;
  final List<PdfPreviewPageData> _items = [];

  @override
  int get length => _items.length;

  @override
  set length(int value) => _items.length = value;

  @override
  PdfPreviewPageData operator [](int index) => _items[index];

  @override
  void operator []=(int index, PdfPreviewPageData value) {
    if (isOpen()) _items[index] = value;
  }

  @override
  void add(PdfPreviewPageData element) {
    if (isOpen()) _items.add(element);
  }
}
