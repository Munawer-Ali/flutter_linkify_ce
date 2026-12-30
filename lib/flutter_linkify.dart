import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:linkify/linkify.dart';

export 'package:linkify/linkify.dart'
    show
        LinkifyElement,
        LinkifyOptions,
        LinkableElement,
        TextElement,
        Linkifier,
        UrlElement,
        UrlLinkifier,
        EmailElement,
        EmailLinkifier,
        UserTagElement,
        UserTagLinkifier,
        defaultLinkifiers;

/// Callback clicked link
typedef LinkCallback = void Function(LinkableElement link);

/// Returns a style for a single link. Useful to style emails, urls or
/// custom elements differently.
typedef LinkStyleBuilder = TextStyle? Function(LinkableElement link);

TextStyle? _resolveLinkStyle(
  TextStyle? base,
  LinkableElement link,
  TextStyle? linkStyle,
  LinkStyleBuilder? linkStyleBuilder,
) {
  final defaultLinkStyle = (base ?? const TextStyle()).copyWith(
    color: Colors.blueAccent,
    decoration: TextDecoration.underline,
  );
  return defaultLinkStyle.merge(linkStyle).merge(linkStyleBuilder?.call(link));
}

TextScaler? _resolveTextScaler(TextScaler? textScaler, double? factor) {
  if (textScaler != null) return textScaler;
  if (factor != null) return TextScaler.linear(factor);
  return null;
}

/// Keeps the tap recognizers of a linkified text so they can be disposed.
mixin _RecognizerOwner<T extends StatefulWidget> on State<T> {
  final List<TapGestureRecognizer> _recognizers = [];

  void _clearRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  TapGestureRecognizer _createRecognizer(VoidCallback onTap) {
    final recognizer = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(recognizer);
    return recognizer;
  }

  @override
  void dispose() {
    _clearRecognizers();
    super.dispose();
  }
}

/// Turns URLs into links
class Linkify extends StatefulWidget {
  /// Text to be linkified
  final String text;

  /// Linkifiers to be used for linkify
  final List<Linkifier> linkifiers;

  /// Callback for tapping a link
  final LinkCallback? onOpen;

  /// linkify's options.
  final LinkifyOptions options;

  // TextSpan

  /// Style for non-link text
  final TextStyle? style;

  /// Style of link text
  final TextStyle? linkStyle;

  /// Style for a single link, merged on top of [linkStyle]
  final LinkStyleBuilder? linkStyleBuilder;

  // Text.rich

  /// How the text should be aligned horizontally.
  final TextAlign textAlign;

  /// Text direction of the text
  final TextDirection? textDirection;

  /// The maximum number of lines for the text to span, wrapping if necessary
  final int? maxLines;

  /// How visual overflow should be handled.
  final TextOverflow? overflow;

  /// The font scaling strategy to use when laying out and rendering the text.
  /// Defaults to the [MediaQuery] text scaler, so system font size is respected.
  final TextScaler? textScaler;

  /// The number of font pixels for each logical pixel
  @Deprecated('Use textScaler instead')
  final double? textScaleFactor;

  /// Whether the text should break at soft line breaks.
  final bool softWrap;

  /// The strut style used for the vertical layout
  final StrutStyle? strutStyle;

  /// Used to select a font when the same Unicode character can
  /// be rendered differently, depending on the locale
  final Locale? locale;

  /// Defines how to measure the width of the rendered text.
  final TextWidthBasis textWidthBasis;

  /// Defines how the paragraph will apply TextStyle.height to the ascent of
  /// the first line and descent of the last line.
  final TextHeightBehavior? textHeightBehavior;

  /// Show a click cursor when hovering a link
  final bool useMouseRegion;

  /// The color to use when painting the selection, when inside a
  /// [SelectionArea].
  final Color? selectionColor;

  const Linkify({
    super.key,
    required this.text,
    this.linkifiers = defaultLinkifiers,
    this.onOpen,
    this.options = const LinkifyOptions(),
    // TextSpan
    this.style,
    this.linkStyle,
    this.linkStyleBuilder,
    // RichText
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textScaler,
    @Deprecated('Use textScaler instead') this.textScaleFactor,
    this.softWrap = true,
    this.strutStyle,
    this.locale,
    this.textWidthBasis = TextWidthBasis.parent,
    this.textHeightBehavior,
    this.useMouseRegion = true,
    this.selectionColor,
  });

  @override
  State<Linkify> createState() => _LinkifyState();
}

