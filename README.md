# SpaceNews

A Flutter news reader about rockets, satellites, and space missions, with a reading list (bookmarks).

## Screens

- **News feed** — article image, title, news site, and publication date.
- **Article detail** — summary plus a "Read full article" button that opens the source URL in the browser.
- **Bookmarks** — your saved reading list, kept on the device.

## Features

- Pull-to-refresh on the feed.
- Search articles by title (`?title_contains=...`).
- Open the full article in the browser with `url_launcher`.
- Bookmarks saved locally.
- Dates formatted with `intl` (e.g. "2 Dec 2026").
- Data from the [Spaceflight News API](https://api.spaceflightnewsapi.net/):
  - Feed: `GET /v4/articles?limit=20&offset=0`
  - Search: `GET /v4/articles?title_contains=NASA`
- Bonus (planned): infinite scroll via `offset`, and a "Blogs" tab (`/v4/blogs`).

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (tested with Flutter 3.47.9, Dart 3.13.7)
- An editor with Flutter tooling (Android Studio / IntelliJ / VS Code)
- An Android emulator, iOS simulator, or a physical device — or Chrome for a web run

## Clone and run

```bash
# Clone the repository
git clone <repository-url>
cd space_news

# Fetch dependencies
flutter pub get

# Run on a connected device/emulator (or `flutter run -d chrome` for web)
flutter run
```

### Hot reload

While the app is running, save your changes (or press `r` in the terminal) to hot reload without losing state.

## Data

All articles come from the public Spaceflight News API, so no API key is required. The app needs network access to fetch the feed and search results; bookmarks work offline once saved.

## Project structure

```
lib/
  main.dart                     # App, dark theme, bottom nav (News · Blogs · Bookmarks)
  models/article.dart           # Article model + JSON (articles and blogs)
  services/api_service.dart     # Spaceflight News API client (limit/offset/title_contains)
  services/bookmarks_store.dart # Reading list in shared_preferences (ChangeNotifier)
  screens/feed_screen.dart      # Search, pull-to-refresh, infinite scroll
  screens/detail_screen.dart    # Summary + "Read full article" (url_launcher)
  screens/bookmarks_screen.dart # Saved articles, swipe to remove with undo
  widgets/article_card.dart     # Image, title, news site, date
  utils/date_format.dart        # intl: "2 Dec 2026"
```

Bonus features are included: infinite scroll with `offset`, and a Blogs tab (`/v4/blogs`).

## Tests

```bash
flutter test
```

## Build the APK

Needs the Android SDK (install Android Studio, then `flutter doctor --android-licenses`).
On Windows, also turn on Developer Mode (plugins need symlinks).

```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```
