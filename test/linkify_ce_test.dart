import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_linkify_ce/flutter_linkify.dart';
import 'package:flutter_test/flutter_test.dart';

TextSpan _rootSpan(WidgetTester tester) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.byType(RichText).first,
  );
  return paragraph.text as TextSpan;
}

List<TextSpan> _spans(WidgetTester tester) {
  final result = <TextSpan>[];
  _rootSpan(tester).visitChildren((span) {
    if (span is TextSpan && span.text != null) result.add(span);
    return true;
  });
  return result;
}

void main() {
  testWidgets('linkStyle still works', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Linkify(
        text: 'Go https://example.com',
        linkStyle: TextStyle(color: Colors.red),
      ),
    ));
    final link = _spans(tester).firstWhere((s) => s.text == 'example.com');
    expect(link.style!.color, Colors.red);
  });

  testWidgets('linkStyleBuilder styles each link type', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Linkify(
        text: 'Go https://example.com or mail me@example.com',
        linkStyleBuilder: (link) => link is EmailElement
            ? const TextStyle(color: Colors.green)
            : const TextStyle(color: Colors.purple),
      ),
    ));
    final spans = _spans(tester);
    expect(spans.firstWhere((s) => s.text == 'example.com').style!.color,
        Colors.purple);
    expect(spans.firstWhere((s) => s.text == 'me@example.com').style!.color,
        Colors.green);
  });

  testWidgets('respects system text scale by default', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Linkify(text: 'Go https://example.com'),
      ),
    ));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText).first,
    );
    expect(paragraph.textScaler, const TextScaler.linear(2));
  });

  testWidgets('textScaler overrides system scale', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Linkify(
          text: 'Go https://example.com',
          textScaler: TextScaler.noScaling,
        ),
      ),
    ));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText).first,
    );
    expect(paragraph.textScaler, TextScaler.noScaling);
  });

  testWidgets('tapping a link calls onOpen', (tester) async {
    LinkableElement? opened;
    await tester.pumpWidget(MaterialApp(
      home: Linkify(
        text: 'https://example.com',
        onOpen: (link) => opened = link,
      ),
    ));
    await tester.tapOnText(find.textRange.ofSubstring('example.com'));
    expect(opened?.url, 'https://example.com');
  });

  testWidgets('recognizers are disposed on rebuild without errors',
      (tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pumpWidget(MaterialApp(
        home: Linkify(text: 'Go https://example.com/$i', onOpen: (_) {}),
      ));
    }
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