class _LinkifyState extends State<Linkify> with _RecognizerOwner<Linkify> {
  @override
  Widget build(BuildContext context) {
    _clearRecognizers();
    final elements = linkify(
      widget.text,
      options: widget.options,
      linkifiers: widget.linkifiers,
    );
    final style = widget.style ?? Theme.of(context).textTheme.bodyMedium;

    return Text.rich(
      TextSpan(
        children: _buildChildren(
          elements,
          style: style,
          linkStyle: (link) => _resolveLinkStyle(
            style,
            link,
            widget.linkStyle,
            widget.linkStyleBuilder,
          ),
          onOpen: widget.onOpen,
          useMouseRegion: widget.useMouseRegion,
          createRecognizer: _createRecognizer,
        ),
      ),
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      // ignore: deprecated_member_use_from_same_package
      textScaler: _resolveTextScaler(widget.textScaler, widget.textScaleFactor),
      softWrap: widget.softWrap,
      strutStyle: widget.strutStyle,
      locale: widget.locale,
      textWidthBasis: widget.textWidthBasis,
      textHeightBehavior: widget.textHeightBehavior,
      selectionColor: widget.selectionColor,
    );
  }
}

/// Turns URLs into links
class SelectableLinkify extends StatefulWidget {
  /// Text to be linkified
  final String text;

  /// The font scaling strategy to use when laying out and rendering the text.
  /// Defaults to the [MediaQuery] text scaler, so system font size is respected.
  final TextScaler? textScaler;

  /// The number of font pixels for each logical pixel
  @Deprecated('Use textScaler instead')
  final double? textScaleFactor;

  /// Linkifiers to be used for linkify
  final List<Linkifier> linkifiers;

  /// Callback for tapping a link
  final LinkCallback? onOpen;

  /// linkify's options.
  final LinkifyOptions options;

  // TextSpan

  /// Style for non-link text
  final TextStyle? style;

  /// Style of link text
  final TextStyle? linkStyle;

  /// Style for a single link, merged on top of [linkStyle]
  final LinkStyleBuilder? linkStyleBuilder;

  // Text.rich

  /// How the text should be aligned horizontally.
  final TextAlign? textAlign;

  /// Text direction of the text
  final TextDirection? textDirection;

  /// The minimum number of lines to occupy when the content spans fewer lines.
  final int? minLines;

  /// The maximum number of lines for the text to span, wrapping if necessary
  final int? maxLines;

  /// The strut style used for the vertical layout
  final StrutStyle? strutStyle;

  /// Defines how to measure the width of the rendered text.
  final TextWidthBasis? textWidthBasis;

  // SelectableText.rich

  /// Defines the focus for this widget.
  final FocusNode? focusNode;

  /// Whether to show cursor
  final bool showCursor;

  /// Whether this text field should focus itself if nothing else is already
  /// focused.
  final bool autofocus;

  /// Builds the text selection toolbar when requested by the user
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// How thick the cursor will be
  final double cursorWidth;

  /// How rounded the corners of the cursor should be
  final Radius? cursorRadius;

  /// The color to use when painting the cursor
  final Color? cursorColor;

  /// Determines the way that drag start behavior is handled
  final DragStartBehavior dragStartBehavior;

  /// If true, then long-pressing this TextField will select text and show the
  /// cut/copy/paste menu, and tapping will move the text caret
  final bool enableInteractiveSelection;

  /// Called when the user taps on this selectable text
  final GestureTapCallback? onTap;

  final ScrollPhysics? scrollPhysics;

  /// Defines how the paragraph will apply TextStyle.height to the ascent of
  /// the first line and descent of the last line.
  final TextHeightBehavior? textHeightBehavior;

  /// How tall the cursor will be.
  final double? cursorHeight;

  /// Optional delegate for building the text selection handles and toolbar.
  final TextSelectionControls? selectionControls;

  /// Called when the user changes the selection of text (including the cursor
  /// location).
  final SelectionChangedCallback? onSelectionChanged;

  /// Show a click cursor when hovering a link
  final bool useMouseRegion;

  const SelectableLinkify({
    super.key,
    required this.text,
    this.linkifiers = defaultLinkifiers,
    this.onOpen,
    this.options = const LinkifyOptions(),
    // TextSpan
    this.style,
    this.linkStyle,
    this.linkStyleBuilder,
    // RichText
    this.textAlign,
    this.textDirection,
    this.minLines,
    this.maxLines,
    // SelectableText
    this.focusNode,
    this.textScaler,
    @Deprecated('Use textScaler instead') this.textScaleFactor,
    this.strutStyle,
    this.showCursor = false,
    this.autofocus = false,
    this.contextMenuBuilder,
    this.cursorWidth = 2.0,
    this.cursorRadius,
    this.cursorColor,
    this.dragStartBehavior = DragStartBehavior.start,
    this.enableInteractiveSelection = true,
    this.onTap,
    this.scrollPhysics,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.cursorHeight,
    this.selectionControls,
    this.onSelectionChanged,
    this.useMouseRegion = false,
  });

  @override
  State<SelectableLinkify> createState() => _SelectableLinkifyState();
}

