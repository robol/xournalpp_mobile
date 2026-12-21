import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xournalpp/layer_contents/XppStroke.dart';
import 'package:xournalpp/layer_contents/XppText.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/src/XppBackground.dart';
import 'package:xournalpp/src/XppPickedFile.dart';

XppPickedFile notebook(String layerXml, {String? fileName = 'notes.xopp'}) {
  final xml =
      '''<xournal><page width="200" height="300">
    <background type="solid" style="plain" color="#ffffff"/>
    <layer>$layerXml</layer>
  </page></xournal>''';
  final bytes = Uint8List.fromList(GZipEncoder().encode(utf8.encode(xml)));
  return XppPickedFile(
    bytes,
    path: 'content://provider/document/123',
    fileName: fileName,
  );
}

Future<XppFile> parseNotebook(XppPickedFile file) =>
    XppFile.fromXppPickedFile(file, null, (_, __) => throw StateError('PDF'));

void main() {
  test('filled strokes survive parsing, translation and async save', () async {
    final file = await parseNotebook(
      notebook(
        '<stroke tool="pen" color="#ff0000" fill="128" width="1">10 10 50 10 50 50 10 10</stroke>',
      ),
    );
    final stroke =
        file.pages!.single.layers!.single.content!.single as XppStroke;
    expect(stroke.fill, 128);
    expect((stroke.translatedBy(const Offset(3, 4)) as XppStroke).fill, 128);
    final saved = await file.toUint8ListAsync();
    final reloaded = await parseNotebook(XppPickedFile(saved));
    expect(
      (reloaded.pages!.single.layers!.single.content!.single as XppStroke).fill,
      128,
    );
  });
  test(
    'async save serializes a detached snapshot with PDF attributes',
    () async {
      final original = await parseNotebook(
        notebook('''
      <stroke tool="pen" color="#000000" width="1 2">10 20 30 40</stroke>
      <text font="Sans" size="12" x="1" y="2" color="#000000">First</text>
    '''),
      );
      original.previewImage = Uint8List.fromList([1, 2, 3]);
      original.pages!.single.background = XppBackgroundPdf(
        onUnavailable: (_, __) => throw StateError('not used'),
        filename: 'source.pdf',
        page: 3,
        domain: XppBackgroundImageDomain.ATTACH,
      );
      final expected = original.toXmlString();
      final saving = original.toUint8ListAsync();
      original.pages!.single.layers!.single.content!.clear();
      original.previewImage![0] = 99;
      final xml = utf8.decode(GZipDecoder().decodeBytes(await saving));
      expect(xml, expected);
      final reloaded = await parseNotebook(XppPickedFile(await saving));
      expect(reloaded.pages!.single.layers!.single.content, hasLength(2));
      final background = reloaded.pages!.single.background as XppBackgroundPdf;
      expect(background.filename, 'source.pdf');
      expect(background.page, 3);
    },
  );

  test('parses mixed content in order and accepts stroke whitespace', () async {
    final file = await parseNotebook(
      notebook('''
        <text font="Sans" size="12" x="1" y="2" color="#000000">First</text>
        <stroke tool="pen" color="#000000" width="1  2">
          10 20
          30\t40
        </stroke>
        <text font="Sans" size="12" x="3" y="4" color="#000000">Last</text>
      '''),
    );

    expect(file.title, 'notes');
    final content = file.pages!.single.layers!.single.content!;
    expect(content, hasLength(3));
    expect((content[0] as XppText).text, 'First');
    expect((content[1] as XppStroke).points, hasLength(2));
    expect((content[2] as XppText).text, 'Last');
  });

  test(
    'stroke serialization rounds to six significant digits and reloads',
    () async {
      final original = await parseNotebook(
        notebook(
          '''<stroke tool="pen" color="#000000" width="0.123456789 0.000000123456789">
        123.456789 -0.000000123456789 9999.99999 0
      </stroke>''',
        ),
      );
      final stroke =
          original.pages!.single.layers!.single.content!.single as XppStroke;
      final xml = stroke.toXmlElement();
      expect(xml.getAttribute('width'), '0.123457 1.23457e-7');
      expect(xml.children.single.value, '123.457 -1.23457e-7 10000.0 0.0');
      // Saving does not round the in-memory model.
      expect(stroke.points!.first.x, 123.456789);
      final saved = XppPickedFile(
        Uint8List.fromList(
          GZipEncoder().encode(utf8.encode(original.toXmlString())),
        ),
      );
      final reloaded = await parseNotebook(saved);
      final points =
          (reloaded.pages!.single.layers!.single.content!.single as XppStroke)
              .points!;
      expect(points.first.x, 123.457);
      expect(points.first.y, -1.23457e-7);
      expect(points.last.width, 1.23457e-7);
      expect(points.last.x, 10000);
    },
  );

  test('rejects unknown content before a lossy save', () async {
    await expectLater(
      parseNotebook(notebook('<unsupported/><text/>')),
      throwsA(isA<UnsupportedError>()),
    );
  });

  test('F6: malformed geometry and incomplete strokes fail on import', () async {
    await expectLater(
      parseNotebook(
        XppPickedFile(
          Uint8List.fromList(
            GZipEncoder().encode(
              utf8.encode(
                '<xournal><page width="NaN" height="300">'
                '<background type="solid" style="plain"/><layer/></page></xournal>',
              ),
            ),
          ),
        ),
      ),
      throwsFormatException,
    );
    await expectLater(
      parseNotebook(
        notebook(
          '<stroke tool="pen" color="#000000" width="1">10 20 30</stroke>',
        ),
      ),
      throwsFormatException,
    );
  });

  test('accepts an extensionless display name', () async {
    final file = await parseNotebook(notebook('', fileName: 'notes'));
    expect(file.title, 'notes');
  });

  test('text XML entities round-trip without double decoding', () async {
    const original = 'A & B < C > D &amp; &lt; Ω';
    final loaded = await parseNotebook(
      notebook(
        '<text font="Sans" size="12" x="1" y="2" color="#000000">'
        'A &amp; B &lt; C &gt; D &amp;amp; &amp;lt; Ω'
        '</text>',
      ),
    );
    final text = loaded.pages!.single.layers!.single.content!.single as XppText;
    expect(text.text, original);

    final encoded = loaded.toXmlString();
    expect(encoded, contains('A &amp; B &lt; C'));
    expect(encoded, contains('D &amp;amp; &amp;lt; Ω'));
    expect(encoded, isNot(contains('&amp;amp;amp;')));
    final reloaded = await parseNotebook(
      XppPickedFile(
        Uint8List.fromList(GZipEncoder().encode(utf8.encode(encoded))),
      ),
    );
    expect(
      (reloaded.pages!.single.layers!.single.content!.single as XppText).text,
      original,
    );
  });

  test('unsupported image background survives an edit and save', () async {
    const background =
        '<background type="pixmap" domain="attach" filename="background.png" custom="keep-me"/>';
    final file = await parseNotebook(
      XppPickedFile(
        Uint8List.fromList(
          GZipEncoder().encode(
            utf8.encode(
              '<xournal><page width="200" height="300">$background<layer/></page></xournal>',
            ),
          ),
        ),
      ),
    );
    expect(file.pages!.single.background, isA<XppBackgroundPreserved>());
    final saved = file.toXmlString();
    expect(saved, contains(background));
  });

  test('F2: dotted and attached PDF background attributes survive', () async {
    final dotted = await parseNotebook(
      XppPickedFile(
        Uint8List.fromList(
          GZipEncoder().encode(
            utf8.encode(
              '<xournal><page width="200" height="300">'
              '<background type="solid" style="dotted" color="#ffffff"/>'
              '<layer/></page></xournal>',
            ),
          ),
        ),
      ),
    );
    expect(dotted.pages!.single.background, isA<XppBackgroundSolidDot>());
    expect(dotted.toXmlString(), contains('style="dotted"'));

    final attached = await parseNotebook(
      XppPickedFile(
        Uint8List.fromList(
          GZipEncoder().encode(
            utf8.encode(
              '<xournal><page width="200" height="300">'
              '<background type="pdf" domain="attach" filename="file.pdf" pageno="1"/>'
              '<layer/></page></xournal>',
            ),
          ),
        ),
      ),
    );
    expect(
      (attached.pages!.single.background as XppBackgroundPdf).domain,
      XppBackgroundImageDomain.ATTACH,
    );
    expect(attached.toXmlString(), contains('domain="attach"'));
  });

  testWidgets('PDF inheritance and recovery callback survive parsing', (
    tester,
  ) async {
    const xml = '''<xournal>
      <page width="200" height="300"><background type="pdf" filename="missing.pdf" pageno="1"/><layer/></page>
      <page width="200" height="300"><background type="pdf" pageno="2"/><layer/></page>
    </xournal>''';
    final raw = XppPickedFile(
      Uint8List.fromList(GZipEncoder().encode(utf8.encode(xml))),
    );
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final progress = <double>[];
    String? recoveredPath;
    final file = await tester.runAsync(
      () => XppFile.fromXppPickedFile(raw, progress.add, (_, path) async {
        recoveredPath = path;
        return raw;
      }),
    );
    final first = file!.pages![0].background as XppBackgroundPdf;
    final second = file.pages![1].background as XppBackgroundPdf;
    expect(second.filename, first.filename);
    expect(second.page, 2);
    expect(await second.onUnavailable(context, second.filename), same(raw));
    expect(recoveredPath, 'missing.pdf');
    expect(progress, [1.0]);
  });
}
