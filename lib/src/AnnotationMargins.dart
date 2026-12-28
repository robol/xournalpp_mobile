import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:xournalpp/layer_contents/XppImage.dart';
import 'package:xournalpp/src/PdfExporter.dart';
import 'package:xournalpp/src/TransparentImage.dart';
import 'package:xournalpp/src/XppBackground.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/src/XppLayer.dart';
import 'package:xournalpp/src/XppPage.dart';
import 'package:xournalpp/src/XppPickedFile.dart';

enum AnnotationMarginUnit { percent, millimeters }

class AnnotationMarginOptions {
  const AnnotationMarginOptions({
    this.amount = 50,
    this.unit = AnnotationMarginUnit.percent,
    this.saveBackgroundSeparately = false,
  });

  final double amount;
  final AnnotationMarginUnit unit;
  final bool saveBackgroundSeparately;

  bool get isValid =>
      amount.isFinite &&
      amount > 0 &&
      amount <= (unit == AnnotationMarginUnit.percent ? 300 : 500);

  double addedWidth(double pageWidth) => switch (unit) {
    AnnotationMarginUnit.percent => pageWidth * amount / 100,
    AnnotationMarginUnit.millimeters => XppPageSize.pt2mm(amount),
  };
}

typedef PersistMarginPdf = Future<String> Function(XppPickedFile pdf);

/// Creates a new ordinary XOPP notebook. Neither the source notebook's storage
/// identity nor its mutable page, layer or content objects are shared.
class AnnotationMarginService {
  const AnnotationMarginService();

  Future<XppFile> createCopy(
    XppFile source,
    AnnotationMarginOptions options, {
    required PdfSourceResolver resolvePdf,
    required FileNotAvailableCallback onUnavailable,
    PersistMarginPdf? persistPdf,
  }) async {
    if (!options.isValid) throw ArgumentError('Invalid annotation margin.');
    final sourcePages = source.pages;
    if (sourcePages == null || sourcePages.isEmpty) {
      throw ArgumentError('The notebook has no pages.');
    }

    final pages = <XppPage>[];
    final pdfPages = <PdfMarginPage>[];
    final pdfIndices = <int>[];
    final usedPdfPages = <int>{};
    XppBackgroundPdf? originalPdf;
    final title = '${source.title ?? 'Untitled'}_margins';

    // Snapshot everything before resolving any external resources. Validate
    // unsupported backgrounds before creating an output PDF.
    for (final page in sourcePages) {
      final original = page.pageSize;
      final width = original?.width;
      final height = original?.height;
      if (width == null ||
          height == null ||
          !width.isFinite ||
          !height.isFinite ||
          width <= 0 ||
          height <= 0) {
        throw ArgumentError('Invalid source page dimensions.');
      }
      final expandedWidth = width + options.addedWidth(width);
      if (!expandedWidth.isFinite ||
          expandedWidth <= width ||
          expandedWidth > 14400 ||
          height > 14400) {
        throw ArgumentError('The widened page is too large.');
      }
      final size = XppPageSize(width: expandedWidth, height: height);
      final background = page.background;
      if (background is XppBackgroundPdf) {
        final reference = background.filename;
        final pageNumber = background.page;
        if (reference == null ||
            reference.isEmpty ||
            pageNumber == null ||
            pageNumber < 1) {
          throw const PdfExportException('Relink the PDF background first.');
        }
        originalPdf ??= background;
        if (originalPdf.filename != reference) {
          throw const PdfExportException(
            'Annotation margins currently support a single source PDF.',
          );
        }
        if (!usedPdfPages.add(pageNumber)) {
          throw const PdfExportException(
            'Repeated source PDF pages are not supported for annotation margins.',
          );
        }
        pdfIndices.add(pages.length);
        pdfPages.add((
          pageNumber: pageNumber,
          originalWidth: width,
          height: height,
          expandedWidth: expandedWidth,
        ));
      }
      pages.add(
        XppPage(
          pageSize: size,
          background: background is XppBackgroundPdf
              ? null
              : _widenSolid(background, size),
          layers: (page.layers ?? [XppLayer.empty()]).map((layer) {
            return XppLayer(
              content: (layer.content ?? <XppContent?>[])
                  .map(_copyContent)
                  .toList(),
            );
          }).toList(),
        ),
      );
    }

    if (originalPdf != null) {
      final picked = await resolvePdf(originalPdf);
      final bytes = await extendPdfBackgroundPages(picked.bytes, pdfPages);
      final pdf = XppPickedFile(
        bytes,
        fileName: '$title.pdf',
        fileExtension: 'pdf',
      );
      // A temporary cache path would break saved notebooks and recovery drafts.
      final reference =
          await (persistPdf ?? (pdf) => pdf.saveToPersistentPath())(pdf);
      for (var i = 0; i < pdfIndices.length; i++) {
        pages[pdfIndices[i]].background = XppBackgroundPdf(
          onUnavailable: onUnavailable,
          filename: reference,
          page: i + 1,
        );
      }
    }

    return XppFile(title: title, pages: pages, previewImage: kTransparentImage);
  }

  XppContent? _copyContent(XppContent? content) {
    if (content is XppImage) {
      return XppImage(
        data: content.data == null ? null : Uint8List.fromList(content.data!),
        topLeft: content.topLeft,
        bottomRight: content.bottomRight,
      );
    }
    return content?.translatedBy(Offset.zero);
  }

  XppBackground _widenSolid(XppBackground? background, XppPageSize size) =>
      switch (background) {
        XppBackgroundSolidLined b => XppBackgroundSolidLined(
          color: b.color,
          size: size,
        ),
        XppBackgroundSolidRuled b => XppBackgroundSolidRuled(
          color: b.color,
          size: size,
        ),
        XppBackgroundSolidGraph b => XppBackgroundSolidGraph(
          color: b.color,
          size: size,
        ),
        XppBackgroundSolidDot b => XppBackgroundSolidDot(
          color: b.color,
          size: size,
        ),
        XppBackgroundSolidPlain b => XppBackgroundSolidPlain(
          color: b.color,
          size: size,
        ),
        null => XppBackgroundSolidPlain(size: size),
        XppBackground b when b.type == XppBackgroundType.NONE =>
          XppBackgroundSolidPlain(size: size),
        _ => throw const PdfExportException(
          'Unsupported page background; no annotation copy was created.',
        ),
      };
}
