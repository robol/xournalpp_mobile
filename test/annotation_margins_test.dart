import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:xournalpp/layer_contents/XppImage.dart';
import 'package:xournalpp/layer_contents/XppStroke.dart';
import 'package:xournalpp/layer_contents/XppTexImage.dart';
import 'package:xournalpp/layer_contents/XppText.dart';
import 'package:xournalpp/src/AnnotationMargins.dart';
import 'package:xournalpp/src/PdfExporter.dart';
import 'package:xournalpp/src/TransparentImage.dart';
import 'package:xournalpp/src/XppBackground.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/src/XppLayer.dart';
import 'package:xournalpp/src/XppPage.dart';
import 'package:xournalpp/src/XppPickedFile.dart';

Future<XppFile> _copy(XppFile source, AnnotationMarginOptions options) =>
    const AnnotationMarginService().createCopy(
      source,
      options,
      resolvePdf: (_) => throw StateError('Unexpected PDF lookup'),
      onUnavailable: (_, _) => throw StateError('Unexpected missing PDF'),
    );

void main() {
  test(
    'solid copy preserves every layer, coordinates and paper geometry',
    () async {
      final size = XppPageSize(width: 200, height: 300);
      final image = XppImage(
        data: Uint8List.fromList(kTransparentImage),
        topLeft: const Offset(10, 20),
        bottomRight: const Offset(30, 40),
      );
      final stroke = XppStroke.byTool(
        tool: XppStrokeTool.HIGHLIGHTER,
        color: const Color(0xffffff00),
        points: [
          XppStrokePoint(x: 10, y: 20, width: 4),
          XppStrokePoint(x: 30, y: 50, width: 7),
        ],
      );
      final source = XppFile(
        title: 'Source',
        previewImage: kTransparentImage,
        pages: [
          XppPage(
            pageSize: size,
            background: XppBackgroundSolidGraph(
              size: size,
              color: const Color(0xffefefef),
            ),
            layers: [
              XppLayer(
                content: [
                  stroke,
                  XppText(
                    text: 'Notes',
                    offset: const Offset(24, 50),
                    size: 12,
                    color: const Color(0xff000000),
                    fontFamily: 'Sans',
                  ),
                ],
              ),
              XppLayer(
                content: [
                  image,
                  XppTexImage(
                    text: 'x^2',
                    topLeft: const Offset(30, 40),
                    bottomRight: const Offset(90, 60),
                    color: const Color(0xff000000),
                  ),
                ],
              ),
            ],
          ),
          XppPage.empty(),
        ],
      );
      final before = source.toXmlString();
      final result = await _copy(source, const AnnotationMarginOptions());
      expect(result.title, 'Source_margins');
      expect(result.storage, isNull);
      expect(result.storageNotebook, isNull);
      expect(result.pages![0].pageSize!.width, 300);
      expect(result.pages![0].pageSize!.height, 300);
      expect(
        result.pages![1].pageSize!.width,
        closeTo(XppPageSize.a4.width! * 1.5, 0.001),
      );
      final bg = result.pages![0].background as XppBackgroundSolidGraph;
      expect(bg.size!.width, 300);
      expect(bg.color, const Color(0xffefefef));
      expect(
        result.pages![0].layers!.map((l) => l.toXmlElement().toXmlString()),
        source.pages![0].layers!.map((l) => l.toXmlElement().toXmlString()),
      );
      // A copy must not share mutable stroke or image state.
      final copyImage = result.pages![0].layers![1].content![0] as XppImage;
      expect(copyImage.data, isNot(same(image.data)));
      copyImage.data![0] = 0;
      (result.pages![0].layers![0].content![0] as XppStroke).fill = 100;
      expect(source.toXmlString(), before);
    },
  );

  test('millimeter margins are constant across mixed paper sizes and survive XOPP save', () async {
    final source = XppFile(
      title: 'Source',
      pages: [
        XppPage.empty(),
        XppPage(
          pageSize: XppPageSize(width: 400, height: 200),
          background: XppBackgroundSolidPlain(
            size: XppPageSize(width: 400, height: 200),
          ),
          layers: [XppLayer.empty()],
        ),
      ],
    );
    final result = await _copy(
      source,
      const AnnotationMarginOptions(
        unit: AnnotationMarginUnit.millimeters,
        amount: 100,
      ),
    );
    final added = 100 * 72 / 25.4;
    for (var i = 0; i < 2; i++) {
      expect(
        result.pages![i].pageSize!.width,
        closeTo(source.pages![i].pageSize!.width! + added, 0.001),
      );
    }
    final reopened = await XppFile.fromXppPickedFile(
      XppPickedFile(await result.toUint8ListAsync(), fileName: 'margins.xopp'),
      null,
      (_, _) => throw StateError('Unexpected PDF'),
    );
    expect(
      reopened.pages!.map((page) => page.pageSize!.width),
      result.pages!.map((page) => page.pageSize!.width),
    );
  });

  test(
    'invalid options and unsupported backgrounds fail without mutation',
    () async {
      final source = XppFile.empty();
      for (final amount in [0.0, -1.0, double.nan, double.infinity, 301.0]) {
        await expectLater(
          _copy(source, AnnotationMarginOptions(amount: amount)),
          throwsArgumentError,
        );
      }
      final page = source.pages!.first;
      final originalSize = page.pageSize;
      page.background = XppBackgroundPreserved('<background type="pixmap"/>');
      await expectLater(
        _copy(source, const AnnotationMarginOptions()),
        throwsA(isA<PdfExportException>()),
      );
      expect(page.pageSize, same(originalSize));
      expect(page.background, isA<XppBackgroundPreserved>());
    },
  );
}