class _SelectableLinkifyState extends State<SelectableLinkify>
    with _RecognizerOwner<SelectableLinkify> {
  @override
  Widget build(BuildContext context) {
    _clearRecognizers();
    final elements = linkify(
      widget.text,
      options: widget.options,
      linkifiers: widget.linkifiers,
    );
    final style = widget.style ?? Theme.of(context).textTheme.bodyMedium;

    return SelectableText.rich(
      TextSpan(
        children: _buildChildren(
          elements,
          style: style,
          linkStyle: (link) => _resolveLinkStyle(
            style,
            link,
            widget.linkStyle,
            widget.linkStyleBuilder,
          ),
          onOpen: widget.onOpen,
          useMouseRegion: widget.useMouseRegion,
          createRecognizer: _createRecognizer,
        ),
      ),
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      focusNode: widget.focusNode,
      strutStyle: widget.strutStyle,
      showCursor: widget.showCursor,
      // ignore: deprecated_member_use_from_same_package
      textScaler: _resolveTextScaler(widget.textScaler, widget.textScaleFactor),
      autofocus: widget.autofocus,
      contextMenuBuilder:
          widget.contextMenuBuilder ?? defaultContextMenuBuilder,
      cursorWidth: widget.cursorWidth,
      cursorRadius: widget.cursorRadius,
      cursorColor: widget.cursorColor,
      dragStartBehavior: widget.dragStartBehavior,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      onTap: widget.onTap,
      scrollPhysics: widget.scrollPhysics,
      textWidthBasis: widget.textWidthBasis,
      textHeightBehavior: widget.textHeightBehavior,
      cursorHeight: widget.cursorHeight,
      selectionControls: widget.selectionControls,
      onSelectionChanged: widget.onSelectionChanged,
    );
  }
}

class LinkableSpan extends WidgetSpan {
  LinkableSpan({
    required MouseCursor mouseCursor,
    required InlineSpan inlineSpan,
  }) : super(
          child: MouseRegion(
            cursor: mouseCursor,
            child: Text.rich(
              inlineSpan,
            ),
          ),
        );
}

List<InlineSpan> _buildChildren(
  List<LinkifyElement> elements, {
  required TextStyle? style,
  required LinkStyleBuilder linkStyle,
  required LinkCallback? onOpen,
  required bool useMouseRegion,
  required TapGestureRecognizer Function(VoidCallback onTap) createRecognizer,
}) =>
    [
      for (final element in elements)
        if (element is LinkableElement)
          TextSpan(
            text: element.text,
            style: linkStyle(element),
            recognizer:
                onOpen != null ? createRecognizer(() => onOpen(element)) : null,
            mouseCursor: useMouseRegion ? SystemMouseCursors.click : null,
          )
        else
          TextSpan(
            text: element.text,
            style: style,
          ),
    ];

/// Raw TextSpan builder for more control on the RichText.
///
/// The returned spans create [TapGestureRecognizer]s that are not disposed
/// for you. Prefer [Linkify] or [SelectableLinkify] when possible.
TextSpan buildTextSpan(
  List<LinkifyElement> elements, {
  TextStyle? style,
  TextStyle? linkStyle,
  LinkStyleBuilder? linkStyleBuilder,
  LinkCallback? onOpen,
  bool useMouseRegion = false,
}) =>
    TextSpan(
      children: buildTextSpanChildren(
        elements,
        style: style,
        linkStyle: linkStyle,
        linkStyleBuilder: linkStyleBuilder,
        onOpen: onOpen,
        useMouseRegion: useMouseRegion,
      ),
    );

/// Raw TextSpan builder for more control on the RichText.
///
/// The returned spans create [TapGestureRecognizer]s that are not disposed
/// for you. Prefer [Linkify] or [SelectableLinkify] when possible.
List<InlineSpan> buildTextSpanChildren(
  List<LinkifyElement> elements, {
  TextStyle? style,
  TextStyle? linkStyle,
  LinkStyleBuilder? linkStyleBuilder,
  LinkCallback? onOpen,
  bool useMouseRegion = false,
}) =>
    _buildChildren(
      elements,
      style: style,
      linkStyle: (link) =>
          (linkStyle ?? const TextStyle()).merge(linkStyleBuilder?.call(link)),
      onOpen: onOpen,
      useMouseRegion: useMouseRegion,
      createRecognizer: (onTap) => TapGestureRecognizer()..onTap = onTap,
    );

class LinkifySpan extends TextSpan {
  LinkifySpan({
    required String text,
    TextStyle? linkStyle,
    LinkStyleBuilder? linkStyleBuilder,
    LinkCallback? onOpen,
    LinkifyOptions options = const LinkifyOptions(),
    List<Linkifier> linkifiers = defaultLinkifiers,
    bool useMouseRegion = false,
    super.style,
    super.recognizer,
    super.mouseCursor,
    super.onEnter,
    super.onExit,
    super.semanticsLabel,
    super.locale,
    super.spellOut,
  }) : super(
          children: buildTextSpanChildren(
            linkify(text, options: options, linkifiers: linkifiers),
            style: style,
            linkStyle: linkStyle,
            linkStyleBuilder: linkStyleBuilder,
            onOpen: onOpen,
            useMouseRegion: useMouseRegion,
          ),
        );
}

Widget defaultContextMenuBuilder(
    BuildContext context, EditableTextState editableTextState) {
  return AdaptiveTextSelectionToolbar.editableText(
    editableTextState: editableTextState,
  );
}
