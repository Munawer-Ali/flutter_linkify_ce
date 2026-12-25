# flutter_linkify_ce [![pub package](https://img.shields.io/pub/v/flutter_linkify_ce.svg)](https://pub.dev/packages/flutter_linkify_ce)

A maintained fork of [flutter_linkify](https://pub.dev/packages/flutter_linkify) by Charles-William Crete, which has not had a release since May 2023. Turns text URLs and emails into clickable inline links.

## What's new in this fork

- `linkStyleBuilder` - style emails, urls or your own elements differently
- `textScaler` - respects the system font size (accessibility)
- Copy menu works again in `SelectableLinkify`
- No more leaked tap recognizers
- `UserTagLinkifier` is exported

## Switching from flutter_linkify

```yaml
dependencies:
  flutter_linkify_ce: ^6.1.0
```

```dart
import 'package:flutter_linkify_ce/flutter_linkify.dart';
```

Nothing else changes. It's also a good idea to add [`url_launcher`](https://pub.dev/packages/url_launcher) to open links.

## Usage

Basic:

```dart
import 'package:flutter_linkify_ce/flutter_linkify.dart';

Linkify(
  onOpen: (link) => print("Clicked ${link.url}!"),
  text: "Made by https://cretezy.com",
);
```

### Styling

Add a style to non-links (yellow) or links (red), and open in browser using [`url_launcher`](https://pub.dartlang.org/packages/url_launcher):

```dart
import 'package:flutter_linkify_ce/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';

Linkify(
  onOpen: (link) async {
    if (!await launchUrl(Uri.parse(link.url))) {
      throw Exception('Could not launch ${link.url}');
    }
  },
  text: "Made by https://cretezy.com",
  style: TextStyle(color: Colors.yellow),
  linkStyle: TextStyle(color: Colors.red),
);
```

All `RichText` options are available for use.

### Linkify Options

By default, humanization (removal of `http://` or `https://` from the start of the URL) is enabled. You may disable it by passing `options`:

```dart
Linkify(
  text: "Made by https://cretezy.com",
  options: LinkifyOptions(humanize: false),
);
```

### Selectable Text

Use the `SelectableLinkify` widget to create selectable text. All `SelectableText` options are available for use.

```dart
SelectableLinkify(
  text: "Made by https://cretezy.com\n\nMail: example@gmail.com",
);
```

### Advance

In the `onOpen` callback, a `LinkableElement` is passed in.
You can check if it is a `UrlElement` or `EmailElement` using `is` for custom handling.

You can enable parsing of only some link types using the `linkifiers` option. URL and email are enabled by default.

Full example can be found at [`example/lib/main.dart`](example/lib/main.dart).

![Example Screenshot](https://github.com/Cretezy/flutter_linkify/raw/master/example/screenshot.png)

### Style links by type

```dart
Linkify(
  text: "Mail me@example.com or visit https://example.com",
  linkStyleBuilder: (link) => link is EmailElement
      ? const TextStyle(color: Colors.green)
      : const TextStyle(color: Colors.blue),
  onOpen: (link) => launchUrl(Uri.parse(link.url)),
);
```

Found a bug? [Open an issue](https://github.com/Munawer-Ali/flutter_linkify_ce/issues).
