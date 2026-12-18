# Movix

A native iOS app for browsing movies from [TMDB](https://www.themoviedb.org): pick a genre, scroll through its movies, open one to see its details and trailer, and read what people wrote about it.

Built with UIKit, XIBs and the VIPER architecture.

| Genres | Movies | Detail | Reviews |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/genres.png" width="200" alt="List of movie genres"> | <img src="docs/screenshots/movies.png" width="200" alt="Drama movies with posters, years and ratings"> | <img src="docs/screenshots/detail.png" width="200" alt="Interstellar detail with backdrop, poster, info, overview, Watch Trailer and Reviews buttons"> | <img src="docs/screenshots/reviews.png" width="200" alt="Interstellar reviews, each cut to 8 lines"> |

## Requirements

- Xcode 27.3 or later
- iOS 17.6 or later
- No third-party dependencies

## Setup

1. Get a TMDB **API Read Access Token**: sign in at themoviedb.org, then go to Settings ▸ API.
2. Create your secrets file from the example:
   ```bash
   cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
   ```
3. Paste the token after `TMDB_ACCESS_TOKEN =` in `Config/Secrets.xcconfig`. This file is git-ignored.
4. Open `movix.xcodeproj` and run the `movix` scheme.

Without a token the app still builds and runs, and tells you the key is missing. The tests don't need a token: they never touch the network.

## Features

| # | User story | Where |
|---|------------|-------|
| 1 | List of official movie genres | `Modules/GenreList` |
| 2 | Discover movies by genre, most popular first | `Modules/MovieList` |
| 3 | Primary information about a movie: poster, backdrop, title, tagline, year, runtime, genres, rating, overview | `Modules/MovieDetail` |
| 4 | User reviews for a movie | `Modules/ReviewList` |
| 5 | YouTube trailer, opened in the YouTube app or Safari | `Modules/MovieDetail` |
| 6 | Endless scrolling on movies and reviews | `MovieList`, `ReviewList` |
| 7 | Positive and negative cases | [see below](#positive-and-negative-cases) |

Lists also support pull to refresh. Long reviews are cut to 8 lines; tap one to read it all.

## Architecture: VIPER

Each screen is a module with the same five parts, plus a Builder that wires them together:

```
            user taps                     fetch
   View ─────────────────▶ Presenter ─────────────▶ Interactor ──▶ APIClient ──▶ TMDB
     ▲   render(ViewState)     │   ◀───── entities ───────┘
     └─────────────────────────┤
                               │ navigate
                               ▼
                            Router ──▶ next module's Builder
```

| Part | Job | Knows UIKit? |
|------|-----|--------------|
| **View** | A `UIViewController` loaded from its XIB. Forwards user actions and draws whatever state it's given. | Yes |
| **Presenter** | Decides what to show: turns entities into view models, tracks paging, maps errors to messages. | No |
| **Interactor** | Fetches data for one feature through `APIClientProtocol`. | No |
| **Entity** | Plain `Decodable` models of TMDB responses. | No |
| **Router** | Builds the next module and pushes it, or opens a URL. | Yes |
| **Builder** | The composition root: creates the parts, injects dependencies and connects them. | Yes |

Each module has a `Contract.swift` with the protocols between its parts, so every part can be tested with mocks.

```
movix/
├── App/              AppDelegate, SceneDelegate (creates the APIClient and the first module)
├── Core/
│   ├── Entities/     Genre, Movie, MovieDetail, Video, Review, Page<T>
│   ├── Network/      APIClient, Endpoint, NetworkError, image URLs
│   └── Presentation/ Shared UI: ViewState, ListFooter, StateView, FooterCell, ImageLoader
└── Modules/
    ├── GenreList/
    ├── MovieList/
    ├── MovieDetail/
    └── ReviewList/
```

## Key decisions

- **UIKit with one XIB per screen, cell and custom view.** Layout lives in Interface Builder. Wiring (presenters, data sources, navigation) stays in code, so it can be read and tested.
- **Dependencies flow down through Builders and Routers.** `SceneDelegate` creates one `APIClient`, and each Router passes it to the next Builder. Nothing is a singleton, so any module can be built in a test with a stub client.
- **ReviewList has no Router.** The screen doesn't navigate anywhere, so a Router would be an empty class. One would be added when a review needs to open something.
- **One `render(_:)` per screen.** `ViewState` (`loading`, `loaded`, `empty`, `error`) and `ListFooter` (`none`, `loading`, `error`) are enums, so a screen can't be in two states at once, and every state is handled by the compiler-checked `switch`.
- **Swift Concurrency.** Views, Presenters and Routers are `@MainActor`; Interactors and the API client are `Sendable` and use `async/await`. The Swift 6 compiler checks data races.
- **Endless scrolling.** The next page starts loading a few rows before the end (`willDisplay`). Only one request runs at a time, paging stops at `total_pages`, and items that TMDB repeats across pages are skipped, because diffable data sources need unique identifiers.
- **Movie detail and trailer in one request**, using `append_to_response=videos`. The trailer picked is the official YouTube trailer, then any trailer, then a teaser.
- **Review text is cleaned before display.** TMDB reviews contain HTML tags and `\r\n`; dates are formatted in the user's locale and time zone.
- **Images** load through an `ImageLoader` actor with an in-memory `NSCache`. Movie cells cancel their image task when they are reused, so a fast scroll never shows the wrong poster.

## Positive and negative cases

| Case | What the user sees |
|------|--------------------|
| Data loads | The list or detail screen |
| More pages available | A spinner at the bottom while the next page loads |
| Nothing to show | A message, with no Retry button, e.g. "No reviews for Prasert yet." |
| No internet | "You're offline. Check your connection and try again." with Retry |
| Request timed out | "The server took too long to respond. Please try again." with Retry |
| Token missing | "The TMDB API key is missing. Add it to Config/Secrets.xcconfig (see README)." |
| Token rejected (401) | "The TMDB API key was rejected. Check that it's correct." |
| Not found (404) | "We couldn't find what you were looking for." |
| Server error (5xx) | "The server had a problem (error 500). Please try again later." |
| Unreadable response | "We received data we couldn't read." |
| A later page fails | Rows already loaded stay; the footer shows the error and a Retry button |
| Movie has no trailer | The Watch Trailer button is hidden |
| Missing tagline, runtime, backdrop, overview or rating | That line is hidden or shows a fallback such as "No ratings yet" |
| Review without author, rating or date | "Anonymous"; the rating or date line is hidden |

## Testing

97 tests written with Swift Testing. Run them with **⌘U**; they need no token or network.

- **Entities:** decoding real TMDB JSON shapes, including missing and null fields.
- **Network:** endpoint URLs, and `APIClient` status-code and error mapping through a stubbed `URLProtocol`.
- **Interactors and Presenters:** every module, with mock views and stub clients. Paging, duplicate filtering, retries, pull to refresh, empty and error states, and text formatting.
- **Views:** each view controller and cell loaded from its real XIB, so a broken outlet or action fails a test instead of crashing the app.
- **Routers and Builders:** navigation pushes the right screen, and the genre, detail and reviews modules are freed when their screen closes (no retain cycles).

## Limitations and next steps

- **The token ships inside the app.** The xcconfig keeps it out of git, but it ends up in the built app's `Info.plist`, where it can be extracted. In production the app would call its own backend, which holds the TMDB key.
- **No offline cache.** Data is fetched each time; images are cached in memory only.
- **English only.** Strings aren't localized yet (Bahasa Indonesia would be next).
- **No UI tests.** These would need a stubbed network to be reliable.

## Credits

Movie data and images come from [TMDB](https://www.themoviedb.org). This product uses the TMDB API but is not endorsed or certified by TMDB.
