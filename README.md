# flutter_linkify_ce [![pub package](https://img.shields.io/pub/v/flutter_linkify_ce.svg)](https://pub.dev/packages/flutter_linkify_ce)

A maintained fork of [flutter_linkify](https://pub.dev/packages/flutter_linkify) by Charles-William Crete, which has not had a release since May 2023. Turns text URLs and emails into clickable inline links.

<img src="https://raw.githubusercontent.com/Munawer-Ali/flutter_linkify_ce/main/screenshots/flutter_linkify.png" width="360" alt="Linkify turning URLs, emails and @mentions into links" />

## What's new in this fork

- `linkStyleBuilder` - style emails, urls or your own elements differently
- `textScaler` - respects the system font size (accessibility)
- Copy menu works again in `SelectableLinkify`
- No more leaked tap recognizers
- `UserTagLinkifier` is exported

## Switching from flutter_linkify

```yaml
dependencies:
  flutter_linkify_ce: ^6.1.3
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

## FAQ

**Is flutter_linkify still maintained?**
The original `flutter_linkify` package has not had a release in a long time and many issues and pull requests are still open. `flutter_linkify_ce` is a maintained fork that keeps the same API and gets regular updates.

**How do I migrate from flutter_linkify to flutter_linkify_ce?**
Change the dependency in `pubspec.yaml` to `flutter_linkify_ce` and replace `package:flutter_linkify/` with `package:flutter_linkify_ce/` in your imports. That's it.

**How do I style emails and URLs differently in flutter_linkify?**
Use `linkStyleBuilder` in `flutter_linkify_ce`, it receives the `LinkableElement` so you can check `link is EmailElement`.

**flutter_linkify ignores the system font size?**
`flutter_linkify_ce` uses the system `TextScaler` by default and accepts a `textScaler` parameter.

**Where do I report bugs?**
On the [flutter_linkify_ce issue tracker](https://github.com/Munawer-Ali/flutter_linkify_ce/issues).
