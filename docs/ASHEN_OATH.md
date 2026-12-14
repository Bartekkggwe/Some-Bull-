# ASHEN OATH // The Hollow Crown — pre-alpha 0.1

Original visual prototype for a new copy of `lichess-org/mobile`. The rule engine is the existing `dartchess` dependency. The upstream mobile client is not modified or redistributed in this archive.

## Install in a NEW repository (not Deep Violet)

GitHub normally permits only one fork of a repository in the same personal namespace. If you already have `mobile`, create a new repository by importing `https://github.com/lichess-org/mobile.git` using https://github.com/new/import or create a separate fork under another namespace. Importing creates a repository with Git history rather than a GitHub-linked fork. Preserve upstream licenses, history and notices.

Clone the new repository. Extract this ZIP, then copy `lib/ashen_oath.dart` and `test/ashen_oath_rules_test.dart` into the corresponding directories in the new checkout. Do not copy over the original main.dart. Run the alternate entry point explicitly:

```sh
flutter pub get
flutter test test/ashen_oath_rules_test.dart
flutter run -t lib/ashen_oath.dart
```

To build an Android package (after configuring the upstream Android build requirements):

```sh
flutter build apk --debug -t lib/ashen_oath.dart
```

For installing alongside Deep Violet, ensure the new build has a distinct Android application ID and correct platform configuration first. Do not uninstall or overwrite the existing app merely to try the prototype. The stock upstream native launcher/icon/package name is unchanged here.

The upstream pubspec seen on 2026-12-14 specifies Flutter 3.50.2, Dart ^3.14.2 and dartchess ^0.15.0. Follow the actual checked-out upstream requirements if they differ. No new dependency or asset declaration is required by this prototype.

## Implemented in source

- Separate full-screen original menu with animated procedural artwork, route transitions and fictional factions.
- Perspective-like diamond battlefield, all original vector-painted units, legal destination highlighting, movement tween, impact ring, and haptic feedback.
- Six unit roles, a codex, two-player local duel, and a simple material-greedy opponent (not Stockfish).
- Upstream legal-move validation, promotion chooser, check/mate and automatic draw conditions. The 8x8 rules remain intact even though their visual representation changes.

## Not implemented / verified

- Not compiled or run: Flutter and Dart SDKs are not available in the authoring environment. Tests are supplied, not executed. The source is a pre-alpha, not a production-ready app. Touch usability, performance, castling animations, terminal states and accessibility still require device testing.
- No online matchmaking, OAuth, Stockfish analysis, original Lichess navigation/service integration, soundtrack, 3D models, persistent player profiles, new Android branding, or CI pipeline. The upstream client remains accessible through its own original entry point. This is a separate offline vertical slice, not a complete redesign of all Lichess features.
- Do not use the local opponent or any engine during live rated games. There is no online connection in this prototype.
- All new illustrations are drawn procedurally in code; no licensed third-party character graphics or music included.

Upstream: https://github.com/lichess-org/mobile and https://github.com/lichess-org/dartchess. Preserve upstream GPL licensing and attribution in any distributed derivative; new prototype source is intended for use under GPL-3.0-or-later.
